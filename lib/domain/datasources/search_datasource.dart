import 'package:cinemix/domain/entities/search_result.dart';

abstract class SearchDatasource {
  Future<List<SearchResult>> searchMulti(String query);
}