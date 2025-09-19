import 'package:app/src/core/errors/exceptions.dart';
import 'package:app/src/features/notes/data/datasources/note_remote_data_source.dart';
import 'package:app/src/features/notes/data/models/note_model.dart';
import 'package:app/src/features/notes/domain/entities/note.dart';
import 'package:app/src/features/notes/domain/repositories/note_repository.dart';

class NoteRepositoryImpl implements NoteRepository {
  NoteRepositoryImpl({required NoteRemoteDataSource remoteDataSource})
      : _remoteDataSource = remoteDataSource;

  final NoteRemoteDataSource _remoteDataSource;

  @override
  Future<List<Note>> fetchNotes() async {
    try {
      final List<NoteModel> result = await _remoteDataSource.fetchNotes();
      return result;
    } on NoteException {
      rethrow;
    } catch (_) {
      throw NoteException('Unable to load notes');
    }
  }

  @override
  Future<Note> getNote({required String id}) async {
    try {
      return await _remoteDataSource.getNote(id: id);
    } on NoteException {
      rethrow;
    } catch (_) {
      throw NoteException('Unable to load note');
    }
  }

  @override
  Future<Note> createNote({
    required String title,
    required String content,
    List<String> tags = const <String>[],
    bool isShared = false,
  }) async {
    try {
      return await _remoteDataSource.createNote(
        title: title,
        content: content,
        tags: tags,
        isShared: isShared,
      );
    } on NoteException {
      rethrow;
    } catch (_) {
      throw NoteException('Unable to create note');
    }
  }

  @override
  Future<Note> updateNote({
    required String id,
    required String title,
    required String content,
    List<String> tags = const <String>[],
    bool isShared = false,
  }) async {
    try {
      return await _remoteDataSource.updateNote(
        id: id,
        title: title,
        content: content,
        tags: tags,
        isShared: isShared,
      );
    } on NoteException {
      rethrow;
    } catch (_) {
      throw NoteException('Unable to update note');
    }
  }

  @override
  Future<void> toggleFavorite({
    required String id,
    required bool isFavorite,
  }) async {
    try {
      await _remoteDataSource.toggleFavorite(id: id, isFavorite: isFavorite);
    } on NoteException {
      rethrow;
    } catch (_) {
      throw NoteException('Unable to update favorite state');
    }
  }
}
