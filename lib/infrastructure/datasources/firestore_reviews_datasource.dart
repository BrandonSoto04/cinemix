import 'package:cinemix/domain/entities/review_item.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreReviewsDatasource {
  final FirebaseFirestore _firestore;

  FirestoreReviewsDatasource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _reviewsRef => _firestore.collection('reviews');

  Stream<List<ReviewItem>> watchReviewsByMedia(String mediaKey) {
    return _reviewsRef
        .where('mediaKey', isEqualTo: mediaKey)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final timestamp = data['createdAt'] as Timestamp?;
        return ReviewItem(
          id: doc.id,
          mediaKey: data['mediaKey'] ?? '',
          userId: data['userId'] ?? '',
          userName: data['userName'] ?? 'Usuario CineMix',
          rating: (data['rating'] as num?)?.toDouble() ?? 5.0,
          comment: data['comment'] ?? '',
          createdAt: timestamp?.toDate() ?? DateTime.now(),
        );
      }).toList();

      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Future<void> addReview({
    required String mediaKey,
    required String userId,
    required String userName,
    required double rating,
    required String comment,
  }) async {
    await _reviewsRef.add({
      'mediaKey': mediaKey,
      'userId': userId,
      'userName': userName,
      'rating': rating,
      'comment': comment.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteReview(String reviewId) async {
    await _reviewsRef.doc(reviewId).delete();
  }
}