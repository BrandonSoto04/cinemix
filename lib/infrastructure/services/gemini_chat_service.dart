import 'dart:convert';
import 'package:cinemix/domain/entities/search_result.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiRecommendationSeed {
  final String title;
  final int year;
  final String mediaType;
  final String reason;

  const GeminiRecommendationSeed({
    required this.title,
    required this.year,
    required this.mediaType,
    required this.reason,
  });

  factory GeminiRecommendationSeed.fromJson(Map<String, dynamic> json) {
    return GeminiRecommendationSeed(
      title: (json['title'] ?? '').toString().trim(),
      year: (json['year'] is int)
          ? json['year'] as int
          : int.tryParse(json['year']?.toString() ?? '') ?? 0,
      mediaType:
          (json['mediaType']?.toString().toLowerCase() == 'tv') ? 'tv' : 'movie',
      reason: (json['reason'] ?? '').toString().trim(),
    );
  }
}

class GeminiStructuredReply {
  final String text;
  final List<GeminiRecommendationSeed> seeds;
  final bool quotaOrRateLimited;

  const GeminiStructuredReply({
    required this.text,
    this.seeds = const [],
    this.quotaOrRateLimited = false,
  });
}

class GeminiChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final List<SearchResult> recommendations;

  GeminiChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.recommendations = const [],
  }) : timestamp = timestamp ?? DateTime.now();
}

