import 'package:cinemix/domain/entities/search_result.dart';
import 'package:cinemix/domain/repositories/search_repository.dart';
import 'package:cinemix/infrastructure/services/gemini_chat_service.dart';
import 'package:cinemix/presentation/providers/search/search_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GeminiChatState {
  final List<GeminiChatMessage> messages;
  final bool isTyping;

  const GeminiChatState({
    this.messages = const [],
    this.isTyping = false,
  });

  GeminiChatState copyWith({
    List<GeminiChatMessage>? messages,
    bool? isTyping,
  }) {
    return GeminiChatState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}

final geminiChatServiceProvider = Provider<GeminiChatService>((ref) {
  return GeminiChatService();
});

final geminiChatProvider =
    NotifierProvider<GeminiChatNotifier, GeminiChatState>(
  GeminiChatNotifier.new,
);

class GeminiChatNotifier extends Notifier<GeminiChatState> {
  late final GeminiChatService _service;
  late final SearchRepository _searchRepository;

  @override
  GeminiChatState build() {
    _service = ref.watch(geminiChatServiceProvider);
    _searchRepository = ref.watch(searchRepositoryProvider);
    return GeminiChatState(
      messages: [
        GeminiChatMessage(
          text:
              '¡Hola! Soy CineMix AI. Dime qué género, estado de ánimo o película te gustó y te muestro opciones listas para abrir en CineMix.',
          isUser: false,
        ),
      ],
    );
  }

  Future<List<SearchResult>> _resolveSeedsInTmdb(
    List<GeminiRecommendationSeed> seeds,
  ) async {
    if (seeds.isEmpty) return [];

    final futures = seeds.map((seed) async {
      try {
        final results = await _searchRepository.searchMulti(seed.title);
        final mediaItems = results
            .where((r) => r.mediaType == 'movie' || r.mediaType == 'tv')
            .toList();
        if (mediaItems.isEmpty) return null;

        final exactType = mediaItems.where((r) => r.mediaType == seed.mediaType);
        final pool = exactType.isNotEmpty ? exactType.toList() : mediaItems;

        final withPoster = pool.where(
          (r) => r.imagePath.isNotEmpty && !r.imagePath.contains('no-poster'),
        );
        return withPoster.isNotEmpty ? withPoster.first : pool.first;
      } catch (_) {
        return null;
      }
    });

    final resolved = await Future.wait(futures);
    final seenIds = <String>{};
    final unique = <SearchResult>[];

    for (final item in resolved) {
      if (item == null) continue;
      final key = '${item.mediaType}_${item.id}';
      if (seenIds.add(key)) {
        unique.add(item);
      }
    }
    return unique;
  }

  Future<void> askGemini(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || state.isTyping) return;

    final userMessage = GeminiChatMessage(text: text, isUser: true);
    final updatedHistory = [...state.messages, userMessage];

    state = state.copyWith(
      messages: updatedHistory,
      isTyping: true,
    );

    final apiHistory = updatedHistory.length > 1
        ? updatedHistory.sublist(1)
        : updatedHistory;

    final structured = await _service.sendMessage(apiHistory);
    final matchedItems = await _resolveSeedsInTmdb(structured.seeds);

    final aiMessage = GeminiChatMessage(
      text: structured.text,
      isUser: false,
      recommendations: matchedItems,
    );

    state = state.copyWith(
      messages: [...state.messages, aiMessage],
      isTyping: false,
    );
  }

  void clearChat() {
    state = GeminiChatState(
      messages: [
        GeminiChatMessage(
          text:
              'Conversación reiniciada. ¿Qué película o serie te gustaría descubrir ahora?',
          isUser: false,
        ),
      ],
    );
  }
}