import 'package:cinemix/domain/datasources/movies_datasource.dart';
import 'package:cinemix/domain/entities/genre_entity.dart';
import 'package:cinemix/domain/entities/movie.dart';
import 'package:cinemix/domain/entities/video_entity.dart';
import 'package:cinemix/domain/repositories/movies_repository.dart';

class MovieRepositoryImpl extends MoviesRepository {
  final MoviesDatasource datasource;

  MovieRepositoryImpl(this.datasource);

  @override
  Future<List<Movie>> getNowPlaying({int page = 1}) =>
      datasource.getNowPlaying(page: page);

  @override
  Future<List<Movie>> getPopular({int page = 1}) =>
      datasource.getPopular(page: page);

  @override
  Future<List<Movie>> getTopRated({int page = 1}) =>
      datasource.getTopRated(page: page);

  @override
  Future<List<Movie>> getUpcoming({int page = 1}) =>
      datasource.getUpcoming(page: page);

  @override
  Future<Movie> getMovieById(String id) => datasource.getMovieById(id);

  @override
  Future<List<Movie>> getSimilarMovies(String movieId) =>
      datasource.getSimilarMovies(movieId);

  @override
  Future<List<GenreEntity>> getMovieGenres() => datasource.getMovieGenres();

  @override
  Future<List<Movie>> getMoviesByGenre(int genreId, {int page = 1}) =>
      datasource.getMoviesByGenre(genreId, page: page);

  @override
  Future<List<VideoEntity>> getYoutubeVideosByMovie(String movieId) =>
      datasource.getYoutubeVideosByMovie(movieId);
}