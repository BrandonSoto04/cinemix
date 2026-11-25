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

final movieGenresProvider = FutureProvider<GenreList>((ref) async {
  return ref.watch(movieRepositoryProvider).getMovieGenres();
});

final tvGenresProvider = FutureProvider<GenreList>((ref) async {
  return ref.watch(tvShowsRepositoryProvider).getTvGenres();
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