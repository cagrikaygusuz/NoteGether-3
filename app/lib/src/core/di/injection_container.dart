import 'package:get_it/get_it.dart';

import 'package:app/src/core/storage/storage_service.dart';
import 'package:app/src/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:app/src/features/auth/data/datasources/auth_remote_data_source_impl.dart';
import 'package:app/src/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:app/src/features/auth/domain/repositories/auth_repository.dart';
import 'package:app/src/features/auth/domain/usecases/register_with_email.dart';
import 'package:app/src/features/auth/domain/usecases/request_password_reset.dart';
import 'package:app/src/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:app/src/features/auth/domain/usecases/watch_auth_state.dart';
import 'package:app/src/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:app/src/features/notes/data/datasources/note_remote_data_source.dart';
import 'package:app/src/features/notes/data/datasources/note_remote_data_source_impl.dart';
import 'package:app/src/features/notes/data/repositories/note_repository_impl.dart';
import 'package:app/src/features/notes/domain/repositories/note_repository.dart';
import 'package:app/src/features/notes/domain/usecases/create_note.dart';
import 'package:app/src/features/notes/domain/usecases/get_note.dart';
import 'package:app/src/features/notes/domain/usecases/get_notes.dart';
import 'package:app/src/features/notes/domain/usecases/toggle_favorite.dart';
import 'package:app/src/features/notes/domain/usecases/update_note.dart';
import 'package:app/src/features/notes/presentation/bloc/note_editor_cubit.dart';
import 'package:app/src/features/notes/presentation/bloc/note_list_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> configureDependencies() async {
  if (!sl.isRegistered<StorageService>()) {
    final StorageService storage = await StorageService.create();
    sl.registerSingleton<StorageService>(storage);
  }

  final StorageService storage = sl<StorageService>();

  // Data sources
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(storage: storage),
      dispose: (AuthRemoteDataSource instance) {
        if (instance is AuthRemoteDataSourceImpl) {
          instance.dispose();
        }
      },
    )
    ..registerLazySingleton<NoteRemoteDataSource>(
      () => NoteRemoteDataSourceImpl(storage: storage),
    );

  // Repositories
  sl
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remoteDataSource: sl()),
    )
    ..registerLazySingleton<NoteRepository>(
      () => NoteRepositoryImpl(remoteDataSource: sl()),
    );

  // Use cases - Auth
  sl
    ..registerLazySingleton(() => SignInWithEmail(sl()))
    ..registerLazySingleton(() => RegisterWithEmail(sl()))
    ..registerLazySingleton(() => RequestPasswordReset(sl()))
    ..registerLazySingleton(() => WatchAuthState(sl()));

  // Use cases - Notes
  sl
    ..registerLazySingleton(() => GetNotes(sl()))
    ..registerLazySingleton(() => GetNote(sl()))
    ..registerLazySingleton(() => CreateNote(sl()))
    ..registerLazySingleton(() => UpdateNote(sl()))
    ..registerLazySingleton(() => ToggleFavorite(sl()));

  // Presentation
  sl
    ..registerFactory(() => SignInCubit(signInWithEmail: sl()))
    ..registerFactory(() => NoteListCubit(getNotes: sl(), toggleFavorite: sl()))
    ..registerFactory(
      () => NoteEditorCubit(getNote: sl(), createNote: sl(), updateNote: sl()),
    );
}
