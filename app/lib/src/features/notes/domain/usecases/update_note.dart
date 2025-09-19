import 'package:app/src/features/notes/domain/entities/note.dart';
import 'package:app/src/features/notes/domain/repositories/note_repository.dart';

class UpdateNote {
  const UpdateNote(this._repository);

  final NoteRepository _repository;

  Future<Note> call({
    required String id,
    required String title,
    required String content,
    List<String> tags = const <String>[],
    bool isShared = false,
  }) {
    return _repository.updateNote(
      id: id,
      title: title,
      content: content,
      tags: tags,
      isShared: isShared,
    );
  }
}
