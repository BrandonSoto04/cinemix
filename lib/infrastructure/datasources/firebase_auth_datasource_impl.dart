import 'package:cinemix/domain/datasources/auth_datasource.dart';
import 'package:cinemix/domain/entities/user_entity.dart';
import 'package:cinemix/infrastructure/errors/auth_errors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthDatasourceImpl extends AuthDatasource {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Future<UserEntity> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user!;
      return UserEntity(
        id: user.uid,
        email: user.email ?? email,
        name: user.displayName ?? email.split('@').first,
        photoUrl: user.photoURL,
      );
    } on FirebaseAuthException catch (e) {
      throw CustomError(_mapFirebaseError(e.code));
    } catch (_) {
      throw CustomError('Error inesperado al iniciar sesión.');
    }
  }

  @override
  Future<UserEntity> register(String email, String password, String name) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user!;
      await user.updateDisplayName(name.trim());

      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      return UserEntity(
        id: user.uid,
        email: email.trim(),
        name: name.trim(),
      );
    } on FirebaseAuthException catch (e) {
      throw CustomError(_mapFirebaseError(e.code));
    } catch (_) {
      throw CustomError('No se pudo completar el registro.');
    }
  }

  @override
  Future<void> logout() async {
    await _auth.signOut();
  }

  @override
  Future<UserEntity?> checkAuthStatus() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    return UserEntity(
      id: user.uid,
      email: user.email ?? '',
      name: user.displayName ?? (user.email?.split('@').first ?? 'Usuario'),
      photoUrl: user.photoURL,
    );
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'wrong-password':
        return 'Contraseña incorrecta.';
      case 'email-already-in-use':
        return 'Este correo ya está registrado.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'invalid-email':
        return 'El formato del correo no es válido.';
      case 'network-request-failed':
        return 'Sin conexión a internet.';
      default:
        return 'Error de autenticación ($code).';
    }
  }
}