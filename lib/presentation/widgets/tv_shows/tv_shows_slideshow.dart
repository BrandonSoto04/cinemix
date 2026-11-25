import 'dart:async';
import 'package:animate_do/animate_do.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class TvShowsSlideshow extends StatefulWidget {
  final List<TvShow> tvShows;

  const TvShowsSlideshow({super.key, required this.tvShows});

  @override
  State<TvShowsSlideshow> createState() => _TvShowsSlideshowState();
}

class _TvShowsSlideshowState extends State<TvShowsSlideshow> {
  final SwiperController _swiperController = SwiperController();
  Timer? _autoplayTimer;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _startAutoplay();
  }

  @override
  void dispose() {
    _autoplayTimer?.cancel();
    _swiperController.dispose();
    super.dispose();
  }

  void _startAutoplay() {
    _autoplayTimer?.cancel();
    if (widget.tvShows.length <= 1) return;

    _autoplayTimer = Timer.periodic(const Duration(milliseconds: 6500), (_) {
      if (!mounted) return;
      final nextIndex = (_currentIndex + 1) % widget.tvShows.length;
      _swiperController.move(nextIndex, animation: true);
    });
  }

  void _handleIndexChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    _startAutoplay();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textStyles = Theme.of(context).textTheme;

    if (widget.tvShows.isEmpty) return const SizedBox.shrink();

    final activeIndex =
        _currentIndex < widget.tvShows.length ? _currentIndex : 0;
    final activeTvShow = widget.tvShows[activeIndex];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 210,
          width: double.infinity,
          child: Swiper(
            controller: _swiperController,
            loop: false,
            viewportFraction: 0.8,
            scale: 0.9,
            autoplay: false,
            duration: 900,
            onIndexChanged: _handleIndexChanged,
            pagination: SwiperPagination(
              margin: const EdgeInsets.only(top: 0),
              builder: DotSwiperPaginationBuilder(
                activeColor: colors.primary,
                color: colors.secondary,
              ),
            ),
            itemCount: widget.tvShows.length,
            itemBuilder: (context, index) =>
                _TvSlide(tvShow: widget.tvShows[index]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
          child: GestureDetector(
            onTap: () => context.push('/tv/${activeTvShow.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeTvShow.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyles.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                _InlineSeeMoreText(
                  text: activeTvShow.overview.isNotEmpty
                      ? activeTvShow.overview
                      : 'Toca para ver la ficha completa, temporadas y tráiler.',
                  style: textStyles.bodySmall?.copyWith(
                    color: Colors.grey.shade700,
                    height: 1.3,
                  ),
                  linkStyle: textStyles.labelMedium?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InlineSeeMoreText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextStyle? linkStyle;

  const _InlineSeeMoreText({
    required this.text,
    this.style,
    this.linkStyle,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textPainter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: 3,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: constraints.maxWidth);

        if (!textPainter.didExceedMaxLines) {
          return RichText(
            text: TextSpan(
              style: style,
              children: [
                TextSpan(text: '$text '),
                TextSpan(text: 'Ver más', style: linkStyle),
              ],
            ),
          );
        }

        const linkText = '... Ver más';
        int low = 0;
        int high = text.length;
        String fittedText = '';

        while (low <= high) {
          final mid = (low + high) ~/ 2;
          final candidate = text.substring(0, mid).trimRight();
          final tp = TextPainter(
            text: TextSpan(
              style: style,
              children: [
                TextSpan(text: candidate),
                TextSpan(text: linkText, style: linkStyle),
              ],
            ),
            maxLines: 3,
            textDirection: TextDirection.ltr,
          )..layout(maxWidth: constraints.maxWidth);

          if (!tp.didExceedMaxLines) {
            fittedText = candidate;
            low = mid + 1;
          } else {
            high = mid - 1;
          }
        }

        return RichText(
          maxLines: 3,
          text: TextSpan(
            style: style,
            children: [
              TextSpan(text: fittedText),
              TextSpan(text: linkText, style: linkStyle),
            ],
          ),
        );
      },
    );
  }
}

class _TvSlide extends StatelessWidget {
  final TvShow tvShow;

  const _TvSlide({required this.tvShow});

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(
          color: Colors.black45,
          blurRadius: 10,
          offset: Offset(0, 10),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 30),
      child: GestureDetector(
        onTap: () => context.push('/tv/${tvShow.id}'),
        child: DecoratedBox(
          decoration: decoration,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              tvShow.backdropPath,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress != null) {
                  return const DecoratedBox(
                    decoration: BoxDecoration(color: Colors.black12),
                  );
                }
                return FadeIn(child: child);
              },
            ),
          ),
        ),
      ),
    );
  }
}