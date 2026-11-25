import 'package:dio/dio.dart';
import 'package:cinemix/config/constants/environment.dart';
import 'package:cinemix/domain/datasources/tv_shows_datasource.dart';
import 'package:cinemix/domain/entities/genre_entity.dart';
import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:cinemix/domain/entities/video_entity.dart';
import 'package:cinemix/infrastructure/mappers/tv_show_mapper.dart';
import 'package:cinemix/infrastructure/models/moviedb/tv_show_details.dart';
import 'package:cinemix/infrastructure/models/moviedb/tvdb_response.dart';

class TvShowMoviedbDatasource extends TvShowsDatasource {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.themoviedb.org/3',
      headers: {
        'Authorization': 'Bearer ${Environment.theMovieDbKey}',
      },
      queryParameters: {
        'language': 'es-MX',
      },
    ),
  );

  List<TvShow> _jsonToTvShows(Map<String, dynamic> json) {
    final tvDBResponse = TvDbResponse.fromJson(json);

    return tvDBResponse.results
        .map((tvdb) => TvShowMapper.tvDbToEntity(tvdb))
        .toList();
  }

  @override
  Future<List<TvShow>> getOnTheAir({int page = 1}) async {
    final response =
        await dio.get('/tv/on_the_air', queryParameters: {'page': page});
    return _jsonToTvShows(response.data);
  }

  @override
  Future<List<TvShow>> getPopular({int page = 1}) async {
    final response =
        await dio.get('/tv/popular', queryParameters: {'page': page});
    return _jsonToTvShows(response.data);
  }

  @override
  Future<List<TvShow>> getTopRated({int page = 1}) async {
    final response =
        await dio.get('/tv/top_rated', queryParameters: {'page': page});
    return _jsonToTvShows(response.data);
  }

  @override
  Future<List<TvShow>> getAiringToday({int page = 1}) async {
    final response =
        await dio.get('/tv/airing_today', queryParameters: {'page': page});
    return _jsonToTvShows(response.data);
  }

  @override
  Future<TvShow> getTvShowById(String id) async {
    final response = await dio.get('/tv/$id');
    if (response.statusCode != 200) {
      throw Exception('TV Show with id: $id not found!!');
    }

    final tvDetails = TvShowDetails.fromJson(response.data);
    return TvShowMapper.tvDetailsToEntity(tvDetails);
  }

  @override
  Future<List<TvShow>> getSimilarTvShows(String tvId) async {
    var response = await dio.get('/tv/$tvId/recommendations');
    var tvShows = _jsonToTvShows(response.data);

    if (tvShows.isEmpty) {
      response = await dio.get('/tv/$tvId/similar');
      tvShows = _jsonToTvShows(response.data);
    }

    return tvShows;
  }

  @override
  Future<List<GenreEntity>> getTvGenres() async {
    final response = await dio.get('/genre/tv/list');
    final genresList = response.data['genres'] as List;
    return genresList
        .map((g) => GenreEntity(id: g['id'], name: g['name']))
        .toList();
  }

  @override
  Future<List<TvShow>> getTvShowsByGenre(int genreId, {int page = 1}) async {
    final response = await dio.get('/discover/tv', queryParameters: {
      'with_genres': genreId,
      'page': page,
      'sort_by': 'popularity.desc',
    });
    return _jsonToTvShows(response.data);
  }

  @override
  Future<List<VideoEntity>> getYoutubeVideosByTvShow(String tvId) async {
    var response = await dio.get('/tv/$tvId/videos');
    var results = response.data['results'] as List? ?? [];

    if (results.isEmpty) {
      response = await dio.get(
        '/tv/$tvId/videos',
        queryParameters: {'language': 'en-US'},
      );
      results = response.data['results'] as List? ?? [];
    }

    return results
        .where((v) => v['site'] == 'YouTube')
        .map((v) => VideoEntity(
              id: v['id'] ?? '',
              name: v['name'] ?? 'Tráiler Oficial',
              youtubeKey: v['key'] ?? '',
              publishedAt: v['published_at'] ?? '',
            ))
        .toList();
  }
}