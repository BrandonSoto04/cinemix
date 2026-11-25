import 'package:cinemix/domain/entities/genre_entity.dart';
import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:cinemix/domain/entities/video_entity.dart';

abstract class TvShowsRepository {
  Future<List<TvShow>> getOnTheAir({int page = 1});
  Future<List<TvShow>> getPopular({int page = 1});
  Future<List<TvShow>> getTopRated({int page = 1});
  Future<List<TvShow>> getAiringToday({int page = 1});
  Future<TvShow> getTvShowById(String id);
  Future<List<TvShow>> getSimilarTvShows(String tvId);
  Future<List<GenreEntity>> getTvGenres();
  Future<List<TvShow>> getTvShowsByGenre(int genreId, {int page = 1});
  Future<List<VideoEntity>> getYoutubeVideosByTvShow(String tvId);
}