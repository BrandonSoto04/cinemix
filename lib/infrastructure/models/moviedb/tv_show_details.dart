import 'package:cinemix/infrastructure/models/moviedb/movie_details.dart';

class TvShowDetails {
  final bool adult;
  final String backdropPath;
  final List<Genre> genres;
  final int id;
  final String originalLanguage;
  final String originalName;
  final String overview;
  final double popularity;
  final String posterPath;
  final DateTime firstAirDate;
  final String name;
  final double voteAverage;
  final int voteCount;
  final int numberOfSeasons;
  final int numberOfEpisodes;

  TvShowDetails({
    required this.adult,
    required this.backdropPath,
    required this.genres,
    required this.id,
    required this.originalLanguage,
    required this.originalName,
    required this.overview,
    required this.popularity,
    required this.posterPath,
    required this.firstAirDate,
    required this.name,
    required this.voteAverage,
    required this.voteCount,
    required this.numberOfSeasons,
    required this.numberOfEpisodes,
  });

  factory TvShowDetails.fromJson(Map<String, dynamic> json) => TvShowDetails(
        adult: json["adult"] ?? false,
        backdropPath: json["backdrop_path"] ?? '',
        genres: json["genres"] != null
            ? List<Genre>.from(json["genres"].map((x) => Genre.fromJson(x)))
            : [],
        id: json["id"],
        originalLanguage: json["original_language"] ?? '',
        originalName: json["original_name"] ?? '',
        overview: json["overview"] ?? '',
        popularity: (json["popularity"] ?? 0).toDouble(),
        posterPath: json["poster_path"] ?? '',
        firstAirDate: (json["first_air_date"] != null &&
                json["first_air_date"].toString().isNotEmpty)
            ? DateTime.parse(json["first_air_date"])
            : DateTime.now(),
        name: json["name"] ?? '',
        voteAverage: (json["vote_average"] ?? 0).toDouble(),
        voteCount: json["vote_count"] ?? 0,
        numberOfSeasons: json["number_of_seasons"] ?? 0,
        numberOfEpisodes: json["number_of_episodes"] ?? 0,
      );
}