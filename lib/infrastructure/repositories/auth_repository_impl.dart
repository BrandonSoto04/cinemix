import 'package:cinemix/domain/datasources/auth_datasource.dart';
import 'package:cinemix/domain/entities/user_entity.dart';
import 'package:cinemix/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl extends AuthRepository {
  final AuthDatasource datasource;
  AuthRepositoryImpl(this.datasource);

  @override
  Future<UserEntity?> checkAuthStatus() => datasource.checkAuthStatus();

  @override
  Future<UserEntity> login(String email, String password) =>
      datasource.login(email, password);

  @override
  Future<void> logout() => datasource.logout();

  @override
  Future<UserEntity> register(String email, String password, String name) =>
      datasource.register(email, password, name);
}