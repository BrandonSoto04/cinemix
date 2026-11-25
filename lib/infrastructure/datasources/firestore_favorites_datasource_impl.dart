import 'package:cinemix/domain/entities/favorite_item.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreFavoritesDatasourceImpl {
  final FirebaseFirestore _firestore;

  FirestoreFavoritesDatasourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference _favoritesRef(String uid) {
    return _firestore.collection('users').doc(uid).collection('favorites');
  }

  Future<List<FavoriteItem>> getFavorites(String uid) async {
    final snapshot = await _favoritesRef(uid)
        .orderBy('addedAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => FavoriteItem.fromMap(doc.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> addFavorite(String uid, FavoriteItem item) async {
    await _favoritesRef(uid).doc(item.uniqueKey).set({
      ...item.toMap(),
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFavorite(String uid, String uniqueKey) async {
    await _favoritesRef(uid).doc(uniqueKey).delete();
  }
}