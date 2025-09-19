import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:app/src/core/errors/exceptions.dart';
import 'package:app/src/features/notes/domain/entities/note.dart';
import 'package:app/src/features/notes/domain/usecases/create_note.dart';
import 'package:app/src/features/notes/domain/usecases/get_note.dart';
import 'package:app/src/features/notes/domain/usecases/update_note.dart';

part 'note_editor_state.dart';

class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit({
    required GetNote getNote,
    required CreateNote createNote,
    required UpdateNote updateNote,
  }) : _getNote = getNote,
       _createNote = createNote,
       _updateNote = updateNote,
       super(const NoteEditorState());

  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  Timer? _autosaveTimer;
  static const Duration _autosaveDelay = Duration(seconds: 3);

  Future<void> initialize({String? noteId}) async {
    if (state.status != NoteEditorStatus.initial) {
      return;
    }

    if (noteId == null) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.ready,
          noteId: null,
          isNewNote: true,
          title: '',
          content: '',
          tags: const <String>[],
          tagInput: '',
          lastSavedAt: null,
          closeOnSuccess: false,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: NoteEditorStatus.loading,
        noteId: noteId,
        isNewNote: false,
        closeOnSuccess: false,
      ),
    );

    try {
      final Note note = await _getNote(id: noteId);
      emit(
        state.copyWith(
          status: NoteEditorStatus.ready,
          title: note.title,
          content: note.content,
          tags: note.tags,
          tagInput: note.tags.join(', '),
          hasPendingChanges: false,
          lastSavedAt: note.updatedAt,
          closeOnSuccess: false,
        ),
      );
    } on NoteException catch (error) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: error.message,
          closeOnSuccess: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: 'Unable to load note.',
          closeOnSuccess: false,
        ),
      );
    }
  }

  void titleChanged(String value) {
    if (value == state.title) {
      return;
    }
    emit(
      state.copyWith(
        title: value,
        hasPendingChanges: true,
        removeErrorMessage: true,
        closeOnSuccess: false,
      ),
    );
    _scheduleAutosave();
  }

  void contentChanged(String value) {
    if (value == state.content) {
      return;
    }
    emit(
      state.copyWith(
        content: value,
        hasPendingChanges: true,
        removeErrorMessage: true,
        closeOnSuccess: false,
      ),
    );
    _scheduleAutosave();
  }

  void tagInputChanged(String value) {
    final List<String> tags = _parseTags(value);
    emit(
      state.copyWith(
        tags: tags,
        tagInput: value,
        hasPendingChanges: true,
        removeErrorMessage: true,
        closeOnSuccess: false,
      ),
    );
    _scheduleAutosave();
  }

  Future<void> save({bool closeEditor = false}) async {
    if (state.status == NoteEditorStatus.saving) {
      return;
    }

    _autosaveTimer?.cancel();

    emit(
      state.copyWith(
        status: NoteEditorStatus.saving,
        removeErrorMessage: true,
        closeOnSuccess: closeEditor,
      ),
    );

    try {
      final String trimmedTitle = state.title.trim();
      final String trimmedContent = state.content.trim();
      final List<String> normalizedTags = _deduplicateTags(state.tags);

      Note saved;
      if (state.isNewNote) {
        saved = await _createNote(
          title: trimmedTitle,
          content: trimmedContent,
          tags: normalizedTags,
        );
      } else {
        saved = await _updateNote(
          id: state.noteId!,
          title: trimmedTitle,
          content: trimmedContent,
          tags: normalizedTags,
        );
      }

      emit(
        state.copyWith(
          status: NoteEditorStatus.success,
          hasPendingChanges: false,
          noteId: saved.id,
          isNewNote: false,
          title: saved.title,
          content: saved.content,
          tags: saved.tags,
          tagInput: saved.tags.join(', '),
          savedNote: saved,
          closeOnSuccess: closeEditor,
          lastSavedAt: saved.updatedAt,
        ),
      );
    } on NoteException catch (error) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: error.message,
          closeOnSuccess: false,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: 'Unable to save note.',
          closeOnSuccess: false,
        ),
      );
    }
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(_autosaveDelay, () async {
      if (!state.hasPendingChanges) {
        return;
      }
      await save();
    });
  }

  List<String> _parseTags(String input) {
    final List<String> raw = input
        .split(',')
        .map((String tag) => tag.trim())
        .where((String tag) => tag.isNotEmpty)
        .toList(growable: false);
    return _deduplicateTags(raw);
  }

  List<String> _deduplicateTags(List<String> tags) {
    final Set<String> normalized = <String>{};
    final List<String> ordered = <String>[];
    for (final String tag in tags) {
      final String lower = tag.toLowerCase();
      if (normalized.add(lower)) {
        ordered.add(tag);
      }
    }
    return ordered;
  }

  @override
  Future<void> close() {
    _autosaveTimer?.cancel();
    return super.close();
  }
}
