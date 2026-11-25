import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:cinemix/presentation/providers/tv_shows/tv_shows_repository_provider.dart';
import 'package:flutter_riverpod/legacy.dart';

final onTheAirTvShowsProvider =
    StateNotifierProvider<TvShowsNotifier, List<TvShow>>((ref) {
  final fetchMore = ref.watch(tvShowsRepositoryProvider).getOnTheAir;
  return TvShowsNotifier(fetchMoreTvShows: fetchMore);
});

final popularTvShowsProvider =
    StateNotifierProvider<TvShowsNotifier, List<TvShow>>((ref) {
  final fetchMore = ref.watch(tvShowsRepositoryProvider).getPopular;
  return TvShowsNotifier(fetchMoreTvShows: fetchMore);
});

final topRatedTvShowsProvider =
    StateNotifierProvider<TvShowsNotifier, List<TvShow>>((ref) {
  final fetchMore = ref.watch(tvShowsRepositoryProvider).getTopRated;
  return TvShowsNotifier(fetchMoreTvShows: fetchMore);
});

final airingTodayTvShowsProvider =
    StateNotifierProvider<TvShowsNotifier, List<TvShow>>((ref) {
  final fetchMore = ref.watch(tvShowsRepositoryProvider).getAiringToday;
  return TvShowsNotifier(fetchMoreTvShows: fetchMore);
});

typedef TvShowCallback = Future<List<TvShow>> Function({int page});

class TvShowsNotifier extends StateNotifier<List<TvShow>> {
  int currentPage = 0;
  bool isLoading = false;
  TvShowCallback fetchMoreTvShows;

  TvShowsNotifier({required this.fetchMoreTvShows}) : super([]);

  Future<void> loadNextPage() async {
    if (isLoading) return;
    isLoading = true;
    currentPage++;

    final List<TvShow> tvShows = await fetchMoreTvShows(page: currentPage);
    state = [...state, ...tvShows];

    await Future.delayed(const Duration(milliseconds: 300));
    isLoading = false;
  }
}