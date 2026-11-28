import 'package:animate_do/animate_do.dart';
import 'package:cinemix/domain/entities/favorite_item.dart';
import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:cinemix/domain/entities/video_entity.dart';
import 'package:cinemix/presentation/providers/actors/actors_by_tv_show_provider.dart';
import 'package:cinemix/presentation/providers/favorites/favorites_provider.dart';
import 'package:cinemix/presentation/providers/tv_shows/similar_tv_shows_provider.dart';
import 'package:cinemix/presentation/providers/tv_shows/tv_show_info_provider.dart';
import 'package:cinemix/presentation/providers/tv_shows/tv_shows_repository_provider.dart';
import 'package:cinemix/presentation/widgets/shared/media_reviews_section.dart';
import 'package:cinemix/presentation/widgets/tv_shows/tv_show_horizontal_listview.dart';
import 'package:cinemix/presentation/widgets/videos/videos_from_youtube.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class TvShowScreen extends ConsumerStatefulWidget {
  static const name = 'tv-show-screen';
  final String tvId;

  const TvShowScreen({super.key, required this.tvId});

  @override
  TvShowScreenState createState() => TvShowScreenState();
}

class TvShowScreenState extends ConsumerState<TvShowScreen> {
  List<VideoEntity> videos = [];

  @override
  void initState() {
    super.initState();
    ref.read(tvShowInfoProvider.notifier).loadTvShow(widget.tvId);
    ref.read(actorsByTvShowProvider.notifier).loadActors(widget.tvId);
    ref.read(similarTvShowsProvider.notifier).loadSimilarTvShows(widget.tvId);

    ref
        .read(tvShowsRepositoryProvider)
        .getYoutubeVideosByTvShow(widget.tvId)
        .then((loadedVideos) {
      if (mounted) {
        setState(() => videos = loadedVideos);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final TvShow? tvShow = ref.watch(tvShowInfoProvider)[widget.tvId];

    if (tvShow == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        physics: const ClampingScrollPhysics(),
        slivers: [
          _CustomTvSliverAppBar(tvShow: tvShow),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _TvShowDetail(tvShow: tvShow, videos: videos),
              childCount: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _TvShowDetail extends ConsumerWidget {
  final TvShow tvShow;
  final List<VideoEntity> videos;

  const _TvShowDetail({required this.tvShow, required this.videos});

  void _openPosterViewer(BuildContext context) {
    if (tvShow.posterPath.trim().isEmpty) return;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (_) => _TvPosterZoomDialog(
        imageUrl: tvShow.posterPath,
        title: tvShow.name,
      ),
    );
  }

  Widget _buildRatingBadge(double voteAverage) {
    if (voteAverage <= 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF132247).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: const Color(0xFF132247).withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 15,
            color: Color(0xFFD97706),
          ),
          const SizedBox(width: 3),
          Text(
            voteAverage.toStringAsFixed(1),
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0E172A),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final textStyle = Theme.of(context).textTheme;
    final similarTvShows =
        ref.watch(similarTvShowsProvider)[tvShow.id.toString()] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => _openPosterViewer(context),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF132247).withValues(alpha: 0.18),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.network(
                      tvShow.posterPath,
                      width: size.width * 0.25,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      tvShow.name,
                      style: textStyle.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (tvShow.numberOfSeasons != null)
                          Text(
                            '${tvShow.numberOfSeasons} Temporadas • ${tvShow.numberOfEpisodes ?? 0} Episodios',
                            style: textStyle.labelLarge?.copyWith(
                              color: const Color(0xFF1E78D6),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        _buildRatingBadge(tvShow.voteAverage),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (tvShow.overview.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
            child: Text(
              tvShow.overview.trim().replaceAll(RegExp(r'\s+'), ' '),
              textAlign: TextAlign.start,
              style: const TextStyle(
                color: Color(0xFF334155),
                height: 1.42,
                fontSize: 13.5,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...tvShow.genreIds.map(
                (genre) => InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => context.push(
                    '/category-explorer',
                    extra: {
                      'genreName': genre,
                      'isMovies': false,
                      'requestId': DateTime.now().microsecondsSinceEpoch,
                    },
                  ),
                  child: Chip(
                    backgroundColor: Colors.white,
                    side: const BorderSide(
                      color: Color(0xFF0E172A),
                      width: 1.8,
                    ),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    label: Text(
                      genre,
                      style: const TextStyle(
                        color: Color(0xFF0E172A),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        _ActorsByTvShow(tvId: tvShow.id.toString()),
        VideosFromYoutube(videos: videos),
        if (similarTvShows.isNotEmpty)
          TvShowHorizontalListview(
            tvShows: similarTvShows,
            title: 'Sugerencias',
            subTitle: 'Similares',
          ),
        MediaReviewsSection(mediaKey: 'tv_${tvShow.id}'),
        const SizedBox(height: 50),
      ],
    );
  }
}

class _TvPosterZoomDialog extends StatefulWidget {
  final String imageUrl;
  final String title;

  const _TvPosterZoomDialog({
    required this.imageUrl,
    required this.title,
  });

  @override
  State<_TvPosterZoomDialog> createState() => _TvPosterZoomDialogState();
}

class _TvPosterZoomDialogState extends State<_TvPosterZoomDialog> {
  final TransformationController _transformationController =
      TransformationController();

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    if (currentScale > 1.05) {
      _transformationController.value = Matrix4.identity();
    } else {
      _transformationController.value = Matrix4.identity()..scale(2.2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: GestureDetector(
                onDoubleTap: _toggleZoom,
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Image.network(
                    widget.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No se pudo cargar el póster',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              bottom: 18,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Pellizca o toca dos veces para hacer zoom',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActorsByTvShow extends ConsumerWidget {
  final String tvId;

  const _ActorsByTvShow({required this.tvId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actorsByTvShow = ref.watch(actorsByTvShowProvider);

    if (actorsByTvShow[tvId] == null) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final actors = actorsByTvShow[tvId]!;

    return SizedBox(
      height: 292,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: actors.length,
        itemBuilder: (context, index) {
          final actor = actors[index];

          return GestureDetector(
            onTap: () => context.push('/actor/${actor.id}'),
            child: Container(
              padding: const EdgeInsets.all(8.0),
              width: 135,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInRight(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.network(
                        actor.profilePath,
                        height: 176,
                        width: 135,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    actor.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      height: 1.2,
                      color: Color(0xFF0E172A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    actor.character ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                      height: 1.2,
                      color: Color(0xFF132247),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CustomTvSliverAppBar extends ConsumerWidget {
  final TvShow tvShow;

  const _CustomTvSliverAppBar({required this.tvShow});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final favoritesMap = ref.watch(favoritesProvider);
    final isFav = favoritesMap.containsKey('tv_${tvShow.id}');

    return SliverAppBar(
      expandedHeight: size.height * 0.7,
      backgroundColor: const Color(0xFF132247),
      foregroundColor: Colors.white,
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsets.only(left: 12, top: 6, bottom: 6),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0E172A).withValues(alpha: 0.65),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.5,
            ),
          ),
          child: IconButton(
            padding: EdgeInsets.zero,
            icon: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 24,
            ),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/');
              }
            },
          ),
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12, top: 6, bottom: 6),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF0E172A).withValues(alpha: 0.65),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: IconButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                ref.read(favoritesProvider.notifier).toggleFavorite(
                      FavoriteItem(
                        id: tvShow.id,
                        mediaType: 'tv',
                        title: tvShow.name,
                        posterPath: tvShow.posterPath,
                        voteAverage: tvShow.voteAverage,
                      ),
                    );
              },
              icon: Icon(
                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isFav ? Colors.redAccent : Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: 68, right: 64, bottom: 12),
        title: Text(
          tvShow.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 18,
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
          textAlign: TextAlign.start,
        ),
        background: Stack(
          children: [
            SizedBox.expand(
              child: Image.network(tvShow.posterPath, fit: BoxFit.cover),
            ),
            const SizedBox.expand(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black87,
                      Colors.black,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.9, 1.0],
                  ),
                ),
              ),
            ),
            const SizedBox.expand(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black87, Colors.transparent],
                    begin: Alignment.topLeft,
                    stops: [0.0, 0.35],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}