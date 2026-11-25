import 'package:cinemix/domain/entities/favorite_item.dart';
import 'package:cinemix/infrastructure/datasources/firestore_favorites_datasource_impl.dart';
import 'package:cinemix/presentation/providers/auth/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

typedef FavoritesMap = Map<String, FavoriteItem>;

final firestoreFavoritesDatasourceProvider =
    Provider<FirestoreFavoritesDatasourceImpl>((ref) {
  return FirestoreFavoritesDatasourceImpl();
});

final favoritesProvider =
    StateNotifierProvider<FavoritesNotifier, FavoritesMap>((ref) {
  final datasource = ref.watch(firestoreFavoritesDatasourceProvider);
  final user = ref.watch(authProvider).user;

  return FavoritesNotifier(
    datasource: datasource,
    uid: user?.id,
  );
});

class FavoritesNotifier extends StateNotifier<FavoritesMap> {
  final FirestoreFavoritesDatasourceImpl datasource;
  final String? uid;

  FavoritesNotifier({
    required this.datasource,
    required this.uid,
  }) : super({}) {
    if (uid != null) {
      loadFavorites();
    }
  }

  Future<void> loadFavorites() async {
    if (uid == null) {
      state = {};
      return;
    }

    try {
      final items = await datasource.getFavorites(uid!);
      if (!mounted) return;
      state = {for (final item in items) item.uniqueKey: item};
    } catch (_) {
      // Si ocurre un error de red puntual, conserva el estado actual
    }
  }

  bool isFavorite(String mediaType, int id) {
    return state.containsKey('${mediaType}_$id');
  }

  Future<void> toggleFavorite(FavoriteItem item) async {
    final key = item.uniqueKey;
    final previousState = state;
    final alreadyFavorite = state.containsKey(key);

    // 1. Actualización optimista inmediata en la UI
    if (alreadyFavorite) {
      final copy = {...state};
      copy.remove(key);
      state = copy;
    } else {
      state = {...state, key: item};
    }

    if (uid == null) return;

    // 2. Sincronización con Cloud Firestore
    try {
      if (alreadyFavorite) {
        await datasource.removeFavorite(uid!, key);
      } else {
        await datasource.addFavorite(uid!, item);
      }
    } catch (_) {
      // Si falla Firestore, revertimos el cambio visual
      if (mounted) state = previousState;
    }
  }

  void setFavoritesFromBackend(List<FavoriteItem> items) {
    state = {for (final item in items) item.uniqueKey: item};
  }
}