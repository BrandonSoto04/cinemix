import 'package:cinemix/domain/entities/actor.dart';
import 'package:cinemix/presentation/providers/actors/actors_repository_provider.dart';
import 'package:flutter_riverpod/legacy.dart';

typedef ActorsMap = Map<String, List<Actor>>;
typedef GetTvActorsCallback = Future<List<Actor>> Function(String tvId);

final actorsByTvShowProvider =
    StateNotifierProvider<ActorsByTvShowNotifier, ActorsMap>((ref) {
  final actorsRepository = ref.watch(actorsRepositoryProvider);
  return ActorsByTvShowNotifier(
    getActors: actorsRepository.getActorsByTvShow,
  );
});

class ActorsByTvShowNotifier extends StateNotifier<ActorsMap> {
  final GetTvActorsCallback getActors;

  ActorsByTvShowNotifier({required this.getActors}) : super({});

  Future<void> loadActors(String tvId) async {
    if (state[tvId] != null) return;

    final List<Actor> actors = await getActors(tvId);
    state = {...state, tvId: actors};
  }
}