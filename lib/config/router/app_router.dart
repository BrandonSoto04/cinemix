import 'package:cinemix/presentation/providers/auth/auth_provider.dart';
import 'package:cinemix/presentation/screens/actors/actor_screen.dart';
import 'package:cinemix/presentation/screens/auth/check_auth_status_screen.dart';
import 'package:cinemix/presentation/screens/auth/login_screen.dart';
import 'package:cinemix/presentation/screens/categories/categories_screen.dart';
import 'package:cinemix/presentation/screens/favorites/favorites_screen.dart';
import 'package:cinemix/presentation/screens/movies/home_screen.dart';
import 'package:cinemix/presentation/screens/movies/movie_screen.dart';
import 'package:cinemix/presentation/screens/search/search_screen.dart';
import 'package:cinemix/presentation/screens/tv_shows/tv_show_screen.dart';
import 'package:cinemix/presentation/screens/tv_shows/tv_shows_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final goRouterNotifierProvider = Provider<GoRouterNotifier>((ref) {
  return GoRouterNotifier(ref);
});

class GoRouterNotifier extends ChangeNotifier {
  final Ref _ref;
  AuthStatus _authStatus = AuthStatus.checking;

  GoRouterNotifier(this._ref) {
    _ref.listen<AuthState>(authProvider, (_, next) {
      if (_authStatus != next.authStatus) {
        _authStatus = next.authStatus;
        notifyListeners();
      }
    });
  }

  AuthStatus get authStatus => _authStatus;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final goRouterNotifier = ref.watch(goRouterNotifierProvider);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: goRouterNotifier,
    routes: [
      GoRoute(
        path: '/splash',
        name: CheckAuthStatusScreen.name,
        builder: (context, state) => const CheckAuthStatusScreen(),
      ),
      GoRoute(
        path: '/login',
        name: LoginScreen.name,
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return HomeScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeView(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tv-shows',
                builder: (context, state) => const TvShowsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/categories',
                name: CategoriesScreen.name,
                builder: (context, state) {
                  final extra = state.extra;
                  String? initialGenreName;
                  bool? initialIsMovies;
                  int? requestId;

                  if (extra is Map<String, dynamic>) {
                    initialGenreName = extra['genreName'] as String?;
                    initialIsMovies = extra['isMovies'] as bool?;
                    requestId = extra['requestId'] as int?;
                  }

                  return CategoriesScreen(
                    key: ValueKey(
                      'cat_${requestId ?? 0}_${initialIsMovies ?? true}_${initialGenreName ?? ''}',
                    ),
                    initialGenreName: initialGenreName,
                    initialIsMovies: initialIsMovies,
                    initialRequestId: requestId,
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                name: FavoritesScreen.name,
                builder: (context, state) => const FavoritesScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/search',
        name: SearchScreen.name,
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/category-explorer',
        name: 'category-explorer-screen',
        builder: (context, state) {
          final extra = state.extra;
          String? initialGenreName;
          bool? initialIsMovies;
          int? requestId;

          if (extra is Map<String, dynamic>) {
            initialGenreName = extra['genreName'] as String?;
            initialIsMovies = extra['isMovies'] as bool?;
            requestId = extra['requestId'] as int?;
          }

          return Scaffold(
            body: SafeArea(
              child: CategoriesScreen(
                key: ValueKey(
                  'cat_push_${requestId ?? 0}_${initialIsMovies ?? true}_${initialGenreName ?? ''}',
                ),
                initialGenreName: initialGenreName,
                initialIsMovies: initialIsMovies,
                initialRequestId: requestId,
                showBackButton: true,
              ),
            ),
          );
        },
      ),
      GoRoute(
        path: '/movie/:id',
        name: MovieScreen.name,
        builder: (context, state) {
          final movieId = state.pathParameters['id'] ?? 'no-id';
          return MovieScreen(movieId: movieId);
        },
      ),
      GoRoute(
        path: '/tv/:id',
        name: TvShowScreen.name,
        builder: (context, state) {
          final tvId = state.pathParameters['id'] ?? 'no-id';
          return TvShowScreen(tvId: tvId);
        },
      ),
      GoRoute(
        path: '/actor/:id',
        name: ActorScreen.name,
        builder: (context, state) {
          final actorId = state.pathParameters['id'] ?? 'no-id';
          return ActorScreen(actorId: actorId);
        },
      ),
    ],
    redirect: (context, state) {
      final isGoingTo = state.matchedLocation;
      final authStatus = goRouterNotifier.authStatus;

      if (isGoingTo == '/splash' && authStatus == AuthStatus.checking) {
        return null;
      }

      if (authStatus == AuthStatus.notAuthenticated) {
        if (isGoingTo == '/login') return null;
        return '/login';
      }

      if (authStatus == AuthStatus.authenticated) {
        if (isGoingTo == '/login' || isGoingTo == '/splash') {
          return '/';
        }
      }

      return null;
    },
  );
});