import 'dart:async';
import 'dart:math' as math;
import 'package:animate_do/animate_do.dart';
import 'package:cinemix/domain/entities/search_result.dart';
import 'package:cinemix/infrastructure/services/gemini_chat_service.dart';
import 'package:cinemix/presentation/providers/auth/auth_provider.dart';
import 'package:cinemix/presentation/providers/chat/gemini_chat_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class GeminiFloatingBar extends ConsumerStatefulWidget {
  const GeminiFloatingBar({super.key});

  @override
  ConsumerState<GeminiFloatingBar> createState() => _GeminiFloatingBarState();
}

class _GeminiFloatingBarState extends ConsumerState<GeminiFloatingBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;
  Timer? _hidePromptTimer;
  bool _showWelcomeHint = false;
  bool _hasShownHintThisSession = false;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _evaluateWelcomeHint(ref.read(authProvider));
    });
  }

  void _evaluateWelcomeHint(AuthState authState) {
    if (_hasShownHintThisSession) return;

    if (authState.authStatus == AuthStatus.authenticated &&
        authState.user != null) {
      _hasShownHintThisSession = true;
      Future.delayed(const Duration(milliseconds: 650), () {
        if (!mounted) return;
        setState(() => _showWelcomeHint = true);

        _hidePromptTimer?.cancel();
        _hidePromptTimer = Timer(const Duration(seconds: 6), () {
          if (mounted) {
            setState(() => _showWelcomeHint = false);
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _hidePromptTimer?.cancel();
    _glowController.dispose();
    super.dispose();
  }

  void _openGeminiSheet(BuildContext context) {
    if (_showWelcomeHint) {
      _hidePromptTimer?.cancel();
      setState(() => _showWelcomeHint = false);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (_) => const _GeminiChatBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next.authStatus == AuthStatus.authenticated) {
        _evaluateWelcomeHint(next);
      } else if (next.authStatus == AuthStatus.notAuthenticated) {
        _hasShownHintThisSession = false;
        if (_showWelcomeHint) {
          setState(() => _showWelcomeHint = false);
        }
      }
    });

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        final angle = _glowController.value * 2 * math.pi;

        const geminiColors = [
          Color(0xFF4285F4),
          Color(0xFF9B72CB),
          Color(0xFFD96570),
          Color(0xFF4285F4),
        ];

        return Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => _openGeminiSheet(context),
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 6,
                      spreadRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: CustomPaint(
                  painter: _GeminiCircleBorderPainter(
                    angle: angle,
                    colors: geminiColors,
                  ),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: const [
                          Color(0xFF4285F4),
                          Color(0xFF9B72CB),
                          Color(0xFFD96570),
                        ],
                        transform: GradientRotation(angle),
                      ),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: _showWelcomeHint
                  ? Padding(
                      key: const ValueKey('welcome_hint'),
                      padding: const EdgeInsets.only(left: 10),
                      child: GestureDetector(
                        onTap: () => _openGeminiSheet(context),
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.66,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1E1F24)
                                : Colors.white,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(8),
                              topRight: Radius.circular(20),
                              bottomLeft: Radius.circular(20),
                              bottomRight: Radius.circular(20),
                            ),
                            border: Border.all(
                              color: const Color(0xFF9B72CB)
                                  .withValues(alpha: 0.25),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 5,
                                spreadRadius: 0,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  '¿No sabes qué ver? Usa la IA de Gemini para elegir',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        height: 1.25,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              GestureDetector(
                                onTap: () {
                                  _hidePromptTimer?.cancel();
                                  setState(() => _showWelcomeHint = false);
                                },
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 16,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('empty_hint')),
            ),
          ],
        );
      },
    );
  }
}

class _GeminiCircleBorderPainter extends CustomPainter {
  final double angle;
  final List<Color> colors;

  _GeminiCircleBorderPainter({
    required this.angle,
    required this.colors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width / 2) - 1.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..shader = SweepGradient(
        colors: colors,
        transform: GradientRotation(angle),
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _GeminiCircleBorderPainter oldDelegate) =>
      oldDelegate.angle != angle;
}

class _GeminiChatBottomSheet extends ConsumerStatefulWidget {
  const _GeminiChatBottomSheet();

  @override
  ConsumerState<_GeminiChatBottomSheet> createState() =>
      _GeminiChatBottomSheetState();
}

class _GeminiChatBottomSheetState
    extends ConsumerState<_GeminiChatBottomSheet> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  static const List<String> _initialPromptPool = [
    'Películas de suspenso que me atrapen',
    'Series cortas para maratonear hoy',
    'Algo parecido a Interestelar',
    'Comedias buenas para ver en familia',
    'Películas de ciencia ficción infravaloradas',
    'Thrillers psicológicos con finales inesperados',
    'Series de misterio tipo Dark o Severance',
    'Películas de acción rápidas y entretenidas',
    'Joyas ocultas del cine de terror moderno',
    'Películas basadas en hechos reales imperdibles',
    'Anime o animación adulta con gran historia',
    'Películas románticas que no sean clichés',
  ];

  static const List<String> _followUpPromptPool = [
    'Dame otras 3 opciones distintas',
    '¿Cuál de esas tiene más suspenso?',
    'Prefiero algo más reciente (2022-2026)',
    'Recomiéndame ahora una serie similar',
    'Algo más corto, de menos de 2 horas',
    '¿Cuál tiene mejor calificación de la crítica?',
  ];

