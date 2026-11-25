import 'package:cinemix/domain/datasources/actors_datasource.dart';
import 'package:cinemix/domain/entities/actor.dart';
import 'package:cinemix/domain/entities/actor_details.dart';
import 'package:cinemix/domain/repositories/actors_repository.dart';

class ActorRepositoryImpl extends ActorsRepository {
  final ActorsDatasource datasource;

  ActorRepositoryImpl(this.datasource);

  @override
  Future<List<Actor>> getActorsByMovie(String movieId) {
    return datasource.getActorsByMovie(movieId);
  }

  @override
  Future<List<Actor>> getActorsByTvShow(String tvId) {
    return datasource.getActorsByTvShow(tvId);
  }

  @override
  Future<ActorDetails> getActorDetails(String personId) {
    return datasource.getActorDetails(personId);
  }
}