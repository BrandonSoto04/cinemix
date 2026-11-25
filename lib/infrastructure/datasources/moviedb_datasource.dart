import 'package:dio/dio.dart';
import 'package:cinemix/config/constants/environment.dart';
import 'package:cinemix/domain/datasources/movies_datasource.dart';
import 'package:cinemix/domain/entities/genre_entity.dart';
import 'package:cinemix/domain/entities/movie.dart';
import 'package:cinemix/domain/entities/video_entity.dart';
import 'package:cinemix/infrastructure/mappers/movie_mapper.dart';
import 'package:cinemix/infrastructure/models/moviedb/movie_details.dart';
import 'package:cinemix/infrastructure/models/moviedb/moviedb_response.dart';

class MoviedbDatasource extends MoviesDatasource {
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

  List<Movie> _jsonToMovies(Map<String, dynamic> json) {
    final movieDBResponse = MovieDbResponse.fromJson(json);

    return movieDBResponse.results
        .map((moviedb) => MovieMapper.movieDbToEntity(moviedb))
        .toList();
  }

  @override
  Future<List<Movie>> getNowPlaying({int page = 1}) async {
    final now = DateTime.now();
    final minDate = now.subtract(const Duration(days: 60));
    final maxDateStr = now.toIso8601String().split('T').first;
    final minDateStr = minDate.toIso8601String().split('T').first;

    final response = await dio.get('/discover/movie', queryParameters: {
      'page': page,
      'region': 'MX',
      'sort_by': 'popularity.desc',
      'with_release_type': '3',
      'without_genres': '99,10770',
      'vote_count.gte': 50,
      'release_date.gte': minDateStr,
      'release_date.lte': maxDateStr,
    });
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getPopular({int page = 1}) async {
    final response =
        await dio.get('/movie/popular', queryParameters: {'page': page});
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getTopRated({int page = 1}) async {
    final response =
        await dio.get('/movie/top_rated', queryParameters: {'page': page});
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<Movie>> getUpcoming({int page = 1}) async {
    final response =
        await dio.get('/movie/upcoming', queryParameters: {'page': page});
    return _jsonToMovies(response.data);
  }

  @override
  Future<Movie> getMovieById(String id) async {
    final response = await dio.get('/movie/$id');
    if (response.statusCode != 200) {
      throw Exception('Movie with id: $id not found!!');
    }

    final movieDetails = MovieDetails.fromJson(response.data);
    return MovieMapper.movieDetailsToEntity(movieDetails);
  }

  @override
  Future<List<Movie>> getSimilarMovies(String movieId) async {
    var response = await dio.get('/movie/$movieId/recommendations');
    var movies = _jsonToMovies(response.data);

    if (movies.isEmpty) {
      response = await dio.get('/movie/$movieId/similar');
      movies = _jsonToMovies(response.data);
    }

    return movies;
  }

  @override
  Future<List<GenreEntity>> getMovieGenres() async {
    final response = await dio.get('/genre/movie/list');
    final genresList = response.data['genres'] as List;
    return genresList
        .map((g) => GenreEntity(id: g['id'], name: g['name']))
        .toList();
  }

  @override
  Future<List<Movie>> getMoviesByGenre(int genreId, {int page = 1}) async {
    final response = await dio.get('/discover/movie', queryParameters: {
      'with_genres': genreId,
      'page': page,
      'sort_by': 'popularity.desc',
    });
    return _jsonToMovies(response.data);
  }

  @override
  Future<List<VideoEntity>> getYoutubeVideosByMovie(String movieId) async {
    var response = await dio.get('/movie/$movieId/videos');
    var results = response.data['results'] as List? ?? [];

    if (results.isEmpty) {
      response = await dio.get(
        '/movie/$movieId/videos',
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