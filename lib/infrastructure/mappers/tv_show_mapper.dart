import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:cinemix/infrastructure/models/moviedb/tv_show_details.dart';
import 'package:cinemix/infrastructure/models/moviedb/tvdb_response.dart';

class TvShowMapper {
  static TvShow tvDbToEntity(TvShowMovieDB tvdb) => TvShow(
        adult: tvdb.adult,
        backdropPath: (tvdb.backdropPath != '')
            ? 'https://image.tmdb.org/t/p/w500${tvdb.backdropPath}'
            : 'https://st4.depositphotos.com/14953852/22772/v/450/depositphotos_227724992-stock-illustration-image-available-icon-flat-vector.jpg',
        genreIds: tvdb.genreIds.map((e) => e.toString()).toList(),
        id: tvdb.id,
        originalLanguage: tvdb.originalLanguage,
        originalName: tvdb.originalName,
        overview: tvdb.overview,
        popularity: tvdb.popularity,
        posterPath: (tvdb.posterPath != '')
            ? 'https://image.tmdb.org/t/p/w500${tvdb.posterPath}'
            : 'https://st4.depositphotos.com/14953852/22772/v/450/depositphotos_227724992-stock-illustration-image-available-icon-flat-vector.jpg',
        firstAirDate: tvdb.firstAirDate,
        name: tvdb.name,
        voteAverage: tvdb.voteAverage,
        voteCount: tvdb.voteCount,
      );

  static TvShow tvDetailsToEntity(TvShowDetails tvdb) => TvShow(
        adult: tvdb.adult,
        backdropPath: (tvdb.backdropPath != '')
            ? 'https://image.tmdb.org/t/p/w500${tvdb.backdropPath}'
            : 'https://st4.depositphotos.com/14953852/22772/v/450/depositphotos_227724992-stock-illustration-image-available-icon-flat-vector.jpg',
        genreIds: tvdb.genres.map((e) => e.name).toList(),
        id: tvdb.id,
        originalLanguage: tvdb.originalLanguage,
        originalName: tvdb.originalName,
        overview: tvdb.overview,
        popularity: tvdb.popularity,
        posterPath: (tvdb.posterPath != '')
            ? 'https://image.tmdb.org/t/p/w500${tvdb.posterPath}'
            : 'https://st4.depositphotos.com/14953852/22772/v/450/depositphotos_227724992-stock-illustration-image-available-icon-flat-vector.jpg',
        firstAirDate: tvdb.firstAirDate,
        name: tvdb.name,
        voteAverage: tvdb.voteAverage,
        voteCount: tvdb.voteCount,
        numberOfSeasons: tvdb.numberOfSeasons,
        numberOfEpisodes: tvdb.numberOfEpisodes,
      );
}