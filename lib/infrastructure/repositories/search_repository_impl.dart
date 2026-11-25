import 'package:cinemix/domain/datasources/search_datasource.dart';
import 'package:cinemix/domain/entities/search_result.dart';
import 'package:cinemix/domain/repositories/search_repository.dart';

class SearchRepositoryImpl extends SearchRepository {
  final SearchDatasource datasource;

  SearchRepositoryImpl(this.datasource);

  @override
  Future<List<SearchResult>> searchMulti(String query) {
    return datasource.searchMulti(query);
  }
}