class ReviewItem {
  final String id;
  final String mediaKey;
  final String userId;
  final String userName;
  final double rating;
  final String comment;
  final DateTime createdAt;

  ReviewItem({
    required this.id,
    required this.mediaKey,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });
}