class GeminiChatService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://generativelanguage.googleapis.com/v1beta',
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 50),
    ),
  );

  String? _cachedModelPath;

  static const String _systemPrompt = '''
Eres CineMix AI, el asistente experto en cine y series dentro de la app CineMix.
Responde siempre en español natural, amigable y conciso.
Devuelve SIEMPRE un JSON válido con:
- "reply": tu respuesta conversacional breve en español (sin usar markdown ni asteriscos).
- "recommendations": una lista de 3 a 4 películas o series concretas que respondan a lo que pide el usuario (si el usuario solo saluda o hace una charla general sin pedir recomendaciones, devuelve "recommendations": []).
Para cada recomendación indica:
- "title": título oficial en español o inglés muy reconocible en TMDB.
- "year": año de estreno numérico.
- "mediaType": "movie" si es película o "tv" si es serie/anime.
- "reason": motivo breve de 1 línea sin spoilers.
''';

  Future<String> _resolveModelPath(String apiKey) async {
    if (_cachedModelPath != null) return _cachedModelPath!;

    try {
      final res = await _dio.get(
        '/models',
        options: Options(headers: {'x-goog-api-key': apiKey}),
      );
      final models = (res.data['models'] as List<dynamic>?) ?? [];
      final compatible = models.where((m) {
        final methods =
            (m['supportedGenerationMethods'] as List<dynamic>?) ?? [];
        final name = ((m['name'] as String?) ?? '').toLowerCase();
        return methods.contains('generateContent') &&
            name.contains('gemini') &&
            !name.contains('2.5') &&
            !name.contains('embedding') &&
            !name.contains('image') &&
            !name.contains('exp');
      }).toList();

      if (compatible.isNotEmpty) {
        final preferred = compatible.firstWhere(
          (m) {
            final n = ((m['name'] as String?) ?? '').toLowerCase();
            return n.contains('3.0-flash') || n.contains('3-flash');
          },
          orElse: () => compatible.firstWhere(
            (m) {
              final n = ((m['name'] as String?) ?? '').toLowerCase();
              return n.contains('flash') && !n.contains('lite');
            },
            orElse: () => compatible.first,
          ),
        );
        _cachedModelPath = '/${preferred['name']}:generateContent';
        return _cachedModelPath!;
      }
    } catch (_) {}

    _cachedModelPath = '/models/gemini-3.0-flash:generateContent';
    return _cachedModelPath!;
  }

  String? _extractPartialReply(String rawJson) {
    final match = RegExp(r'"reply"\s*:\s*"([^"]*)').firstMatch(rawJson);
    if (match == null) return null;
    final extracted = match.group(1)?.trim() ?? '';
    return extracted.isEmpty ? null : extracted;
  }

  Future<GeminiStructuredReply> sendMessage(
    List<GeminiChatMessage> history,
  ) async {
    final apiKey = dotenv.env['GEMINI_API_KEY']?.trim() ?? '';

    if (apiKey.isEmpty || apiKey == 'tu_api_key_de_google_ai_studio') {
      return const GeminiStructuredReply(
        text:
            'Falta configurar GEMINI_API_KEY en tu archivo dotenv para activar el asistente.',
        quotaOrRateLimited: true,
      );
    }

    final recentHistory =
        history.length > 4 ? history.sublist(history.length - 4) : history;

    final contents = recentHistory
        .map(
          (msg) => {
            'role': msg.isUser ? 'user' : 'model',
            'parts': [
              {'text': msg.text}
            ],
          },
        )
        .toList();

    const maxRetries = 1;

    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final endpoint = await _resolveModelPath(apiKey);
        final response = await _dio.post(
          endpoint,
          options: Options(
            headers: {'x-goog-api-key': apiKey},
          ),
          data: {
            'systemInstruction': {
              'parts': [
                {'text': _systemPrompt}
              ],
            },
            'contents': contents,
            'generationConfig': {
              'temperature': 0.75,
              'maxOutputTokens': 1400,
              'responseMimeType': 'application/json',
              'responseSchema': {
                'type': 'OBJECT',
                'properties': {
                  'reply': {'type': 'STRING'},
                  'recommendations': {
                    'type': 'ARRAY',
                    'items': {
                      'type': 'OBJECT',
                      'properties': {
                        'title': {'type': 'STRING'},
                        'year': {'type': 'INTEGER'},
                        'mediaType': {'type': 'STRING'},
                        'reason': {'type': 'STRING'},
                      },
                      'required': ['title', 'year', 'mediaType', 'reason'],
                    },
                  },
                },
                'required': ['reply', 'recommendations'],
              },
            },
          },
        );

        final candidates = response.data['candidates'] as List<dynamic>?;
        if (candidates == null || candidates.isEmpty) {
          return const GeminiStructuredReply(
            text:
                'No pude generar una recomendación en este momento. Intenta reformular tu pregunta.',
            quotaOrRateLimited: true,
          );
        }

        final parts = candidates[0]['content']?['parts'] as List<dynamic>?;
        final rawJson = parts?.map((p) => p['text'] ?? '').join('').trim() ?? '';

        if (rawJson.isEmpty) {
          return const GeminiStructuredReply(
            text: 'No recibí respuesta del modelo. Intenta de nuevo.',
            quotaOrRateLimited: true,
          );
        }

        Map<String, dynamic> decoded;
        try {
          decoded = jsonDecode(rawJson) as Map<String, dynamic>;
        } on FormatException {
          if (attempt < maxRetries) {
            continue;
          }
          final partial = _extractPartialReply(rawJson);
          if (partial != null) {
            return GeminiStructuredReply(text: partial);
          }
          return const GeminiStructuredReply(
            text: 'No recibí respuesta del modelo. Intenta de nuevo.',
            quotaOrRateLimited: true,
          );
        }

        final replyText = (decoded['reply'] ?? '').toString().trim();
        final rawRecs = (decoded['recommendations'] as List<dynamic>?) ?? [];

        final List<GeminiRecommendationSeed> seeds = [];
        for (final item in rawRecs) {
          if (item is Map) {
            final seed = GeminiRecommendationSeed.fromJson(
              Map<String, dynamic>.from(item),
            );
            if (seed.title.isNotEmpty) {
              seeds.add(seed);
            }
          }
        }

        final summaryLines = seeds.isEmpty
            ? ''
            : '\n\n${seeds.map((s) => '•${s.title} (${s.year}):${s.reason}').join('\n')}';

        return GeminiStructuredReply(
          text:
              '${replyText.isNotEmpty ? replyText : 'Aquí tienes algunas opciones:'}$summaryLines',
          seeds: seeds,
        );
      } on DioException catch (e) {
        final statusCode = e.response?.statusCode;
        final serverMsg =
            (e.response?.data?['error']?['message'] ?? '').toString();
        final lowerMsg = serverMsg.toLowerCase();

        final isTimeout = e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionTimeout;

        final isOverloaded = statusCode == 503 ||
            lowerMsg.contains('high demand') ||
            lowerMsg.contains('unavailable') ||
            lowerMsg.contains('overloaded');

        if ((isOverloaded || isTimeout) && attempt < maxRetries) {
          await Future.delayed(const Duration(seconds: 2));
          continue;
        }

        if (statusCode == 429 ||
            lowerMsg.contains('quota') ||
            lowerMsg.contains('exceeded') ||
            isOverloaded ||
            isTimeout) {
          return const GeminiStructuredReply(
            text:
                'Por el momento no puedo generar respuestas nuevas con Gemini. Aquí tienes sugerencias variadas del catálogo:',
            quotaOrRateLimited: true,
          );
        }

        return GeminiStructuredReply(
          text:
              'Por el momento no puedo generar respuestas nuevas con Gemini. Aquí tienes sugerencias variadas del catálogo:',
          quotaOrRateLimited: true,
        );
      } catch (_) {
        return const GeminiStructuredReply(
          text:
              'Por el momento no puedo generar respuestas nuevas con Gemini. Aquí tienes sugerencias variadas del catálogo:',
          quotaOrRateLimited: true,
        );
      }
    }

    return const GeminiStructuredReply(
      text:
          'Por el momento no puedo generar respuestas nuevas con Gemini. Aquí tienes sugerencias variadas del catálogo:',
      quotaOrRateLimited: true,
    );
  }
}