import 'dart:async';
import 'package:animate_do/animate_do.dart';
import 'package:cinemix/domain/entities/search_result.dart';
import 'package:cinemix/presentation/providers/search/search_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SearchScreen extends ConsumerStatefulWidget {
  static const name = 'search-screen';

  const SearchScreen({super.key});

  @override
  SearchScreenState createState() => SearchScreenState();
}

class SearchScreenState extends ConsumerState<SearchScreen> {
  static const Color _bgLightBlue = Color(0xFFEEF3FB);
  static const Color _navyPrimary = Color(0xFF132247);
  static const Color _borderDark = Color(0xFF0E172A);

  late final TextEditingController _searchController;
  late final FocusNode _focusNode;
  Timer? _debounceTimer;
  List<SearchResult> _results = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final initialQuery = ref.read(searchQueryProvider);
    final initialResults = ref.read(searchedResultsProvider);

    _searchController = TextEditingController(text: initialQuery);
    _focusNode = FocusNode();
    _results = initialResults;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounceTimer?.cancel();
    setState(() {
      _isLoading = true;
    });

    _debounceTimer = Timer(const Duration(milliseconds: 450), () async {
      final results = await ref
          .read(searchedResultsProvider.notifier)
          .searchByQuery(value);
      if (!mounted) return;
      setState(() {
        _results = results;
        _isLoading = false;
      });
    });
  }

  void _clearQuery() {
    _debounceTimer?.cancel();
    _searchController.clear();
    _onQueryChanged('');
    _focusNode.requestFocus();
  }

  void _goBack() {
    _debounceTimer?.cancel();
    _focusNode.unfocus();
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  void _onSelectItem(SearchResult item) {
    _focusNode.unfocus();
    if (item.mediaType == 'movie') {
      context.push('/movie/${item.id}');
    } else if (item.mediaType == 'tv') {
      context.push('/tv/${item.id}');
    } else if (item.mediaType == 'person') {
      context.push('/actor/${item.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasQuery = _searchController.text.isNotEmpty;

    return Scaffold(
      backgroundColor: _bgLightBlue,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _borderDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        shape: const Border(
          bottom: BorderSide(color: _borderDark, width: 2.0),
        ),
        leading: IconButton(
          onPressed: _goBack,
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: _borderDark,
            size: 25,
          ),
        ),
        titleSpacing: 0,
        title: TextField(
          controller: _searchController,
          focusNode: _focusNode,
          onChanged: _onQueryChanged,
          style: const TextStyle(
            color: _borderDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
          decoration: const InputDecoration(
            hintText: 'Buscar película, serie o actor...',
            hintStyle: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            isDense: true,
          ),
        ),
        actions: [
          if (_isLoading)
            SpinPerfect(
              duration: const Duration(seconds: 2),
              spins: 10,
              infinite: true,
              child: IconButton(
                onPressed: _clearQuery,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: _navyPrimary,
                  size: 24,
                ),
              ),
            )
          else
            FadeIn(
              animate: hasQuery,
              child: IconButton(
                onPressed: hasQuery ? _clearQuery : null,
                icon: const Icon(
                  Icons.close_rounded,
                  color: _borderDark,
                  size: 25,
                ),
              ),
            ),
        ],
      ),
      body: ColoredBox(
        color: _bgLightBlue,
        child: (_results.isEmpty && hasQuery && !_isLoading)
            ? const Center(
                child: Text(
                  'No se encontraron películas, series o actores',
                  style: TextStyle(
                    color: _borderDark,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _results.length,
                itemBuilder: (context, index) => _SearchItem(
                  item: _results[index],
                  onSelected: _onSelectItem,
                ),
              ),
      ),
    );
  }
}

class _SearchItem extends StatelessWidget {
  final SearchResult item;
  final ValueChanged<SearchResult> onSelected;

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
      onTap: () => onSelected(item),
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