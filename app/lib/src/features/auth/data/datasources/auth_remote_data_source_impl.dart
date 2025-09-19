import 'dart:async';

import 'package:app/src/core/errors/exceptions.dart';
import 'package:app/src/core/storage/storage_service.dart';
import 'package:app/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:app/src/features/auth/data/models/auth_user_model.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl({required StorageService storage})
    : _storage = storage;

  final StorageService _storage;

  static const String _storageFile = 'auth.json';

  final Map<String, AuthUserModel> _users = <String, AuthUserModel>{};
  final Map<String, String> _passwords = <String, String>{};
  final StreamController<AuthUserModel?> _authStateController =
      StreamController<AuthUserModel?>.broadcast();
  AuthUserModel? _currentUser;
  bool _initialized = false;

  @override
  Future<AuthUserModel> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _ensureLoaded();
    final String key = email.toLowerCase();
    final AuthUserModel? existing = _users[key];
    if (existing == null || _passwords[key] != password) {
      throw AuthException('Invalid email or password');
    }

    _setCurrentUser(existing);
    await _persist();
    return existing;
  }

  @override
  Future<AuthUserModel> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    await _ensureLoaded();
    final String key = email.toLowerCase();
    if (_users.containsKey(key)) {
      throw AuthException('Email already registered');
    }

    final AuthUserModel user = AuthUserModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      email: key,
      displayName: name,
    );

    _users[key] = user;
    _passwords[key] = password;
    _setCurrentUser(user);
    await _persist();
    return user;
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {
    await _ensureLoaded();
    final String key = email.toLowerCase();
    if (!_users.containsKey(key)) {
      throw AuthException('No account found for that email');
    }
  }

  @override
  Future<void> signOut() async {
    await _ensureLoaded();
    _setCurrentUser(null);
    await _persist();
  }

  @override
  Stream<AuthUserModel?> watchAuthState() {
    unawaited(_ensureLoaded());
    return _authStateController.stream;
  }

  void dispose() {
    _authStateController.close();
  }

  Future<void> _ensureLoaded() async {
    if (_initialized) {
      return;
    }

    final Map<String, dynamic> raw = await _storage.readMap(_storageFile);
    final Map<String, dynamic> rawUsers =
        raw['users'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final Map<String, dynamic> rawPasswords =
        raw['passwords'] as Map<String, dynamic>? ?? <String, dynamic>{};

    _users
      ..clear()
      ..addEntries(
        rawUsers.entries.map(
          (MapEntry<String, dynamic> entry) => MapEntry<String, AuthUserModel>(
            entry.key,
            AuthUserModel.fromJson(
              Map<String, dynamic>.from(entry.value as Map),
            ),
          ),
        ),
      );

    _passwords
      ..clear()
      ..addEntries(
        rawPasswords.entries.map(
          (MapEntry<String, dynamic> entry) =>
              MapEntry<String, String>(entry.key, entry.value as String),
        ),
      );

    final String? currentEmail = raw['currentUser'] as String?;
    _currentUser = currentEmail != null ? _users[currentEmail] : null;

    if (_users.isEmpty) {
      _seedDemoUser();
      await _persist();
    } else {
      _authStateController.add(_currentUser);
    }

    _initialized = true;
  }

  Future<void> _persist() async {
    await _storage.write(_storageFile, <String, dynamic>{
      'users': _users.map(
        (String key, AuthUserModel value) =>
            MapEntry<String, dynamic>(key, value.toJson()),
      ),
      'passwords': _passwords,
      'currentUser': _currentUser?.email,
    });
  }

  void _setCurrentUser(AuthUserModel? user) {
    _currentUser = user;
    _authStateController.add(user);
  }

  void _seedDemoUser() {
    const String email = 'demo@notegether.app';
    const String password = 'demo123';
    final AuthUserModel demoUser = AuthUserModel(
      id: 'demo-user',
      email: email,
      displayName: 'Demo Collaborator',
    );

    _users[email] = demoUser;
    _passwords[email] = password;
    _setCurrentUser(null);
  }
}
