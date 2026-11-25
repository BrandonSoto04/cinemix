import 'package:dio/dio.dart';
import 'package:cinemix/config/constants/environment.dart';
import 'package:cinemix/domain/datasources/actors_datasource.dart';
import 'package:cinemix/domain/entities/actor.dart';
import 'package:cinemix/domain/entities/actor_details.dart';
import 'package:cinemix/infrastructure/mappers/actor_mapper.dart';
import 'package:cinemix/infrastructure/models/moviedb/credits_response.dart';

class ActorMovieDbDatasource extends ActorsDatasource {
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
  Future<List<Actor>> getActorsByMovie(String movieId) async {
    final response = await dio.get('/movie/$movieId/credits');
    final castResponse = CreditsResponse.fromJson(response.data);

    return castResponse.cast
        .map((cast) => ActorMapper.castToEntity(cast))
        .toList();
  }

  @override
  Future<List<Actor>> getActorsByTvShow(String tvId) async {
    final response = await dio.get('/tv/$tvId/credits');
    final castResponse = CreditsResponse.fromJson(response.data);

    return castResponse.cast
        .map((cast) => ActorMapper.castToEntity(cast))
        .toList();
  }

  @override
  Future<ActorDetails> getActorDetails(String personId) async {
    final responses = await Future.wait([
      dio.get('/person/$personId'),
      dio.get('/person/$personId/combined_credits'),
    ]);

    final personData = responses[0].data;
    final creditsData = responses[1].data;

    final rawCast = creditsData['cast'] as List? ?? [];
    final credits = rawCast.map((c) {
      final mediaType = c['media_type'] ?? 'movie';
      final poster = c['poster_path'] ?? '';
      return ActorCredit(
        id: c['id'],
        mediaType: mediaType,
        title: (mediaType == 'tv' ? c['name'] : c['title']) ?? 'Sin título',
        character: c['character'] ?? '',
        posterPath: poster.isNotEmpty
            ? 'https://image.tmdb.org/t/p/w500$poster'
            : 'https://st4.depositphotos.com/14953852/22772/v/450/depositphotos_227724992-stock-illustration-image-available-icon-flat-vector.jpg',
        voteAverage: (c['vote_average'] ?? 0).toDouble(),
      );
    }).toList();

    final profilePath = personData['profile_path'] ?? '';

    return ActorDetails(
      id: personData['id'],
      name: personData['name'] ?? 'Sin nombre',
      biography: (personData['biography'] != null &&
              personData['biography'].toString().trim().isNotEmpty)
          ? personData['biography']
          : 'No hay biografía disponible en español para este artista.',
      profilePath: profilePath.isNotEmpty
          ? 'https://image.tmdb.org/t/p/w500$profilePath'
          : 'https://st3.depositphotos.com/4111759/13425/v/600/depositphotos_134255710-stock-illustration-avatar-vector-male-profile-gray.jpg',
      birthday: personData['birthday'],
      placeOfBirth: personData['place_of_birth'],
      knownForDepartment: personData['known_for_department'] ?? 'Actuación',
      credits: credits,
    );
  }
}