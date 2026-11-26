import 'package:cinemix/domain/entities/search_result.dart';
import 'package:cinemix/domain/repositories/search_repository.dart';
import 'package:cinemix/infrastructure/services/gemini_chat_service.dart';
import 'package:cinemix/presentation/providers/auth/auth_provider.dart';
import 'package:cinemix/presentation/providers/search/search_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class GeminiChatState {
  final List<GeminiChatMessage> messages;
  final bool isTyping;
  final int remainingQueries;

  const GeminiChatState({
    this.messages = const [],
    this.isTyping = false,
    this.remainingQueries = GeminiChatNotifier.dailyLimitPerUser,
  });

  GeminiChatState copyWith({
    List<GeminiChatMessage>? messages,
    bool? isTyping,
    int? remainingQueries,
  }) {
    return GeminiChatState(
      messages: messages ?? this.messages,
      isTyping: isTyping ?? this.isTyping,
      remainingQueries: remainingQueries ?? this.remainingQueries,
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
  static const int dailyLimitPerUser = 15;

  late final GeminiChatService _service;
  late final SearchRepository _searchRepository;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<GeminiChatMessage> _welcomeMessages() {
    return [
      GeminiChatMessage(
        text:
            '¡Hola! Soy CineMix AI. Dime qué género, estado de ánimo o película te gustó y te muestro opciones listas para abrir en CineMix.',
        isUser: false,
      ),
    ];
  }

  @override
  GeminiChatState build() {
    _service = ref.watch(geminiChatServiceProvider);
    _searchRepository = ref.watch(searchRepositoryProvider);

    ref.listen<AuthState>(authProvider, (previous, next) {
      final prevId = previous?.user?.id.trim() ?? '';
      final nextId = next.user?.id.trim() ?? '';
      if (next.authStatus == AuthStatus.authenticated && nextId.isNotEmpty) {
        if (prevId != nextId ||
            previous?.authStatus != AuthStatus.authenticated) {
          state = GeminiChatState(
            messages: _welcomeMessages(),
            isTyping: false,
            remainingQueries: dailyLimitPerUser,
          );
          refreshRemainingQueries();
        }
      } else if (next.authStatus == AuthStatus.notAuthenticated &&
          previous?.authStatus != AuthStatus.notAuthenticated) {
        state = GeminiChatState(
          messages: _welcomeMessages(),
          isTyping: false,
          remainingQueries: dailyLimitPerUser,
        );
      }
    });

    Future.microtask(() => refreshRemainingQueries());

    return GeminiChatState(
      remainingQueries: dailyLimitPerUser,
      messages: _welcomeMessages(),
    );
  }

  String _todayKey() {
    final now = DateTime.now();
    final year = now.year.toString().padLeft(4, '0');
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  Future<void> refreshRemainingQueries() async {
    final authState = ref.read(authProvider);
    final userId = authState.user?.id.trim() ?? '';

    if (authState.authStatus != AuthStatus.authenticated || userId.isEmpty) {
      state = state.copyWith(remainingQueries: dailyLimitPerUser);
      return;
    }

    try {
      final snap = await _firestore
          .collection('users')
          .doc(userId)
          .collection('ai_usage')
          .doc(_todayKey())
          .get();
      final currentCount = (snap.data()?['count'] as num?)?.toInt() ?? 0;
      final left = (dailyLimitPerUser - currentCount).clamp(0, dailyLimitPerUser);
      state = state.copyWith(remainingQueries: left);
    } catch (_) {}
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

  bool _isValidAiReply(GeminiStructuredReply structured) {
    final clean = structured.text.trim();
    if (clean.isEmpty) return false;

    const nonValidMessages = [
      'No pude generar una recomendación en este momento. Intenta reformular tu pregunta.',
      'No recibí respuesta del modelo. Intenta de nuevo.',
      'Gemini está tardando más de lo habitual en responder. Intenta de nuevo en unos momentos.',
      'Gemini está teniendo mucha demanda en este momento. Espera unos segundos y vuelve a intentarlo.',
      'Se alcanzó el límite de uso disponible para Gemini en este momento. Intenta de nuevo más tarde.',
      'Ocurrió un error inesperado al procesar las recomendaciones.',
      'Falta configurar GEMINI_API_KEY en tu archivo dotenv para activar el asistente.',
    ];

    if (nonValidMessages.contains(clean)) return false;
    if (clean.startsWith('Error de conexión con Gemini:')) return false;

    return true;
  }

  Future<void> askGemini(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || state.isTyping) return;

    final authState = ref.read(authProvider);
    final userId = authState.user?.id.trim() ?? '';

    final userMessage = GeminiChatMessage(text: text, isUser: true);
    final updatedHistory = [...state.messages, userMessage];

    if (authState.authStatus != AuthStatus.authenticated || userId.isEmpty) {
      state = state.copyWith(
        messages: [
          ...updatedHistory,
          GeminiChatMessage(
            text:
                'Inicia sesión en tu cuenta de CineMix para usar el asistente con tu límite diario de consultas.',
            isUser: false,
          ),
        ],
      );
      return;
    }

    state = state.copyWith(
      messages: updatedHistory,
      isTyping: true,
    );

    final dateKey = _todayKey();
    final usageDocRef = _firestore
        .collection('users')
        .doc(userId)
        .collection('ai_usage')
        .doc(dateKey);

    int currentCount = 0;

    try {
      final snap = await usageDocRef.get();
      currentCount = (snap.data()?['count'] as num?)?.toInt() ?? 0;

      if (currentCount >= dailyLimitPerUser) {
        state = state.copyWith(
          remainingQueries: 0,
          messages: [
            ...state.messages,
            GeminiChatMessage(
              text:
                  'Ya alcanzaste tu límite de $dailyLimitPerUser consultas diarias con CineMix AI. Tu contador se reiniciará mañana.',
              isUser: false,
            ),
          ],
          isTyping: false,
        );
        return;
      }
    } catch (_) {
      state = state.copyWith(
        messages: [
          ...state.messages,
          GeminiChatMessage(
            text:
                'No pude verificar tu límite diario en este momento. Revisa tu conexión e inténtalo de nuevo.',
            isUser: false,
          ),
        ],
        isTyping: false,
      );
      return;
    }

    final apiHistory = updatedHistory.length > 1
        ? updatedHistory.sublist(1)
        : updatedHistory;

    final structured = await _service.sendMessage(apiHistory);
    final isValid = _isValidAiReply(structured);
    final matchedItems =
        isValid ? await _resolveSeedsInTmdb(structured.seeds) : <SearchResult>[];

    final aiMessage = GeminiChatMessage(
      text: structured.text,
      isUser: false,
      recommendations: matchedItems,
    );

    if (!isValid) {
      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        remainingQueries:
            (dailyLimitPerUser - currentCount).clamp(0, dailyLimitPerUser),
        isTyping: false,
      );
      return;
    }

    try {
      await usageDocRef.set(
        {
          'count': FieldValue.increment(1),
          'date': dateKey,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      final nextCount = currentCount + 1;
      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        remainingQueries:
            (dailyLimitPerUser - nextCount).clamp(0, dailyLimitPerUser),
        isTyping: false,
      );
    } catch (_) {
      state = state.copyWith(
        messages: [...state.messages, aiMessage],
        isTyping: false,
      );
    }
  }

  void clearChat() {
    state = GeminiChatState(
      remainingQueries: state.remainingQueries,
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