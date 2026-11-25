import 'package:animate_do/animate_do.dart';
import 'package:cinemix/domain/entities/actor_details.dart';
import 'package:cinemix/presentation/providers/actors/actor_details_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ActorScreen extends ConsumerStatefulWidget {
  static const name = 'actor-screen';
  final String actorId;

  const ActorScreen({super.key, required this.actorId});

  @override
  ActorScreenState createState() => ActorScreenState();
}

class ActorScreenState extends ConsumerState<ActorScreen> {
  @override
  void initState() {
    super.initState();
    ref.read(actorDetailsProvider.notifier).loadActor(widget.actorId);
  }

  @override
  Widget build(BuildContext context) {
    final ActorDetails? actor = ref.watch(actorDetailsProvider)[widget.actorId];

    if (actor == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }

    final textStyle = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(actor.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInLeft(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.network(
                      actor.profilePath,
                      width: 130,
                      height: 185,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        actor.name,
                        style: textStyle.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Chip(
                        label: Text(actor.knownForDepartment),
                        visualDensity: VisualDensity.compact,
                      ),
                      if (actor.birthday != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Nacimiento: ${actor.birthday}',
                          style: textStyle.bodySmall,
                        ),
                      ],
                      if (actor.placeOfBirth != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          actor.placeOfBirth!,
                          style: textStyle.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Biografía',
              style: textStyle.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              actor.biography,
              style: textStyle.bodyMedium?.copyWith(height: 1.4),
            ),
            if (actor.credits.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Conocido por (${actor.credits.length})',
                style:
                    textStyle.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 250,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: actor.credits.length,
                  itemBuilder: (context, index) {
                    final credit = actor.credits[index];
                    return GestureDetector(
                      onTap: () {
                        if (credit.mediaType == 'tv') {
                          context.push('/tv/${credit.id}');
                        } else {
                          context.push('/movie/${credit.id}');
                        }
                      },
                      child: Container(
                        width: 130,
                        margin: const EdgeInsets.only(right: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                credit.posterPath,
                                width: 130,
                                height: 185,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              credit.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            if (credit.character.isNotEmpty)
                              Text(
                                credit.character,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textStyle.bodySmall,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}