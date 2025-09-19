import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:app/src/core/errors/exceptions.dart';
import 'package:app/src/features/auth/domain/entities/auth_user.dart';
import 'package:app/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:app/src/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:app/src/features/auth/presentation/bloc/sign_in_cubit.dart';

void main() {
  late SignInCubit cubit;
  late FakeAuthRepository repository;

  setUp(() {
    repository = FakeAuthRepository(
      validEmail: 'user@example.com',
      validPassword: 'secure-pass',
    );
    cubit = SignInCubit(signInWithEmail: SignInWithEmail(repository));
  });

  tearDown(() => cubit.close());

  test('initial state has empty credentials', () {
    expect(cubit.state.email, isEmpty);
    expect(cubit.state.password, isEmpty);
    expect(cubit.state.status, SignInStatus.initial);
  });

  test('emailChanged updates state', () async {
    final Future<void> expectation = expectLater(
      cubit.stream,
      emits(
        predicate<SignInState>(
          (SignInState state) =>
              state.email == 'user@example.com' &&
              state.status == SignInStatus.editing,
        ),
      ),
    );

    cubit.emailChanged('user@example.com');
    await expectation;
  });

  test('submit emits failure when credentials invalid locally', () async {
    final Future<void> expectation = expectLater(
      cubit.stream,
      emits(
        predicate<SignInState>(
          (SignInState state) =>
              state.status == SignInStatus.failure &&
              state.errorMessage == 'Invalid credentials',
        ),
      ),
    );

    await cubit.submit();
    await expectation;
  });

  test('submit emits failure when repository rejects credentials', () async {
    cubit.emailChanged('user@example.com');
    cubit.passwordChanged('wrong-pass');

    final Future<void> expectation = expectLater(
      cubit.stream,
      emitsInOrder(<Matcher>[
        predicate<SignInState>(
          (SignInState state) => state.status == SignInStatus.submitting,
        ),
        predicate<SignInState>(
          (SignInState state) =>
              state.status == SignInStatus.failure &&
              state.errorMessage == 'Invalid email or password',
        ),
      ]),
    );

    await cubit.submit();
    await expectation;
  });

  test('submit emits success when credentials valid', () async {
    cubit.emailChanged('user@example.com');
    cubit.passwordChanged('secure-pass');

    final Future<void> expectation = expectLater(
      cubit.stream,
      emitsInOrder(<Matcher>[
        predicate<SignInState>(
          (SignInState state) => state.status == SignInStatus.submitting,
        ),
        predicate<SignInState>(
          (SignInState state) => state.status == SignInStatus.success,
        ),
      ]),
    );

    await cubit.submit();
    await expectation;
  });
}

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({required this.validEmail, required this.validPassword});

  final String validEmail;
  final String validPassword;

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (email == validEmail && password == validPassword) {
      return AuthUser(id: '1', email: validEmail, displayName: 'Test User');
    }
    throw AuthException('Invalid email or password');
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> requestPasswordReset({required String email}) async {}

  @override
  Future<void> signOut() async {}

  @override
  Stream<AuthUser?> watchAuthState() {
    return const Stream<AuthUser?>.empty();
  }
}
