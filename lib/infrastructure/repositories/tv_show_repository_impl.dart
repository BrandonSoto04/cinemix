import 'package:cinemix/domain/datasources/tv_shows_datasource.dart';
import 'package:cinemix/domain/entities/genre_entity.dart';
import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:cinemix/domain/entities/video_entity.dart';
import 'package:cinemix/domain/repositories/tv_shows_repository.dart';

class TvShowRepositoryImpl extends TvShowsRepository {
  final TvShowsDatasource datasource;

  TvShowRepositoryImpl(this.datasource);

  @override
  Future<List<TvShow>> getOnTheAir({int page = 1}) =>
      datasource.getOnTheAir(page: page);

  @override
  Future<List<TvShow>> getPopular({int page = 1}) =>
      datasource.getPopular(page: page);

  @override
  Future<List<TvShow>> getTopRated({int page = 1}) =>
      datasource.getTopRated(page: page);

  @override
  Future<List<TvShow>> getAiringToday({int page = 1}) =>
      datasource.getAiringToday(page: page);

  @override
  Future<TvShow> getTvShowById(String id) => datasource.getTvShowById(id);

  @override
  Future<List<TvShow>> getSimilarTvShows(String tvId) =>
      datasource.getSimilarTvShows(tvId);

  @override
  Future<List<GenreEntity>> getTvGenres() => datasource.getTvGenres();

  @override
  Future<List<TvShow>> getTvShowsByGenre(int genreId, {int page = 1}) =>
      datasource.getTvShowsByGenre(genreId, page: page);

  @override
  Future<List<VideoEntity>> getYoutubeVideosByTvShow(String tvId) =>
      datasource.getYoutubeVideosByTvShow(tvId);
}