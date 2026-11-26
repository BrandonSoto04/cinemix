import 'package:cinemix/domain/entities/genre_entity.dart';
import 'package:cinemix/domain/entities/movie.dart';
import 'package:cinemix/domain/entities/tv_show.dart';
import 'package:cinemix/presentation/providers/categories/categories_provider.dart';
import 'package:cinemix/presentation/widgets/shared/custom_appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  static const name = 'categories-screen';
  final String? initialGenreName;
  final bool? initialIsMovies;

  const CategoriesScreen({
    super.key,
    this.initialGenreName,
    this.initialIsMovies,
  });

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  final ScrollController _scrollController = ScrollController();
  final ScrollController _genreChipsController = ScrollController();
  late bool _isMovies;
  int? _selectedGenreId;
  bool _appliedInitialGenre = false;

  static const Color _navyPrimary = Color(0xFF132247);
  static const Color _borderDark = Color(0xFF0E172A);

  @override
  void initState() {
    super.initState();
    _isMovies = widget.initialIsMovies ?? true;

    _scrollController.addListener(() {
      if (_scrollController.position.pixels + 300 >=
          _scrollController.position.maxScrollExtent) {
        if (_selectedGenreId == null) return;
        if (_isMovies) {
          ref
              .read(moviesByGenreProvider.notifier)
              .loadNextPage(_selectedGenreId!);
        } else {
          ref
              .read(tvShowsByGenreProvider.notifier)
              .loadNextPage(_selectedGenreId!);
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _genreChipsController.dispose();
    super.dispose();
  }

  void _selectGenre(int genreId) {
    if (!mounted) return;
    setState(() {
      _selectedGenreId = genreId;
    });

    if (_isMovies) {
      final currentMovies = ref.read(moviesByGenreProvider)[genreId] ?? [];
      if (currentMovies.isEmpty) {
        ref.read(moviesByGenreProvider.notifier).loadNextPage(genreId);
      }
    } else {
      final currentTvShows = ref.read(tvShowsByGenreProvider)[genreId] ?? [];
      if (currentTvShows.isEmpty) {
        ref.read(tvShowsByGenreProvider.notifier).loadNextPage(genreId);
      }
    }
  }

  void _scrollToGenreIndex(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_genreChipsController.hasClients) return;
      final offset = (index * 115.0).clamp(
        0.0,
        _genreChipsController.position.maxScrollExtent,
      );
      _genreChipsController.animateTo(
        offset,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _toggleMediaType(bool isMovies) {
    if (_isMovies == isMovies) return;
    setState(() {
      _isMovies = isMovies;
      _selectedGenreId = null;
      _appliedInitialGenre = true;
    });
  }

  String _normalizeText(String input) {
    return input
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n');
  }

  List<GenreEntity> _sortedGenres(List<GenreEntity> genres) {
    final copy = List<GenreEntity>.from(genres);
    copy.sort(
      (a, b) => _normalizeText(a.name).compareTo(_normalizeText(b.name)),
    );
    return copy;
  }

  int _matchGenreIndex(List<GenreEntity> genres, String? targetName) {
    if (targetName == null || targetName.trim().isEmpty) return 0;
    final normalizedTarget = _normalizeText(targetName);

    for (int i = 0; i < genres.length; i++) {
      if (_normalizeText(genres[i].name) == normalizedTarget) {
        return i;
      }
    }
    for (int i = 0; i < genres.length; i++) {
      final gName = _normalizeText(genres[i].name);
      if (gName.contains(normalizedTarget) ||
          normalizedTarget.contains(gName)) {
        return i;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final textStyles = Theme.of(context).textTheme;

    final genresAsync =
        _isMovies ? ref.watch(movieGenresProvider) : ref.watch(tvGenresProvider);

    final moviesMap = ref.watch(moviesByGenreProvider);
    final tvShowsMap = ref.watch(tvShowsByGenreProvider);

    return CustomScrollView(
      controller: _scrollController,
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Categorías',
                  style: textStyles.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: _borderDark,
                  ),
                ),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                      TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                  ),
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Películas'),
                      icon: Icon(Icons.movie_outlined, size: 17),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('TV Shows'),
                      icon: Icon(Icons.live_tv_outlined, size: 17),
                    ),
                  ],
                  selected: {_isMovies},
                  onSelectionChanged: (selection) {
                    _toggleMediaType(selection.first);
                  },
                ),
              ],
            ),
          ),
        ),
        genresAsync.when(
          loading: () => const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (_, __) => const SliverFillRemaining(
            child: Center(child: Text('Error al cargar categorías')),
          ),
          data: (List<GenreEntity> rawGenres) {
            if (rawGenres.isEmpty) {
              return const SliverFillRemaining(
                child: Center(child: Text('No hay categorías disponibles')),
              );
            }

            final genres = _sortedGenres(rawGenres);

            int targetId;
            int targetIndex = 0;
            if (_selectedGenreId != null) {
              targetId = _selectedGenreId!;
              final idx = genres.indexWhere((g) => g.id == targetId);
              if (idx != -1) targetIndex = idx;
            } else if (!_appliedInitialGenre && widget.initialGenreName != null) {
              targetIndex = _matchGenreIndex(
                genres,
                widget.initialGenreName,
              );
              targetId = genres[targetIndex].id;
              _appliedInitialGenre = true;
              _selectedGenreId = targetId;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _selectGenre(targetId);
                _scrollToGenreIndex(targetIndex);
              });
            } else {
              targetId = genres.first.id;
              _selectedGenreId = targetId;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _selectGenre(targetId);
              });
            }

            final List<dynamic> items = _isMovies
                ? (moviesMap[targetId] ?? [])
                : (tvShowsMap[targetId] ?? []);

            return SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 54,
                    child: ListView.separated(
                      controller: _genreChipsController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      scrollDirection: Axis.horizontal,
                      itemCount: genres.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final genre = genres[index];
                        final isSelected = genre.id == targetId;

                        return FilterChip(
                          label: Text(genre.name),
                          selected: isSelected,
                          backgroundColor: Colors.white,
                          selectedColor: _navyPrimary,
                          checkmarkColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          shape: const StadiumBorder(),
                          side: const BorderSide(
                            color: _borderDark,
                            width: 2.0,
                          ),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : _borderDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                          onSelected: (_) => _selectGenre(genre.id),
                        );
                      },
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                if (items.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 10,
                        childAspectRatio: 0.56,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final item = items[index];
                          if (item is Movie) {
                            return _MediaGridCard(
                              title: item.title,
                              posterPath: item.posterPath,
                              onTap: () => context.push('/movie/${item.id}'),
                            );
                          } else if (item is TvShow) {
                            return _MediaGridCard(
                              title: item.name,
                              posterPath: item.posterPath,
                              onTap: () => context.push('/tv/${item.id}'),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                        childCount: items.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MediaGridCard extends StatelessWidget {
  final String title;
  final String posterPath;
  final VoidCallback onTap;

  const _MediaGridCard({
    required this.title,
    required this.posterPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                posterPath,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: Colors.grey.shade300,
                  child: const Center(
                    child:
                        Icon(Icons.movie_filter_outlined, color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0E172A),
            ),
          ),
        ],
      ),
    );
  }
}