import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:cinemix/presentation/providers/tv_shows/tv_shows_repository_provider.dart';
import 'package:flutter_riverpod/legacy.dart';

typedef TvShowMap = Map<String, TvShow>;
typedef GetTvShowCallback = Future<TvShow> Function(String tvId);

final tvShowInfoProvider =
    StateNotifierProvider<TvShowMapNotifier, TvShowMap>((ref) {
  final tvShowRepository = ref.watch(tvShowsRepositoryProvider);
  return TvShowMapNotifier(getTvShow: tvShowRepository.getTvShowById);
});

class TvShowMapNotifier extends StateNotifier<TvShowMap> {
  final GetTvShowCallback getTvShow;

  TvShowMapNotifier({required this.getTvShow}) : super({});

  Future<void> loadTvShow(String tvId) async {
    if (state[tvId] != null) return;

    final tvShow = await getTvShow(tvId);
    state = {...state, tvId: tvShow};
  }
}