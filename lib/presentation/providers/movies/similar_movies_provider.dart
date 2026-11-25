import 'package:cinemix/domain/entities/movie.dart';
import 'package:cinemix/presentation/providers/movies/movies_repository_provider.dart';
import 'package:flutter_riverpod/legacy.dart';

typedef SimilarMoviesMap = Map<String, List<Movie>>;
typedef GetSimilarMoviesCallback = Future<List<Movie>> Function(String movieId);

final similarMoviesProvider =
    StateNotifierProvider<SimilarMoviesNotifier, SimilarMoviesMap>((ref) {
  final repository = ref.watch(movieRepositoryProvider);
  return SimilarMoviesNotifier(getSimilarMovies: repository.getSimilarMovies);
});

class SimilarMoviesNotifier extends StateNotifier<SimilarMoviesMap> {
  final GetSimilarMoviesCallback getSimilarMovies;

  SimilarMoviesNotifier({required this.getSimilarMovies}) : super({});

  Future<void> loadSimilarMovies(String movieId) async {
    if (state[movieId] != null) return;

    final movies = await getSimilarMovies(movieId);
    state = {...state, movieId: movies};
  }
}