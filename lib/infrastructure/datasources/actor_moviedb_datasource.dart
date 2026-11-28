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

  static const List<String> _spanishMonths = [
    'enero',
    'febrero',
    'marzo',
    'abril',
    'mayo',
    'junio',
    'julio',
    'agosto',
    'septiembre',
    'octubre',
    'noviembre',
    'diciembre',
  ];

  String _formatSpanishDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '';
    final parsed = DateTime.tryParse(rawDate.trim());
    if (parsed == null) return rawDate.trim();
    final monthName = _spanishMonths[parsed.month - 1];
    return '${parsed.day} de $monthName de ${parsed.year}';
  }

  String _mapDepartmentToSpanish(String? rawDepartment, int? gender) {
    final normalized = (rawDepartment ?? '').trim().toLowerCase();

    if (normalized == 'acting') {
      if (gender == 1) return 'Actriz';
      if (gender == 2) return 'Actor';
      return 'Actuación';
    }

    switch (normalized) {
      case 'directing':
        return 'Dirección';
      case 'writing':
        return 'Guion';
      case 'production':
        return 'Producción';
      case 'editing':
        return 'Edición';
      case 'sound':
        return 'Sonido';
      case 'camera':
        return 'Fotografía';
      case 'art':
        return 'Dirección de arte';
      case 'costume & make-up':
        return 'Vestuario y maquillaje';
      default:
        return (rawDepartment != null && rawDepartment.trim().isNotEmpty)
            ? rawDepartment.trim()
            : 'Actuación';
    }
  }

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
    final gender = personData['gender'] is int
        ? personData['gender'] as int
        : int.tryParse('${personData['gender'] ?? ''}');

    final rawBirthday = personData['birthday']?.toString();
    final rawDeathday = personData['deathday']?.toString();
    final formattedBirthday = _formatSpanishDate(rawBirthday);
    final formattedDeathday = _formatSpanishDate(rawDeathday);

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
      birthday: formattedBirthday.isNotEmpty ? formattedBirthday : null,
      deathday: formattedDeathday.isNotEmpty ? formattedDeathday : null,
      placeOfBirth: personData['place_of_birth'],
      knownForDepartment: _mapDepartmentToSpanish(
        personData['known_for_department']?.toString(),
        gender,
      ),
      credits: credits,
    );
  }
}