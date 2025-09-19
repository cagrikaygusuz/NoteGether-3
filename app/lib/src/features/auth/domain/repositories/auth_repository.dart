import 'package:app/src/features/auth/domain/entities/auth_user.dart';

abstract class AuthRepository {
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUser> registerWithEmail({
    required String name,
    required String email,
    required String password,
  });

  Future<void> requestPasswordReset({required String email});

  Future<void> signOut();

  Stream<AuthUser?> watchAuthState();
}
