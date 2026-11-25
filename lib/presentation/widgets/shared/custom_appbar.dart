import 'package:cinemix/domain/entities/search_result.dart';
import 'package:cinemix/presentation/delegates/search_multi_delegate.dart';
import 'package:cinemix/presentation/providers/search/search_provider.dart';
import 'package:cinemix/presentation/widgets/shared/user_profile_menu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CustomAppbar extends ConsumerWidget {
  const CustomAppbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        );

    return Container(
      width: double.infinity,
      height: 64,
      padding: const EdgeInsets.only(top: 10, left: 12, right: 12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: UserProfileMenu(),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/cinemix_icon.jpeg',
                  width: 34,
                  height: 34,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      Icon(Icons.movie_outlined, color: colors.primary),
                ),
              ),
              const SizedBox(width: 8),
              RichText(
                text: TextSpan(
                  style: titleStyle,
                  children: [
                    const TextSpan(
                      text: 'Cine',
                      style: TextStyle(color: Color(0xFF0E172A)),
                    ),
                    TextSpan(
                      text: 'Mix',
                      style: TextStyle(color: colors.primary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: () {
                final searchedResults = ref.read(searchedResultsProvider);
                final searchQuery = ref.read(searchQueryProvider);

                showSearch<SearchResult?>(
                  query: searchQuery,
                  context: context,
                  delegate: SearchMultiDelegate(
                    initialResults: searchedResults,
                    searchMulti: ref
                        .read(searchedResultsProvider.notifier)
                        .searchByQuery,
                  ),
                );
              },
              icon: const Icon(
                Icons.search_rounded,
                size: 32,
                color: Color(0xFF0E172A),
                shadows: [
                  Shadow(color: Color(0xFF0E172A), offset: Offset(0.6, 0)),
                  Shadow(color: Color(0xFF0E172A), offset: Offset(-0.6, 0)),
                  Shadow(color: Color(0xFF0E172A), offset: Offset(0, 0.6)),
                  Shadow(color: Color(0xFF0E172A), offset: Offset(0, -0.6)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}