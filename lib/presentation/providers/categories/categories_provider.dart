import 'package:cinemix/domain/entities/genre_entity.dart';
import 'package:cinemix/domain/entities/movie.dart';
import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:cinemix/presentation/providers/movies/movies_repository_provider.dart';
import 'package:cinemix/presentation/providers/tv_shows/tv_shows_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

typedef GenreList = List<GenreEntity>;
typedef MovieGenreMap = Map<int, List<Movie>>;
typedef TvGenreMap = Map<int, List<TvShow>>;

final List<GenreEntity> _fallbackMovieGenres = [
  GenreEntity(id: 28, name: 'Acción'),
  GenreEntity(id: 12, name: 'Aventura'),
  GenreEntity(id: 16, name: 'Animación'),
  GenreEntity(id: 35, name: 'Comedia'),
  GenreEntity(id: 80, name: 'Crimen'),
  GenreEntity(id: 99, name: 'Documental'),
  GenreEntity(id: 18, name: 'Drama'),
  GenreEntity(id: 10751, name: 'Familia'),
  GenreEntity(id: 14, name: 'Fantasía'),
  GenreEntity(id: 36, name: 'Historia'),
  GenreEntity(id: 27, name: 'Terror'),
  GenreEntity(id: 10402, name: 'Música'),
  GenreEntity(id: 9648, name: 'Misterio'),
  GenreEntity(id: 10749, name: 'Romance'),
  GenreEntity(id: 878, name: 'Ciencia ficción'),
  GenreEntity(id: 10770, name: 'Película de TV'),
  GenreEntity(id: 53, name: 'Suspense'),
  GenreEntity(id: 10752, name: 'Bélica'),
  GenreEntity(id: 37, name: 'Western'),
];

final List<GenreEntity> _fallbackTvGenres = [
  GenreEntity(id: 10759, name: 'Acción y Aventura'),
  GenreEntity(id: 16, name: 'Animación'),
  GenreEntity(id: 35, name: 'Comedia'),
  GenreEntity(id: 80, name: 'Crimen'),
  GenreEntity(id: 99, name: 'Documental'),
  GenreEntity(id: 18, name: 'Drama'),
  GenreEntity(id: 10751, name: 'Familia'),
  GenreEntity(id: 10762, name: 'Kids'),
  GenreEntity(id: 9648, name: 'Misterio'),
  GenreEntity(id: 10763, name: 'Noticias'),
  GenreEntity(id: 10764, name: 'Reality'),
  GenreEntity(id: 10765, name: 'Ciencia ficción y Fantasía'),
  GenreEntity(id: 10766, name: 'Soap'),
  GenreEntity(id: 10767, name: 'Talk'),
  GenreEntity(id: 10768, name: 'Guerra y Política'),
  GenreEntity(id: 37, name: 'Western'),
];

String _normalizeGenreKey(String input) {
  return input
      .trim()
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u')
      .replaceAll('ñ', 'n');
}

List<GenreEntity> _mergeGenresWithFallback(
  List<GenreEntity> remoteGenres,
  List<GenreEntity> fallbackGenres,
) {
  final byId = <int, GenreEntity>{};
  final seenNormalizedNames = <String>{};

  for (final genre in remoteGenres) {
    if (genre.name.trim().isEmpty) continue;
    byId[genre.id] = genre;
    seenNormalizedNames.add(_normalizeGenreKey(genre.name));
  }

  for (final fallback in fallbackGenres) {
    final normName = _normalizeGenreKey(fallback.name);
    if (!byId.containsKey(fallback.id) &&
        !seenNormalizedNames.contains(normName)) {
      byId[fallback.id] = fallback;
      seenNormalizedNames.add(normName);
    }
  }

  return byId.values.toList();
}

final movieGenresProvider = FutureProvider<GenreList>((ref) async {
  try {
    final remote = await ref.watch(movieRepositoryProvider).getMovieGenres();
    return _mergeGenresWithFallback(remote, _fallbackMovieGenres);
  } catch (_) {
    return List<GenreEntity>.from(_fallbackMovieGenres);
  }
});

final tvGenresProvider = FutureProvider<GenreList>((ref) async {
  try {
    final remote = await ref.watch(tvShowsRepositoryProvider).getTvGenres();
    return _mergeGenresWithFallback(remote, _fallbackTvGenres);
  } catch (_) {
    return List<GenreEntity>.from(_fallbackTvGenres);
  }
});

final moviesByGenreProvider =
    StateNotifierProvider<MoviesByGenreNotifier, MovieGenreMap>((ref) {
  final repo = ref.watch(movieRepositoryProvider);
  return MoviesByGenreNotifier(fetchByGenre: repo.getMoviesByGenre);
});

typedef FetchMoviesByGenre = Future<List<Movie>> Function(int genreId,
    {int page});

class MoviesByGenreNotifier extends StateNotifier<MovieGenreMap> {
  final FetchMoviesByGenre fetchByGenre;
  final Map<int, int> _pages = {};
  bool _isLoading = false;

  MoviesByGenreNotifier({required this.fetchByGenre}) : super({});

  Future<void> loadNextPage(int genreId) async {
    if (_isLoading) return;
    _isLoading = true;

    final nextPage = (_pages[genreId] ?? 0) + 1;
    _pages[genreId] = nextPage;

    final newMovies = await fetchByGenre(genreId, page: nextPage);
    final currentList = state[genreId] ?? [];
    state = {...state, genreId: [...currentList, ...newMovies]};

    _isLoading = false;
  }
}

final tvShowsByGenreProvider =
    StateNotifierProvider<TvShowsByGenreNotifier, TvGenreMap>((ref) {
  final repo = ref.watch(tvShowsRepositoryProvider);
  return TvShowsByGenreNotifier(fetchByGenre: repo.getTvShowsByGenre);
});

typedef FetchTvByGenre = Future<List<TvShow>> Function(int genreId,
    {int page});

class TvShowsByGenreNotifier extends StateNotifier<TvGenreMap> {
  final FetchTvByGenre fetchByGenre;
  final Map<int, int> _pages = {};
  bool _isLoading = false;

  TvShowsByGenreNotifier({required this.fetchByGenre}) : super({});

  Future<void> loadNextPage(int genreId) async {
    if (_isLoading) return;
    _isLoading = true;

    final nextPage = (_pages[genreId] ?? 0) + 1;
    _pages[genreId] = nextPage;

    final newTvShows = await fetchByGenre(genreId, page: nextPage);
    final currentList = state[genreId] ?? [];
    state = {...state, genreId: [...currentList, ...newTvShows]};

    _isLoading = false;
  }
}