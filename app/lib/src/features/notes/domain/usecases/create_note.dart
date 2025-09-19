import 'package:app/src/features/notes/domain/entities/note.dart';
import 'package:app/src/features/notes/domain/repositories/note_repository.dart';

class CreateNote {
  const CreateNote(this._repository);

  final NoteRepository _repository;

  Future<Note> call({
    required String title,
    required String content,
    List<String> tags = const <String>[],
    bool isShared = false,
  }) {
    return _repository.createNote(
      title: title,
      content: content,
      tags: tags,
      isShared: isShared,
    );
  }
}
