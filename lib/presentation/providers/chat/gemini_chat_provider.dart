import 'dart:math' as math;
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
    this.remainingQueries = GeminiChatNotifier.dailySharedLimit,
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
  static const int dailySharedLimit = 15;

  late final GeminiChatService _service;
  late final SearchRepository _searchRepository;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final math.Random _random = math.Random();

  static const Map<String, List<String>> _genreQueries = {
    'accion': ['acción', 'misión', 'guerra', 'aventuras'],
    'terror': ['terror', 'horror', 'miedo', 'paranormal'],
    'comedia': ['comedia', 'risa', 'familia', 'locura'],
    'suspenso': ['suspenso', 'thriller', 'misterio', 'crimen'],
    'ciencia': ['ciencia ficción', 'espacio', 'futuro', 'galaxia'],
    'romance': ['romance', 'amor', 'historia de amor', 'drama'],
    'drama': ['drama', 'vida', 'historia', 'emoción'],
    'animacion': ['animación', 'animada', 'pixar', 'disney'],
    'serie': ['serie', 'temporada', 'drama', 'misterio'],
    'series': ['serie', 'temporada', 'comedia', 'suspenso'],
  };

  static const List<String> _varietyFallbackQueries = [
    'película',
    'serie',
    'acción',
    'comedia',
    'aventura',
    'misterio',
    'drama',
    'fantasía',
  ];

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
            remainingQueries: state.remainingQueries,
          );
          refreshRemainingQueries();
        }
      } else if (next.authStatus == AuthStatus.notAuthenticated &&
          previous?.authStatus != AuthStatus.notAuthenticated) {
        state = GeminiChatState(
          messages: _welcomeMessages(),
          isTyping: false,
          remainingQueries: dailySharedLimit,
        );
      }
    });

    Future.microtask(() => refreshRemainingQueries());

    return GeminiChatState(
      remainingQueries: dailySharedLimit,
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
    try {
      final snap = await _firestore
          .collection('ai_global_usage')
          .doc(_todayKey())
          .get();
      final currentCount = (snap.data()?['count'] as num?)?.toInt() ?? 0;
      final left = (dailySharedLimit - currentCount).clamp(0, dailySharedLimit);
      state = state.copyWith(remainingQueries: left);
    } catch (_) {}
  }

  String _normalizeText(String input) {
    return input
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n')
        .trim();
  }

  List<String> _extractKeywords(String rawQuery) {
    final normalized = _normalizeText(rawQuery);
    const stopWords = {
      'de',
      'la',
      'el',
      'los',
      'las',
      'un',
      'una',
      'unos',
      'unas',
      'para',
      'por',
      'que',
      'con',
      'sin',
      'mas',
      'más',
      'algo',
      'pelicula',
      'peliculas',
      'peli',
      'pelis',
      'serie',
      'series',
      'recomiendame',
      'recomienda',
      'quiero',
      'ver',
      'dame',
      'otras',
      'opciones',
      'distintas',
      'buenas',
      'mejor',
      'hoy',
    };

    final words = normalized
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 2 && !stopWords.contains(w))
        .toList();

    return words.take(3).toList();
  }

  Future<List<SearchResult>> _buildFallbackRecommendations(
    String userQuery,
  ) async {
    final normalized = _normalizeText(userQuery);
    final keywords = _extractKeywords(userQuery);

    String? matchedGenreKey;
    for (final entry in _genreQueries.entries) {
      final keyNorm = _normalizeText(entry.key);
      if (normalized.contains(keyNorm) ||
          keywords.any((k) => keyNorm.contains(k) || k.contains(keyNorm))) {
        matchedGenreKey = entry.key;
        break;
      }
    }

    final candidateQueries = <String>[];
    if (userQuery.trim().length >= 2) {
      candidateQueries.add(userQuery.trim());
    }
    if (matchedGenreKey != null) {
      final extraTerms =
          List<String>.from(_genreQueries[matchedGenreKey]!)..shuffle(_random);
      candidateQueries.addAll(extraTerms.take(2));
    } else if (keywords.isNotEmpty) {
      candidateQueries.addAll(keywords);
    }

    final shuffledVariety = List<String>.from(_varietyFallbackQueries)
      ..shuffle(_random);
    candidateQueries.addAll(shuffledVariety.take(2));

    final bool wantsTvOnly =
        normalized.contains('serie') || normalized.contains('anime');
    final bool wantsMovieOnly =
        normalized.contains('pelicula') || normalized.contains('peli');

    final collected = <SearchResult>[];
    final seen = <String>{};

    for (final q in candidateQueries) {
      try {
        final rawResults = await _searchRepository.searchMulti(q);
        final filtered = rawResults.where((r) {
          if (r.mediaType != 'movie' && r.mediaType != 'tv') return false;
          if (wantsTvOnly && r.mediaType != 'tv') return false;
          if (wantsMovieOnly && r.mediaType != 'movie') return false;
          return true;
        }).toList()
          ..shuffle(_random);

        for (final item in filtered) {
          final idKey = '${item.mediaType}_${item.id}';
          if (seen.add(idKey)) {
            collected.add(item);
            if (collected.length >= 4) break;
          }
        }
        if (collected.length >= 4) break;
      } catch (_) {}
    }

    collected.shuffle(_random);
    return collected.take(4).toList();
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
                'Inicia sesión en tu cuenta de CineMix para usar el asistente con el límite diario de $dailySharedLimit consultas.',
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
    final usageDocRef = _firestore.collection('ai_global_usage').doc(dateKey);

    int currentCount = 0;

    try {
      final snap = await usageDocRef.get();
      currentCount = (snap.data()?['count'] as num?)?.toInt() ?? 0;

      if (currentCount >= dailySharedLimit) {
        final fallbackCards = await _buildFallbackRecommendations(text);
        final fallbackText = fallbackCards.isNotEmpty
            ? 'Se agotó el límite diario de $dailySharedLimit consultas de CineMix AI. Por el momento no puedo generar respuestas nuevas, pero aquí tienes opciones del catálogo para seguir explorando:'
            : 'Se agotó el límite diario de $dailySharedLimit consultas de CineMix AI. El contador se restablecerá mañana.';

        state = state.copyWith(
          remainingQueries: 0,
          messages: [
            ...state.messages,
            GeminiChatMessage(
              text: fallbackText,
              isUser: false,
              recommendations: fallbackCards,
            ),
          ],
          isTyping: false,
        );
        return;
      }
    } catch (_) {
      final fallbackCards = await _buildFallbackRecommendations(text);
      state = state.copyWith(
        messages: [
          ...state.messages,
          GeminiChatMessage(
            text: fallbackCards.isNotEmpty
                ? 'Por el momento no puedo generar respuestas nuevas con Gemini, pero aquí tienes sugerencias variadas del catálogo:'
                : 'No pude verificar el límite diario en este momento. Revisa tu conexión e inténtalo de nuevo.',
            isUser: false,
            recommendations: fallbackCards,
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

    if (structured.quotaOrRateLimited || structured.seeds.isEmpty) {
      final fallbackCards = await _buildFallbackRecommendations(text);
      final bulletLines = fallbackCards.isEmpty
          ? ''
          : '\n\n${fallbackCards.map((item) => '• ${item.title} (${item.mediaType == 'tv' ? 'Serie' : 'Película'})').join('\n')}';

      final fallbackMessage = GeminiChatMessage(
        text: fallbackCards.isNotEmpty
            ? 'Por el momento no puedo generar respuestas nuevas con Gemini, pero aquí tienes sugerencias variadas según lo que buscas:$bulletLines'
            : 'Por el momento no puedo generar respuestas nuevas con Gemini. Intenta con otra palabra clave o vuelve más tarde.',
        isUser: false,
        recommendations: fallbackCards,
      );

      state = state.copyWith(
        messages: [...state.messages, fallbackMessage],
        remainingQueries:
            (dailySharedLimit - currentCount).clamp(0, dailySharedLimit),
        isTyping: false,
      );
      return;
    }

    final matchedItems = await _resolveSeedsInTmdb(structured.seeds);
    final aiMessage = GeminiChatMessage(
      text: structured.text,
      isUser: false,
      recommendations: matchedItems,
    );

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
            (dailySharedLimit - nextCount).clamp(0, dailySharedLimit),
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