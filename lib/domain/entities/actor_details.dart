class ActorCredit {
  final int id;
  final String mediaType;
  final String title;
  final String character;
  final String posterPath;
  final double voteAverage;

  ActorCredit({
    required this.id,
    required this.mediaType,
    required this.title,
    required this.character,
    required this.posterPath,
    required this.voteAverage,
  });
}

class ActorDetails {
  final int id;
  final String name;
  final String biography;
  final String profilePath;
  final String? birthday;
  final String? deathday;
  final String? placeOfBirth;
  final String knownForDepartment;
  final List<ActorCredit> credits;

  ActorDetails({
    required this.id,
    required this.name,
    required this.biography,
    required this.profilePath,
    this.birthday,
    this.deathday,
    this.placeOfBirth,
    required this.knownForDepartment,
    required this.credits,
  });
}