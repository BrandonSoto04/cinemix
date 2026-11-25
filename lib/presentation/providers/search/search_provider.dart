import 'package:cinemix/domain/entities/search_result.dart';
import 'package:cinemix/infrastructure/datasources/search_moviedb_datasource.dart';
import 'package:cinemix/infrastructure/repositories/search_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

typedef SearchResultList = List<SearchResult>;
typedef SearchCallback = Future<SearchResultList> Function(String query);

final searchRepositoryProvider = Provider((ref) {
  return SearchRepositoryImpl(SearchMoviedbDatasource());
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchedResultsProvider =
    StateNotifierProvider<SearchedResultsNotifier, SearchResultList>((ref) {
  final searchRepository = ref.read(searchRepositoryProvider);
  return SearchedResultsNotifier(
    searchMulti: searchRepository.searchMulti,
    ref: ref,
  );
});

class SearchedResultsNotifier extends StateNotifier<SearchResultList> {
  final SearchCallback searchMulti;
  final Ref ref;

  SearchedResultsNotifier({
    required this.searchMulti,
    required this.ref,
  }) : super([]);

  Future<SearchResultList> searchByQuery(String query) async {
    final results = await searchMulti(query);
    ref.read(searchQueryProvider.notifier).update((state) => query);
    state = results;
    return results;
  }
}