import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:app/src/core/di/injection_container.dart';
import 'package:app/src/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app/src/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:app/src/features/auth/presentation/screens/registration_screen.dart';
import 'package:app/src/features/auth/presentation/screens/sign_in_screen.dart';
import 'package:app/src/features/auth/presentation/screens/welcome_screen.dart';
import 'package:app/src/features/notes/presentation/bloc/note_editor_cubit.dart';
import 'package:app/src/features/notes/presentation/bloc/note_list_cubit.dart';
import 'package:app/src/features/notes/presentation/screens/note_editor_screen.dart';
import 'package:app/src/features/notes/presentation/screens/notes_list_screen.dart';

enum AppRoute {
  welcome,
  signIn,
  registration,
  forgotPassword,
  notesList,
  noteEditor,
}

class AppRouter {
  AppRouter();

  late final GoRouter router = GoRouter(
    initialLocation: _Paths.welcome,
    routes: <GoRoute>[
      GoRoute(
        path: _Paths.welcome,
        name: AppRoute.welcome.name,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: _Paths.signIn,
        name: AppRoute.signIn.name,
        builder: (context, state) => BlocProvider<SignInCubit>(
          create: (_) => sl<SignInCubit>(),
          child: const SignInScreen(),
        ),
      ),
      GoRoute(
        path: _Paths.registration,
        name: AppRoute.registration.name,
        builder: (context, state) => const RegistrationScreen(),
      ),
      GoRoute(
        path: _Paths.forgotPassword,
        name: AppRoute.forgotPassword.name,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: _Paths.notesList,
        name: AppRoute.notesList.name,
        builder: (context, state) => BlocProvider<NoteListCubit>(
          create: (_) => sl<NoteListCubit>()..loadNotes(),
          child: const NotesListScreen(),
        ),
      ),
      GoRoute(
        path: _Paths.noteEditor,
        name: AppRoute.noteEditor.name,
        builder: (context, state) {
          final String? noteId = state.extra as String?;
          return BlocProvider<NoteEditorCubit>(
            create: (_) => sl<NoteEditorCubit>(),
            child: NoteEditorScreen(noteId: noteId),
          );
        },
      ),
    ],
  );
}

abstract final class _Paths {
  static const String welcome = '/';
  static const String signIn = '/sign-in';
  static const String registration = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String notesList = '/notes';
  static const String noteEditor = '/notes/editor';
}
