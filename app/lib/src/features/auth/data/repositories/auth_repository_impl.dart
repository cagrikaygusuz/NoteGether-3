import 'dart:async';

import 'package:app/src/core/errors/exceptions.dart';
import 'package:app/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:app/src/features/auth/data/models/auth_user_model.dart';
import 'package:app/src/features/auth/domain/entities/auth_user.dart';
import 'package:app/src/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required AuthRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final AuthRemoteDataSource _remoteDataSource;

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final AuthUserModel model = await _remoteDataSource.signInWithEmail(
        email: email,
        password: password,
      );
      return model;
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException('Unable to sign in right now');
    }
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final AuthUserModel model = await _remoteDataSource.registerWithEmail(
        name: name,
        email: email,
        password: password,
      );
      return model;
    } on AuthException {
      rethrow;
    } catch (_) {
      throw AuthException('Unable to create an account right now');
    }
  }

  @override
  Future<void> requestPasswordReset({required String email}) {
    return _remoteDataSource.requestPasswordReset(email: email);
  }

  @override
  Future<void> signOut() {
    return _remoteDataSource.signOut();
  }

  @override
  Stream<AuthUser?> watchAuthState() {
    return _remoteDataSource.watchAuthState().map((AuthUserModel? model) {
      return model;
    });
  }
}
