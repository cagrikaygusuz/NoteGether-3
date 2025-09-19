import 'package:app/src/features/auth/domain/entities/auth_user.dart';
import 'package:app/src/features/auth/domain/repositories/auth_repository.dart';

class SignInWithEmail {
  const SignInWithEmail(this._repository);

  final AuthRepository _repository;

  Future<AuthUser> call({required String email, required String password}) {
    return _repository.signInWithEmail(email: email, password: password);
  }
}
