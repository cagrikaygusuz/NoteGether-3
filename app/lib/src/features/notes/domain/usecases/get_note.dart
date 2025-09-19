import 'package:app/src/features/notes/domain/entities/note.dart';
import 'package:app/src/features/notes/domain/repositories/note_repository.dart';

class GetNote {
  const GetNote(this._repository);

  final NoteRepository _repository;

  Future<Note> call({required String id}) {
    return _repository.getNote(id: id);
  }
}
