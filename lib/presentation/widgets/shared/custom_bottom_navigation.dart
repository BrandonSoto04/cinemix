import 'package:cinemix/presentation/providers/favorites/favorites_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CustomBottomNavigation extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const CustomBottomNavigation({
    super.key,
    required this.navigationShell,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesCount = ref.watch(favoritesProvider).length;
    const darkInk = Color(0xFF0E172A);
    const navySelected = Color(0xFF132247);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFEEF3FB),
        border: Border(
          top: BorderSide(color: Color(0xFFCBD8EE), width: 1.4),
        ),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFFEEF3FB),
        currentIndex: navigationShell.currentIndex,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        elevation: 0,
        selectedItemColor: navySelected,
        unselectedItemColor: darkInk,
        selectedIconTheme: const IconThemeData(color: navySelected, size: 27),
        unselectedIconTheme: const IconThemeData(color: darkInk, size: 24),
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 12,
          color: navySelected,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 11.5,
          color: darkInk,
        ),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.movie_outlined),
            activeIcon: Icon(Icons.movie_rounded),
            label: 'Películas',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.tv_outlined),
            activeIcon: Icon(Icons.tv_rounded),
            label: 'TV Shows',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined),
            activeIcon: Icon(Icons.category_rounded),
            label: 'Categorías',
          ),
          BottomNavigationBarItem(
            icon: Badge(
              backgroundColor: const Color(0xFF1E78D6),
              textColor: Colors.white,
              isLabelVisible: favoritesCount > 0,
              label: Text('$favoritesCount'),
              child: const Icon(Icons.favorite_outline_rounded),
            ),
            activeIcon: Badge(
              backgroundColor: navySelected,
              textColor: Colors.white,
              isLabelVisible: favoritesCount > 0,
              label: Text('$favoritesCount'),
              child: const Icon(Icons.favorite_rounded),
            ),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}