class FavoriteItem {
  final int id;
  final String mediaType; // 'movie' o 'tv'
  final String title;
  final String posterPath;
  final double voteAverage;

  FavoriteItem({
    required this.id,
    required this.mediaType,
    required this.title,
    required this.posterPath,
    required this.voteAverage,
  });

  String get uniqueKey => '${mediaType}_$id';

  Map<String, dynamic> toMap() => {
        'id': id,
        'mediaType': mediaType,
        'title': title,
        'posterPath': posterPath,
        'voteAverage': voteAverage,
      };

  factory FavoriteItem.fromMap(Map<String, dynamic> map) => FavoriteItem(
        id: map['id'] ?? 0,
        mediaType: map['mediaType'] ?? 'movie',
        title: map['title'] ?? '',
        posterPath: map['posterPath'] ?? '',
        voteAverage: (map['voteAverage'] ?? 0).toDouble(),
      );
}