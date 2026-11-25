class SearchResult {
  final int id;
  final String mediaType;
  final String title;
  final String subtitle;
  final String imagePath;
  final double voteAverage;

  SearchResult({
    required this.id,
    required this.mediaType,
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.voteAverage,
  });
}