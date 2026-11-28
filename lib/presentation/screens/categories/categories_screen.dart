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
  final int? initialRequestId;
  final bool showBackButton;

  const CategoriesScreen({
    super.key,
    this.initialGenreName,
    this.initialIsMovies,
    this.initialRequestId,
    this.showBackButton = false,
  });

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  final ScrollController _scrollController = ScrollController();
  final ScrollController _genreChipsController = ScrollController();
  final List<GlobalKey> _chipKeys = [];

  late bool _isMovies;
  int? _selectedGenreId;
  bool _appliedInitialGenre = false;
  String? _lastCenteredSignature;
  final Set<int> _requestedGenres = {};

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
  void didUpdateWidget(covariant CategoriesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    final genreChanged = widget.initialGenreName != oldWidget.initialGenreName;
    final mediaChanged = widget.initialIsMovies != oldWidget.initialIsMovies;
    final requestChanged =
        widget.initialRequestId != oldWidget.initialRequestId;

    if (genreChanged || mediaChanged || requestChanged) {
      setState(() {
        if (widget.initialIsMovies != null) {
          _isMovies = widget.initialIsMovies!;
        }
        _appliedInitialGenre = false;
        _selectedGenreId = null;
        _lastCenteredSignature = null;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _genreChipsController.dispose();
    super.dispose();
  }

  void _ensureChipKeys(int count) {
    while (_chipKeys.length < count) {
      _chipKeys.add(GlobalKey());
    }
    if (_chipKeys.length > count) {
      _chipKeys.removeRange(count, _chipKeys.length);
    }
  }

  void _ensureGenreLoaded(int genreId) {
    final requestKey = _isMovies ? genreId : -genreId;
    if (_requestedGenres.contains(requestKey)) return;
    _requestedGenres.add(requestKey);

    Future.microtask(() {
      if (!mounted) return;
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
    });
  }

  void _selectGenre(int genreId) {
    if (!mounted) return;
    setState(() {
      _selectedGenreId = genreId;
    });
    _ensureGenreLoaded(genreId);
  }

  void _centerChipAtIndex(int index, {int attempt = 0}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (index < 0 || index >= _chipKeys.length) return;

      if (!_genreChipsController.hasClients) {
        if (attempt < 10) {
          _centerChipAtIndex(index, attempt: attempt + 1);
        }
        return;
      }

      final chipContext = _chipKeys[index].currentContext;
      if (chipContext != null && chipContext.mounted) {
        Scrollable.ensureVisible(
          chipContext,
          alignment: 0.5,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
        return;
      }

      final estimatedOffset = (index * 110.0).clamp(
        0.0,
        _genreChipsController.position.maxScrollExtent,
      );
      _genreChipsController.jumpTo(estimatedOffset);

      if (attempt < 10) {
        _centerChipAtIndex(index, attempt: attempt + 1);
      }
    });
  }

  void _toggleMediaType(bool isMovies) {
    if (_isMovies == isMovies) return;
    setState(() {
      _isMovies = isMovies;
      _selectedGenreId = null;
      _appliedInitialGenre = true;
      _lastCenteredSignature = null;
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
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.showBackButton) ...[
                        IconButton(
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/');
                            }
                          },
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: _borderDark,
                          ),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          tooltip: 'Regresar',
                        ),
                        const SizedBox(width: 6),
                      ],
                      Flexible(
                        child: Text(
                          'Categorías',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyles.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: _borderDark,
                            fontSize: widget.showBackButton ? 18 : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  style: ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: WidgetStatePropertyAll(
                      EdgeInsets.symmetric(
                        horizontal: widget.showBackButton ? 9 : 14,
                        vertical: 9,
                      ),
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
                    textStyle: WidgetStatePropertyAll(
                      TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: widget.showBackButton ? 12 : 13,
                      ),
                    ),
                  ),
                  segments: [
                    ButtonSegment<bool>(
                      value: true,
                      label: const Text('Películas'),
                      icon: Icon(
                        Icons.movie_outlined,
                        size: widget.showBackButton ? 15 : 17,
                      ),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: const Text('TV Shows'),
                      icon: Icon(
                        Icons.live_tv_outlined,
                        size: widget.showBackButton ? 15 : 17,
                      ),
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
            _ensureChipKeys(genres.length);

            int targetId;
            int targetIndex = 0;

            if (!_appliedInitialGenre && widget.initialGenreName != null) {
              targetIndex = _matchGenreIndex(
                genres,
                widget.initialGenreName,
              );
              targetId = genres[targetIndex].id;
              _appliedInitialGenre = true;
              _selectedGenreId = targetId;
              _ensureGenreLoaded(targetId);

              final signature =
                  '$_isMovies|$targetId|${widget.initialRequestId ?? widget.initialGenreName}';
              if (_lastCenteredSignature != signature) {
                _lastCenteredSignature = signature;
                _centerChipAtIndex(targetIndex);
              }
            } else if (_selectedGenreId != null) {
              targetId = _selectedGenreId!;
              final idx = genres.indexWhere((g) => g.id == targetId);
              if (idx != -1) targetIndex = idx;
              _ensureGenreLoaded(targetId);
            } else {
              targetId = genres.first.id;
              _selectedGenreId = targetId;
              _ensureGenreLoaded(targetId);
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
                          key: _chipKeys[index],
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
                          onSelected: (_) {
                            _lastCenteredSignature = null;
                            _selectGenre(genre.id);
                            _centerChipAtIndex(index);
                          },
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