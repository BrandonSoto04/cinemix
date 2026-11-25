import 'package:cinemix/domain/entities/genre_entity.dart';
import 'package:cinemix/domain/entities/movie.dart';
import 'package:cinemix/domain/entities/video_entity.dart';

abstract class MoviesRepository {
  Future<List<Movie>> getNowPlaying({int page = 1});
  Future<List<Movie>> getPopular({int page = 1});
  Future<List<Movie>> getUpcoming({int page = 1});
  Future<List<Movie>> getTopRated({int page = 1});
  Future<Movie> getMovieById(String id);
  Future<List<Movie>> getSimilarMovies(String movieId);
  Future<List<GenreEntity>> getMovieGenres();
  Future<List<Movie>> getMoviesByGenre(int genreId, {int page = 1});
  Future<List<VideoEntity>> getYoutubeVideosByMovie(String movieId);
}