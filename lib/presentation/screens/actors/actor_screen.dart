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

  void _openPhotoViewer(BuildContext context, ActorDetails actor) {
    if (actor.profilePath.trim().isEmpty) return;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.94),
      builder: (_) => _ActorPhotoZoomDialog(
        imageUrl: actor.profilePath,
        title: actor.name,
      ),
    );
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
    final birth = actor.birthday?.trim() ?? '';
    final death = actor.deathday?.trim() ?? '';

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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _openPhotoViewer(context, actor),
                  child: FadeInLeft(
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
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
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
                      if (birth.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Nacimiento: $birth',
                          style: textStyle.bodySmall,
                        ),
                      ],
                      if (death.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Fallecimiento: $death',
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
                height: 268,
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
                            if (credit.voteAverage > 0) ...[
                              const SizedBox(height: 2),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: Color(0xFFD97706),
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    credit.voteAverage.toStringAsFixed(1),
                                    style: textStyle.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ],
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

class _ActorPhotoZoomDialog extends StatefulWidget {
  final String imageUrl;
  final String title;

  const _ActorPhotoZoomDialog({
    required this.imageUrl,
    required this.title,
  });

  @override
  State<_ActorPhotoZoomDialog> createState() => _ActorPhotoZoomDialogState();
}

class _ActorPhotoZoomDialogState extends State<_ActorPhotoZoomDialog> {
  final TransformationController _transformationController =
      TransformationController();

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    final currentScale = _transformationController.value.getMaxScaleOnAxis();
    if (currentScale > 1.05) {
      _transformationController.value = Matrix4.identity();
    } else {
      _transformationController.value = Matrix4.identity()..scale(2.2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: GestureDetector(
                onDoubleTap: _toggleZoom,
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Image.network(
                    widget.imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No se pudo cargar la foto',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Positioned(
              bottom: 18,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Pellizca o toca dos veces para hacer zoom',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}