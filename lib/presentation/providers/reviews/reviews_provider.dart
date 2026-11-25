import 'package:cinemix/domain/entities/review_item.dart';
import 'package:cinemix/infrastructure/datasources/firestore_reviews_datasource.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firestoreReviewsDatasourceProvider =
    Provider<FirestoreReviewsDatasource>((ref) {
  return FirestoreReviewsDatasource();
});

final mediaReviewsStreamProvider =
    StreamProvider.family<List<ReviewItem>, String>((ref, mediaKey) {
  final datasource = ref.watch(firestoreReviewsDatasourceProvider);
  return datasource.watchReviewsByMedia(mediaKey);
});