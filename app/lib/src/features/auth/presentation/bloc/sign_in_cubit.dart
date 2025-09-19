import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:app/src/core/errors/exceptions.dart';
import 'package:app/src/features/auth/domain/usecases/sign_in_with_email.dart';

enum SignInStatus { initial, editing, submitting, success, failure }

class SignInState extends Equatable {
  const SignInState({
    this.email = '',
    this.password = '',
    this.status = SignInStatus.initial,
    this.errorMessage,
  });

  final String email;
  final String password;
  final SignInStatus status;
  final String? errorMessage;

  bool get isValidEmail => email.contains('@');

  bool get isValidPassword => password.length >= 6;

  SignInState copyWith({
    String? email,
    String? password,
    SignInStatus? status,
    String? errorMessage,
    bool removeErrorMessage = false,
  }) {
    return SignInState(
      email: email ?? this.email,
      password: password ?? this.password,
      status: status ?? this.status,
      errorMessage: removeErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[email, password, status, errorMessage];
}

class SignInCubit extends Cubit<SignInState> {
  SignInCubit({required SignInWithEmail signInWithEmail})
    : _signInWithEmail = signInWithEmail,
      super(const SignInState());

  final SignInWithEmail _signInWithEmail;

  void emailChanged(String value) {
    emit(
      state.copyWith(
        email: value.trim(),
        status: SignInStatus.editing,
        removeErrorMessage: true,
      ),
    );
  }

  void passwordChanged(String value) {
    emit(
      state.copyWith(
        password: value,
        status: SignInStatus.editing,
        removeErrorMessage: true,
      ),
    );
  }

  Future<void> submit() async {
    if (!state.isValidEmail || !state.isValidPassword) {
      emit(
        state.copyWith(
          status: SignInStatus.failure,
          errorMessage: 'Invalid credentials',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: SignInStatus.submitting, removeErrorMessage: true),
    );

    try {
      await _signInWithEmail(email: state.email, password: state.password);
      emit(
        state.copyWith(status: SignInStatus.success, removeErrorMessage: true),
      );
    } on AuthException catch (error) {
      emit(
        state.copyWith(
          status: SignInStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SignInStatus.failure,
          errorMessage: 'Something went wrong. Try again.',
        ),
      );
    }
  }
}
