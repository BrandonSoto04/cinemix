import 'package:cinemix/infrastructure/datasources/moviedb_datasource.dart';
import 'package:cinemix/infrastructure/repositories/movie_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final movieRepositoryProvider = Provider((ref) {
  return MovieRepositoryImpl(MoviedbDatasource());
});