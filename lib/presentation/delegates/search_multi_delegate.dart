import 'dart:async';
import 'package:animate_do/animate_do.dart';
import 'package:cinemix/domain/entities/search_result.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

typedef SearchMultiCallback = Future<List<SearchResult>> Function(String query);

class SearchMultiDelegate extends SearchDelegate<SearchResult?> {
  final SearchMultiCallback searchMulti;
  List<SearchResult> initialResults;

  StreamController<List<SearchResult>> debouncedResults =
      StreamController<List<SearchResult>>.broadcast();
  StreamController<bool> isLoadingStream = StreamController<bool>.broadcast();
  Timer? _debounceTimer;
  bool _isClosing = false;
  BuildContext? _activeBodyContext;

  static const Color _bgLightBlue = Color(0xFFEEF3FB);
  static const Color _navyPrimary = Color(0xFF132247);
  static const Color _borderDark = Color(0xFF0E172A);

  SearchMultiDelegate({
    required this.searchMulti,
    required this.initialResults,
  });

  @override
  ThemeData appBarTheme(BuildContext context) {
    final theme = Theme.of(context);
    return theme.copyWith(
      scaffoldBackgroundColor: _bgLightBlue,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: _borderDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: Border(
          bottom: BorderSide(color: _borderDark, width: 2.0),
        ),
        iconTheme: IconThemeData(color: _borderDark, size: 24),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        filled: false,
        hintStyle: TextStyle(
          color: Color(0xFF64748B),
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
      textTheme: theme.textTheme.copyWith(
        titleLarge: const TextStyle(
          color: _borderDark,
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  void _ensureStreamsOpen() {
    if (debouncedResults.isClosed) {
      debouncedResults = StreamController<List<SearchResult>>.broadcast();
    }
    if (isLoadingStream.isClosed) {
      isLoadingStream = StreamController<bool>.broadcast();
    }
  }

  void clearStreams() {
    _debounceTimer?.cancel();
    if (!debouncedResults.isClosed) debouncedResults.close();
    if (!isLoadingStream.isClosed) isLoadingStream.close();
  }

  void _closeSearch(BuildContext context) {
    if (_isClosing) return;
    _isClosing = true;
    FocusManager.instance.primaryFocus?.unfocus();
    clearStreams();
    close(context, null);
  }

  void _onQueryChanged(String query) {
    if (_isClosing) return;
    _ensureStreamsOpen();
    if (!isLoadingStream.isClosed) isLoadingStream.add(true);

    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 450), () async {
      if (_isClosing) return;
      final results = await searchMulti(query);
      if (_isClosing) return;
      initialResults = results;
      _ensureStreamsOpen();
      if (!debouncedResults.isClosed) {
        debouncedResults.add(results);
      }
      if (!isLoadingStream.isClosed) {
        isLoadingStream.add(false);
      }
    });
  }

  Widget _buildResultsAndSuggestions() {
    _ensureStreamsOpen();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final targetContext = WidgetsBinding
                .instance.focusManager.primaryFocus?.context ??
            _activeBodyContext;
        if (targetContext != null && targetContext.mounted) {
          final navigator = Navigator.of(targetContext);
          if (navigator.canPop()) {
            _debounceTimer?.cancel();
            FocusManager.instance.primaryFocus?.unfocus();
            navigator.pop(null);
          }
        }
      },
      child: ColoredBox(
        color: _bgLightBlue,
        child: StreamBuilder<List<SearchResult>>(
          initialData: initialResults,
          stream: debouncedResults.stream,
          builder: (context, snapshot) {
            _activeBodyContext = context;
            final results = snapshot.data ?? [];

            if (results.isEmpty && query.isNotEmpty) {
              return const Center(
                child: Text(
                  'No se encontraron películas, series o actores',
                  style: TextStyle(
                    color: _borderDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: results.length,
              itemBuilder: (context, index) => _SearchItem(
                item: results[index],
                onSelected: (itemContext, selectedItem) {
                  FocusManager.instance.primaryFocus?.unfocus();
                  if (selectedItem.mediaType == 'movie') {
                    itemContext.push('/movie/${selectedItem.id}');
                  } else if (selectedItem.mediaType == 'tv') {
                    itemContext.push('/tv/${selectedItem.id}');
                  } else if (selectedItem.mediaType == 'person') {
                    itemContext.push('/actor/${selectedItem.id}');
                  }
                },
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _isClosing = true;
    clearStreams();
    super.dispose();
  }

  @override
  String get searchFieldLabel => 'Buscar película, serie o actor...';

  @override
  List<Widget>? buildActions(BuildContext context) {
    _ensureStreamsOpen();

    return [
      StreamBuilder<bool>(
        initialData: false,
        stream: isLoadingStream.stream,
        builder: (context, snapshot) {
          if (snapshot.data ?? false) {
            return SpinPerfect(
              duration: const Duration(seconds: 2),
              spins: 10,
              infinite: true,
              child: IconButton(
                onPressed: () => query = '',
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: _navyPrimary,
                  size: 24,
                ),
              ),
            );
          }

          return FadeIn(
            animate: query.isNotEmpty,
            child: IconButton(
              onPressed: () => query = '',
              icon: const Icon(
                Icons.close_rounded,
                color: _borderDark,
                size: 25,
              ),
            ),
          );
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () => _closeSearch(context),
      icon: const Icon(
        Icons.arrow_back_rounded,
        color: _borderDark,
        size: 25,
      ),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildResultsAndSuggestions();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    _onQueryChanged(query);
    return _buildResultsAndSuggestions();
  }
}

class _SearchItem extends StatelessWidget {
  final SearchResult item;
  final Function(BuildContext context, SearchResult item) onSelected;

  const _SearchItem({
    required this.item,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final (String badgeText, Color badgeColor, IconData badgeIcon) =
        switch (item.mediaType) {
      'tv' => ('TV Show', const Color(0xFF132247), Icons.tv_rounded),
      'person' => (
          'Actor / Actriz',
          const Color(0xFF0F766E),
          Icons.person_rounded,
        ),
      _ => ('Película', const Color(0xFF1E78D6), Icons.movie_rounded),
    };

    return GestureDetector(
      onTap: () => onSelected(context, item),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF0E172A),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF132247).withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: size.width * 0.2,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  item.imagePath,
                  height: 105,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(badgeIcon, size: 13, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              badgeText,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (item.mediaType != 'person')
                        Row(
                          children: [
                            Icon(
                              Icons.star_rounded,
                              color: Colors.amber.shade700,
                              size: 19,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              item.voteAverage.toStringAsFixed(1),
                              style: const TextStyle(
                                color: Color(0xFF0E172A),
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.title,
                    style: const TextStyle(
                      color: Color(0xFF0E172A),
                      fontWeight: FontWeight.w800,
                      fontSize: 15.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF334155),
                      fontSize: 12.5,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}