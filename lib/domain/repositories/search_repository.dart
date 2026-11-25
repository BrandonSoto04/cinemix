import 'package:cinemix/domain/entities/search_result.dart';

abstract class SearchRepository {
  Future<List<SearchResult>> searchMulti(String query);
}