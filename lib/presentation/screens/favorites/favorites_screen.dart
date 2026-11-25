import 'package:animate_do/animate_do.dart';
import 'package:cinemix/domain/entities/favorite_item.dart';
import 'package:cinemix/presentation/providers/favorites/favorites_provider.dart';
import 'package:cinemix/presentation/widgets/shared/custom_appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  static const name = 'favorites-screen';

  const FavoritesScreen({super.key});

  @override
  FavoritesScreenState createState() => FavoritesScreenState();
}

class FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  String filter = 'all';

  static const Color _navyPrimary = Color(0xFF132247);
  static const Color _borderDark = Color(0xFF0E172A);

  @override
  Widget build(BuildContext context) {
    final favoritesMap = ref.watch(favoritesProvider);
    final allFavorites = favoritesMap.values.toList();
    final textStyles = Theme.of(context).textTheme;

    final filtered = filter == 'all'
        ? allFavorites
        : allFavorites.where((item) => item.mediaType == filter).toList();

    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          floating: true,
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          toolbarHeight: 68,
          title: CustomAppbar(),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mis Favoritos',
                  style: textStyles.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: _borderDark,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    style: ButtonStyle(
                      visualDensity: VisualDensity.compact,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: const WidgetStatePropertyAll(
                        EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      ),
                      backgroundColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return _navyPrimary;
                        }
                        return Colors.white;
                      }),
                      foregroundColor: WidgetStateProperty.resolveWith((states) {
                        if (states.contains(WidgetState.selected)) {
                          return Colors.white;
                        }
                        return _borderDark;
                      }),
                      side: const WidgetStatePropertyAll(
                        BorderSide(color: _borderDark, width: 2.0),
                      ),
                      textStyle: const WidgetStatePropertyAll(
                        TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                      ),
                    ),
                    segments: const [
                      ButtonSegment(value: 'all', label: Text('Todos')),
                      ButtonSegment(
                        value: 'movie',
                        label: Text('Películas'),
                        icon: Icon(Icons.movie_outlined, size: 17),
                      ),
                      ButtonSegment(
                        value: 'tv',
                        label: Text('TV Shows'),
                        icon: Icon(Icons.live_tv_outlined, size: 17),
                      ),
                    ],
                    selected: {filter},
                    onSelectionChanged: (s) => setState(() => filter = s.first),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (filtered.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.favorite_border_rounded,
                    size: 64,
                    color: Color(0xFF94A3B8),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Aún no tienes favoritos guardados',
                    style: textStyles.titleMedium?.copyWith(
                      color: _borderDark,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Toca el corazón en cualquier película o serie',
                    style: textStyles.bodySmall?.copyWith(
                      color: const Color(0xFF334155),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.56,
                crossAxisSpacing: 10,
                mainAxisSpacing: 12,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final FavoriteItem item = filtered[index];
                  return FadeInUp(
                    child: GestureDetector(
                      onTap: () {
                        if (item.mediaType == 'tv') {
                          context.push('/tv/${item.id}');
                        } else {
                          context.push('/movie/${item.id}');
                        }
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(14),
                                  child: Image.network(
                                    item.posterPath,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                    height: double.infinity,
                                  ),
                                ),
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _navyPrimary.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.mediaType == 'tv' ? 'TV' : 'Cine',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _borderDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount: filtered.length,
              ),
            ),
          ),
      ],
    );
  }
}