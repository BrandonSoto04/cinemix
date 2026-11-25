import 'package:dio/dio.dart';
import 'package:cinemix/config/constants/environment.dart';
import 'package:cinemix/domain/datasources/search_datasource.dart';
import 'package:cinemix/domain/entities/search_result.dart';

class SearchMoviedbDatasource extends SearchDatasource {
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

  @override
  Future<List<SearchResult>> searchMulti(String query) async {
    if (query.trim().isEmpty) return [];

    final response = await dio.get('/search/multi', queryParameters: {
      'query': query,
    });

    final results = response.data['results'] as List? ?? [];

    return results.map((item) {
      final mediaType = item['media_type'] ?? 'movie';

      if (mediaType == 'person') {
        final profilePath = item['profile_path'] ?? '';
        final knownForList = item['known_for'] as List? ?? [];
        final knownTitles = knownForList
            .map((k) => k['title'] ?? k['name'] ?? '')
            .where((t) => t.toString().isNotEmpty)
            .take(2)
            .join(', ');

        return SearchResult(
          id: item['id'],
          mediaType: 'person',
          title: item['name'] ?? 'Sin nombre',
          subtitle: knownTitles.isNotEmpty
              ? 'Conocido por: $knownTitles'
              : (item['known_for_department'] ?? 'Actor / Actriz'),
          imagePath: profilePath.isNotEmpty
              ? 'https://image.tmdb.org/t/p/w500$profilePath'
              : 'https://st3.depositphotos.com/4111759/13425/v/600/depositphotos_134255710-stock-illustration-avatar-vector-male-profile-gray.jpg',
          voteAverage: 0.0,
        );
      }

      if (mediaType == 'tv') {
        final posterPath = item['poster_path'] ?? '';
        return SearchResult(
          id: item['id'],
          mediaType: 'tv',
          title: item['name'] ?? 'Sin título',
          subtitle: item['overview'] ?? '',
          imagePath: posterPath.isNotEmpty
              ? 'https://image.tmdb.org/t/p/w500$posterPath'
              : 'https://st4.depositphotos.com/14953852/22772/v/450/depositphotos_227724992-stock-illustration-image-available-icon-flat-vector.jpg',
          voteAverage: (item['vote_average'] ?? 0).toDouble(),
        );
      }

      final posterPath = item['poster_path'] ?? '';
      return SearchResult(
        id: item['id'],
        mediaType: 'movie',
        title: item['title'] ?? 'Sin título',
        subtitle: item['overview'] ?? '',
        imagePath: posterPath.isNotEmpty
            ? 'https://image.tmdb.org/t/p/w500$posterPath'
            : 'https://st4.depositphotos.com/14953852/22772/v/450/depositphotos_227724992-stock-illustration-image-available-icon-flat-vector.jpg',
        voteAverage: (item['vote_average'] ?? 0).toDouble(),
      );
    }).toList();
  }
}