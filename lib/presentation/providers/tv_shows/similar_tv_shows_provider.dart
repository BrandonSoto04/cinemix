import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:cinemix/presentation/providers/tv_shows/tv_shows_repository_provider.dart';
import 'package:flutter_riverpod/legacy.dart';

typedef SimilarTvShowsMap = Map<String, List<TvShow>>;
typedef GetSimilarTvShowsCallback = Future<List<TvShow>> Function(String tvId);

final similarTvShowsProvider =
    StateNotifierProvider<SimilarTvShowsNotifier, SimilarTvShowsMap>((ref) {
  final repository = ref.watch(tvShowsRepositoryProvider);
  return SimilarTvShowsNotifier(getSimilarTv: repository.getSimilarTvShows);
});

class SimilarTvShowsNotifier extends StateNotifier<SimilarTvShowsMap> {
  final GetSimilarTvShowsCallback getSimilarTv;

  SimilarTvShowsNotifier({required this.getSimilarTv}) : super({});

  Future<void> loadSimilarTvShows(String tvId) async {
    if (state[tvId] != null) return;

    final tvShows = await getSimilarTv(tvId);
    state = {...state, tvId: tvShows};
  }
}