import 'package:cinemix/domain/entities/user_entity.dart';
import 'package:cinemix/domain/repositories/auth_repository.dart';
import 'package:cinemix/infrastructure/datasources/firebase_auth_datasource_impl.dart';
import 'package:cinemix/infrastructure/errors/auth_errors.dart';
import 'package:cinemix/infrastructure/repositories/auth_repository_impl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthStatus { checking, authenticated, notAuthenticated }

class AuthState {
  final AuthStatus authStatus;
  final UserEntity? user;
  final String errorMessage;
  final bool isLoading;
  final bool isLoginSuccess;
  final bool isLoggingOut;
  final bool isLogoutSuccess;

  AuthState({
    this.authStatus = AuthStatus.checking,
    this.user,
    this.errorMessage = '',
    this.isLoading = false,
    this.isLoginSuccess = false,
    this.isLoggingOut = false,
    this.isLogoutSuccess = false,
  });

  AuthState copyWith({
    AuthStatus? authStatus,
    UserEntity? user,
    String? errorMessage,
    bool? isLoading,
    bool? isLoginSuccess,
    bool? isLoggingOut,
    bool? isLogoutSuccess,
  }) =>
      AuthState(
        authStatus: authStatus ?? this.authStatus,
        user: user ?? this.user,
        errorMessage: errorMessage ?? this.errorMessage,
        isLoading: isLoading ?? this.isLoading,
        isLoginSuccess: isLoginSuccess ?? this.isLoginSuccess,
        isLoggingOut: isLoggingOut ?? this.isLoggingOut,
        isLogoutSuccess: isLogoutSuccess ?? this.isLogoutSuccess,
      );
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(FirebaseAuthDatasourceImpl());
});

final authProvider = NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends Notifier<AuthState> {
  late final AuthRepository _authRepository;

  @override
  AuthState build() {
    _authRepository = ref.watch(authRepositoryProvider);
    Future.microtask(() => checkAuthStatus());
    return AuthState();
  }

  Future<void> loginUser(String email, String password) async {
    state = state.copyWith(
      isLoading: true,
      isLoginSuccess: false,
      isLoggingOut: false,
      isLogoutSuccess: false,
      errorMessage: '',
    );
    try {
      final user = await _authRepository.login(email, password);
      await _completeWithSuccessAnimation(user);
    } on CustomError catch (e) {
      logout(e.message);
    } catch (_) {
      logout('Error no controlado');
    }
  }

  Future<void> registerUser(String email, String password, String name) async {
    state = state.copyWith(
      isLoading: true,
      isLoginSuccess: false,
      isLoggingOut: false,
      isLogoutSuccess: false,
      errorMessage: '',
    );
    try {
      final user = await _authRepository.register(email, password, name);
      await _completeWithSuccessAnimation(user);
    } on CustomError catch (e) {
      logout(e.message);
    } catch (_) {
      logout('Error no controlado');
    }
  }

  Future<void> _completeWithSuccessAnimation(UserEntity user) async {
    state = state.copyWith(
      user: user,
      isLoading: false,
      isLoginSuccess: true,
      errorMessage: '',
    );

    await Future.delayed(const Duration(milliseconds: 1300));
    _setLoggedUser(user);
  }

  Future<void> checkAuthStatus() async {
    final user = await _authRepository.checkAuthStatus();
    if (user == null) return logout();
    _setLoggedUser(user);
  }

  void _setLoggedUser(UserEntity user) {
    state = state.copyWith(
      user: user,
      authStatus: AuthStatus.authenticated,
      errorMessage: '',
      isLoading: false,
      isLoginSuccess: false,
      isLoggingOut: false,
      isLogoutSuccess: false,
    );
  }

  Future<void> logoutUser() async {
    state = state.copyWith(
      isLoggingOut: true,
      isLogoutSuccess: false,
      errorMessage: '',
    );

    await _authRepository.logout();

    state = state.copyWith(
      isLoggingOut: false,
      isLogoutSuccess: true,
    );

    await Future.delayed(const Duration(milliseconds: 1300));

    state = AuthState(
      authStatus: AuthStatus.notAuthenticated,
      user: null,
      errorMessage: '',
      isLoading: false,
      isLoginSuccess: false,
      isLoggingOut: false,
      isLogoutSuccess: false,
    );
  }

  Future<void> logout([String? errorMessage]) async {
    await _authRepository.logout();
    state = state.copyWith(
      authStatus: AuthStatus.notAuthenticated,
      user: null,
      errorMessage: errorMessage ?? '',
      isLoading: false,
      isLoginSuccess: false,
      isLoggingOut: false,
      isLogoutSuccess: false,
    );
  }
}