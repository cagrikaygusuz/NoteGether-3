import 'package:app/src/features/auth/domain/entities/auth_user.dart';
import 'package:app/src/features/auth/domain/repositories/auth_repository.dart';

class WatchAuthState {
  const WatchAuthState(this._repository);

  final AuthRepository _repository;

  Stream<AuthUser?> call() {
    return _repository.watchAuthState();
  }
}
