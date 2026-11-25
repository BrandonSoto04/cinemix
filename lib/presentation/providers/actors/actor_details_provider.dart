import 'package:cinemix/domain/entities/actor_details.dart';
import 'package:cinemix/presentation/providers/actors/actors_repository_provider.dart';
import 'package:flutter_riverpod/legacy.dart';

typedef ActorDetailsMap = Map<String, ActorDetails>;
typedef GetActorDetailsCallback = Future<ActorDetails> Function(String personId);

final actorDetailsProvider =
    StateNotifierProvider<ActorDetailsNotifier, ActorDetailsMap>((ref) {
  final repository = ref.watch(actorsRepositoryProvider);
  return ActorDetailsNotifier(getActorDetails: repository.getActorDetails);
});

class ActorDetailsNotifier extends StateNotifier<ActorDetailsMap> {
  final GetActorDetailsCallback getActorDetails;

  ActorDetailsNotifier({required this.getActorDetails}) : super({});

  Future<void> loadActor(String personId) async {
    if (state[personId] != null) return;

    final actor = await getActorDetails(personId);
    state = {...state, personId: actor};
  }
}