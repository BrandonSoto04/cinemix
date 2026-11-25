import 'package:cinemix/infrastructure/datasources/tv_show_moviedb_datasource.dart';
import 'package:cinemix/infrastructure/repositories/tv_show_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final tvShowsRepositoryProvider = Provider((ref) {
  return TvShowRepositoryImpl(TvShowMoviedbDatasource());
});