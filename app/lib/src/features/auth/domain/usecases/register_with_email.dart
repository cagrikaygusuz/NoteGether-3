import 'package:app/src/features/auth/domain/entities/auth_user.dart';
import 'package:app/src/features/auth/domain/repositories/auth_repository.dart';

class RegisterWithEmail {
  const RegisterWithEmail(this._repository);

  final AuthRepository _repository;

  Future<AuthUser> call({
    required String name,
    required String email,
    required String password,
  }) {
    return _repository.registerWithEmail(
      name: name,
      email: email,
      password: password,
    );
  }
}
