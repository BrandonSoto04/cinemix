import 'package:cinemix/presentation/providers/auth/auth_provider.dart';
import 'package:cinemix/presentation/providers/reviews/reviews_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MediaReviewsSection extends ConsumerStatefulWidget {
  final String mediaKey;

  const MediaReviewsSection({super.key, required this.mediaKey});

  @override
  ConsumerState<MediaReviewsSection> createState() =>
      _MediaReviewsSectionState();
}

class _MediaReviewsSectionState extends ConsumerState<MediaReviewsSection> {
  final _commentController = TextEditingController();
  final _commentFocusNode = FocusNode();
  double _selectedRating = 0.0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final text = _commentController.text.trim();
    if (_isSubmitting) return;

    if (_selectedRating == 0.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona al menos 1 estrella.')),
      );
      return;
    }

    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe un comentario antes de publicar.')),
      );
      return;
    }

    final user = ref.read(authProvider).user;
    if (user == null) return;

    setState(() => _isSubmitting = true);

    try {
      final displayName = user.email.contains('@')
          ? user.email.split('@').first
          : user.email;

      await ref.read(firestoreReviewsDatasourceProvider).addReview(
            mediaKey: widget.mediaKey,
            userId: user.id,
            userName: displayName,
            rating: _selectedRating,
            comment: text,
          );

      _commentController.clear();
      if (mounted) {
        setState(() => _selectedRating = 0.0);
        _commentFocusNode.unfocus();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al publicar reseña: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(mediaReviewsStreamProvider(widget.mediaKey));
    final currentUser = ref.watch(authProvider).user;
    final colors = Theme.of(context).colorScheme;
    final textStyle = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.rate_review_rounded, color: colors.primary, size: 22),
              const SizedBox(width: 8),
              Text('Comentarios y Reseñas', style: textStyle.titleLarge),
            ],
          ),
          const SizedBox(height: 12),
          if (currentUser != null)
            Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Tu calificación: ',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        ...List.generate(5, (index) {
                          final starValue = index + 1.0;
                          final isSelected = starValue <= _selectedRating;
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedRating = starValue),
                            child: Icon(
                              isSelected
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              color: isSelected ? Colors.amber : Colors.grey,
                              size: 28,
                            ),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _commentController,
                      focusNode: _commentFocusNode,
                      maxLines: 3,
                      minLines: 1,
                      decoration: InputDecoration(
                        hintText: 'Escribe tu opinión sobre este título...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton.icon(
                        onPressed: _isSubmitting ? null : _submitReview,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded, size: 18),
                        label: const Text('Publicar'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            const Text('Inicia sesión para dejar tu comentario.'),
          const SizedBox(height: 14),
          reviewsAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (err, _) => Text('No se pudieron cargar las reseñas: $err'),
            data: (reviews) {
              if (reviews.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Text(
                      'Aún no hay reseñas. ¡Sé el primero en opinar!',
                      style: textStyle.bodyMedium?.copyWith(color: Colors.grey),
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviews.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final review = reviews[index];
                  final isOwner = currentUser?.id == review.userId;

                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: colors.primary,
                              child: Text(
                                review.userName.isNotEmpty
                                    ? review.userName[0].toUpperCase()
                                    : 'U',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                review.userName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Row(
                              children: List.generate(
                                5,
                                (i) => Icon(
                                  i < review.rating
                                      ? Icons.star_rounded
                                      : Icons.star_border_rounded,
                                  color: i < review.rating
                                      ? Colors.amber
                                      : Colors.grey,
                                  size: 16,
                                ),
                              ),
                            ),
                            if (isOwner)
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  size: 20,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () => ref
                                    .read(firestoreReviewsDatasourceProvider)
                                    .deleteReview(review.id),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(review.comment),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}