  late List<String> _activePrompts;

  @override
  void initState() {
    super.initState();
    _rotatePrompts(isFollowUp: false);
    _scrollToBottom(immediate: true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(geminiChatProvider.notifier).refreshRemainingQueries();
      }
    });
  }

  void _rotatePrompts({required bool isFollowUp}) {
    final source = List<String>.from(
      isFollowUp ? _followUpPromptPool : _initialPromptPool,
    )..shuffle(math.Random());
    _activePrompts = source.take(4).toList();
  }

  void _scrollToBottom({bool immediate = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (immediate) {
        _scrollController.jumpTo(target);
      } else {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    final text = preset ?? _textController.text;
    if (text.trim().isEmpty) return;

    if (preset == null) _textController.clear();
    ref.read(geminiChatProvider.notifier).askGemini(text);
    setState(() => _rotatePrompts(isFollowUp: true));
    _scrollToBottom();
  }

  void _openMediaItem(SearchResult item) {
    if (item.mediaType == 'tv') {
      context.push('/tv/${item.id}');
    } else {
      context.push('/movie/${item.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(geminiChatProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    ref.listen<AuthState>(authProvider, (previous, next) {
      final prevId = previous?.user?.id.trim() ?? '';
      final nextId = next.user?.id.trim() ?? '';
      if (prevId != nextId || previous?.authStatus != next.authStatus) {
        setState(() => _rotatePrompts(isFollowUp: false));
      }
    });

    ref.listen<GeminiChatState>(geminiChatProvider, (previous, next) {
      if (previous?.messages.length != next.messages.length ||
          previous?.isTyping != next.isTyping) {
        _scrollToBottom();
      }
    });

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 42,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
            child: Row(
              children: [
                Container(
                  height: 34,
                  width: 34,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF4285F4),
                        Color(0xFF9B72CB),
                        Color(0xFFD96570),
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CineMix AI • Gemini',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      Text(
                        'Toca una tarjeta para abrirla en CineMix',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Limpiar chat y nuevas ideas',
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () {
                    ref.read(geminiChatProvider.notifier).clearChat();
                    setState(() => _rotatePrompts(isFollowUp: false));
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              itemCount:
                  chatState.messages.length + (chatState.isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == chatState.messages.length && chatState.isTyping) {
                  return const _TypingBubble();
                }
                final msg = chatState.messages[index];
                return _ChatBubble(
                  message: msg,
                  onSelectMedia: _openMediaItem,
                );
              },
            ),
          ),
          if (!chatState.isTyping)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: _activePrompts.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final prompt = _activePrompts[index];
                    return ActionChip(
                      label: Text(
                        prompt,
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () => _send(prompt),
                    );
                  },
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Te quedan ${chatState.remainingQueries} consultas por hoy',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Pregúntale sobre películas o series...',
                      filled: true,
                      fillColor: Colors.grey.withValues(alpha: 0.1),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(26),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF4285F4),
                        Color(0xFF9B72CB),
                      ],
                    ),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                    onPressed: chatState.isTyping ? null : () => _send(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final GeminiChatMessage message;
  final ValueChanged<SearchResult> onSelectMedia;

  const _ChatBubble({
    required this.message,
    required this.onSelectMedia,
  });

  String _cleanMarkdown(String raw) {
    return raw
        .replaceAll('**', '')
        .replaceAll('*', '•')
        .replaceAll('• •', '•');
  }

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasCards = !isUser && message.recommendations.isNotEmpty;

    return FadeInUp(
      duration: const Duration(milliseconds: 220),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Align(
            alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              margin: EdgeInsets.only(bottom: hasCards ? 8 : 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.80,
              ),
              decoration: BoxDecoration(
                color: isUser
                    ? const Color(0xFF4285F4)
                    : Colors.grey.withValues(alpha: 0.13),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
              ),
              child: Text(
                isUser ? message.text : _cleanMarkdown(message.text),
                style: TextStyle(
                  color: isUser
                      ? Colors.white
                      : (isDark ? Colors.white : Colors.black87),
                  fontSize: 14,
                  height: 1.35,
                ),
              ),
            ),
          ),
          if (hasCards)
            Container(
              height: 205,
              margin: const EdgeInsets.only(bottom: 14),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: message.recommendations.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = message.recommendations[index];
                  return _RecommendedPosterCard(
                    item: item,
                    onTap: () => onSelectMedia(item),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _RecommendedPosterCard extends StatelessWidget {
  final SearchResult item;
  final VoidCallback onTap;

  const _RecommendedPosterCard({
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTv = item.mediaType == 'tv';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 120,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1F24) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFF9B72CB).withValues(alpha: 0.30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(13)),
              child: Stack(
                children: [
                  SizedBox(
                    height: 144,
                    width: 120,
                    child: Image.network(
                      item.imagePath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.movie_outlined, size: 32),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isTv ? 'SERIE' : 'PELI',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                  if (item.voteAverage > 0)
                    Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: Colors.amber,
                              size: 12,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              item.voteAverage.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
              child: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 11.5,
                      height: 1.15,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 10),
            Text(
              'Gemini está buscando en CineMix...',
              style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}