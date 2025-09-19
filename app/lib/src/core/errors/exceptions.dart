class AppException implements Exception {
  AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthException extends AppException {
  AuthException(super.message);
}

class NoteException extends AppException {
  NoteException(super.message);
}
