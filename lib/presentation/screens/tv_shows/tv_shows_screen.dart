import 'package:cinemix/presentation/providers/tv_shows/tv_shows_provider.dart';
import 'package:cinemix/presentation/widgets/shared/custom_appbar.dart';
import 'package:cinemix/presentation/widgets/tv_shows/tv_show_horizontal_listview.dart';
import 'package:cinemix/presentation/widgets/tv_shows/tv_shows_slideshow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TvShowsScreen extends ConsumerStatefulWidget {
  static const name = 'tv-shows-screen';

  const TvShowsScreen({super.key});

  @override
  TvShowsScreenState createState() => TvShowsScreenState();
}

class TvShowsScreenState extends ConsumerState<TvShowsScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(onTheAirTvShowsProvider.notifier).loadNextPage();
    ref.read(popularTvShowsProvider.notifier).loadNextPage();
    ref.read(topRatedTvShowsProvider.notifier).loadNextPage();
    ref.read(airingTodayTvShowsProvider.notifier).loadNextPage();
  }

  @override
  Widget build(BuildContext context) {
    final onTheAir = ref.watch(onTheAirTvShowsProvider);
    final popular = ref.watch(popularTvShowsProvider);
    final topRated = ref.watch(topRatedTvShowsProvider);
    final airingToday = ref.watch(airingTodayTvShowsProvider);

    if (onTheAir.isEmpty) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }

    final slideShowTvShows =
        onTheAir.length > 6 ? onTheAir.sublist(0, 6) : onTheAir;

    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          floating: true,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          toolbarHeight: 68,
          title: CustomAppbar(),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return Column(
                children: [
                  TvShowsSlideshow(tvShows: slideShowTvShows),
                  TvShowHorizontalListview(
                    tvShows: onTheAir,
                    title: 'Al Aire',
                    subTitle: 'En emisión',
                    loadNextPage: () => ref
                        .read(onTheAirTvShowsProvider.notifier)
                        .loadNextPage(),
                  ),
                  TvShowHorizontalListview(
                    tvShows: airingToday,
                    title: 'Hoy en TV',
                    subTitle: 'Estrenos hoy',
                    loadNextPage: () => ref
                        .read(airingTodayTvShowsProvider.notifier)
                        .loadNextPage(),
                  ),
                  TvShowHorizontalListview(
                    tvShows: popular,
                    title: 'Populares',
                    subTitle: 'En tendencia',
                    loadNextPage: () => ref
                        .read(popularTvShowsProvider.notifier)
                        .loadNextPage(),
                  ),
                  TvShowHorizontalListview(
                    tvShows: topRated,
                    title: 'Mejor calificadas',
                    subTitle: 'De siempre',
                    loadNextPage: () => ref
                        .read(topRatedTvShowsProvider.notifier)
                        .loadNextPage(),
                  ),
                  const SizedBox(height: 20),
                ],
              );
            },
            childCount: 1,
          ),
        ),
      ],
    );
  }
}