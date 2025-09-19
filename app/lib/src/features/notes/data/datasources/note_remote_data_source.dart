import 'package:app/src/features/notes/data/models/note_model.dart';

abstract class NoteRemoteDataSource {
  Future<List<NoteModel>> fetchNotes();

  Future<NoteModel> getNote({required String id});

  Future<NoteModel> createNote({
    required String title,
    required String content,
    List<String> tags = const <String>[],
    bool isShared = false,
  });

  Future<NoteModel> updateNote({
    required String id,
    required String title,
    required String content,
    List<String> tags = const <String>[],
    bool isShared = false,
  });

  Future<void> toggleFavorite({required String id, required bool isFavorite});
}
