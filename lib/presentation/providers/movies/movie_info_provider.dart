import 'package:cinemix/domain/entities/movie.dart';
import 'package:cinemix/presentation/providers/providers.dart';
import 'package:flutter_riverpod/legacy.dart';

final movieInfoProvider = StateNotifierProvider<MovieMapNotifier,Map<String,Movie>>((ref) {
  final movieRepository = ref.watch(movieRepositoryProvider);
  return MovieMapNotifier(getMovie: movieRepository.getMovieById);
});

/*
  '56789': Movie(...),
  '65657': Movie(...),
  ...
*/

typedef GetMovieCallback = Future<Movie> Function(String movieId);

class MovieMapNotifier extends StateNotifier<Map<String, Movie>> {
  final GetMovieCallback getMovie;

  MovieMapNotifier({required this.getMovie}):super({});

  Future<void> loadMovie(String movieId) async{
    if(state[movieId]!=null) return;

    final movie = await getMovie(movieId);

    state = {...state, movieId: movie};
  }
}