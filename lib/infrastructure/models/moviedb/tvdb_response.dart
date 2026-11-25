class TvDbResponse {
  final int page;
  final List<TvShowMovieDB> results;
  final int totalPages;
  final int totalResults;

  TvDbResponse({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory TvDbResponse.fromJson(Map<String, dynamic> json) => TvDbResponse(
        page: json["page"] ?? 1,
        results: json["results"] != null
            ? List<TvShowMovieDB>.from(
                json["results"].map((x) => TvShowMovieDB.fromJson(x)))
            : [],
        totalPages: json["total_pages"] ?? 1,
        totalResults: json["total_results"] ?? 0,
      );
}

class TvShowMovieDB {
  final bool adult;
  final String backdropPath;
  final List<int> genreIds;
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

  TvShowMovieDB({
    required this.adult,
    required this.backdropPath,
    required this.genreIds,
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
  });

  factory TvShowMovieDB.fromJson(Map<String, dynamic> json) => TvShowMovieDB(
        adult: json["adult"] ?? false,
        backdropPath: json["backdrop_path"] ?? '',
        genreIds: json["genre_ids"] != null
            ? List<int>.from(json["genre_ids"].map((x) => x))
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
      );
}