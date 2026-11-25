import 'package:cinemix/domain/entities/actor.dart';
import 'package:cinemix/domain/entities/actor_details.dart';

abstract class ActorsDatasource {
  Future<List<Actor>> getActorsByMovie(String movieId);
  Future<List<Actor>> getActorsByTvShow(String tvId);
  Future<ActorDetails> getActorDetails(String personId);
}