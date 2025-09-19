abstract class NoteRepository {
  Future<List<Note>> fetchNotes();

  Future<Note> getNote({required String id});

  Future<Note> createNote({
    required String title,
    required String content,
    List<String> tags = const <String>[],
    bool isShared = false,
  });

  Future<Note> updateNote({
    required String id,
    required String title,
    required String content,
    List<String> tags = const <String>[],
    bool isShared = false,
  });

  Future<void> toggleFavorite({
    required String id,
    required bool isFavorite,
  });
}
