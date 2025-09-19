import 'package:app/src/features/notes/domain/repositories/note_repository.dart';

class ToggleFavorite {
  const ToggleFavorite(this._repository);

  final NoteRepository _repository;

  Future<void> call({required String id, required bool isFavorite}) {
    return _repository.toggleFavorite(id: id, isFavorite: isFavorite);
  }
}
