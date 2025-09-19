import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:app/src/core/errors/exceptions.dart';
import 'package:app/src/features/notes/domain/entities/note.dart';
import 'package:app/src/features/notes/domain/usecases/get_notes.dart';
import 'package:app/src/features/notes/domain/usecases/toggle_favorite.dart';

part 'note_list_state.dart';

class NoteListCubit extends Cubit<NoteListState> {
  NoteListCubit({
    required GetNotes getNotes,
    required ToggleFavorite toggleFavorite,
  }) : _getNotes = getNotes,
       _toggleFavorite = toggleFavorite,
       super(const NoteListState());

  final GetNotes _getNotes;
  final ToggleFavorite _toggleFavorite;

  Future<void> loadNotes() async {
    emit(
      state.copyWith(status: NoteListStatus.loading, removeErrorMessage: true),
    );

    try {
      final List<Note> notes = await _getNotes();
      final List<String> availableTags = _collectTags(notes);
      final List<String> selectedTags = state.selectedTags
          .where((String tag) => availableTags.contains(tag))
          .toList(growable: false);

      final NoteListState intermediate = state.copyWith(
        status: NoteListStatus.success,
        notes: notes,
        availableTags: availableTags,
        selectedTags: selectedTags,
        removeErrorMessage: true,
      );

      emit(
        intermediate.copyWith(
          visibleNotes: _applyFilters(intermediate.notes, intermediate),
        ),
      );
    } on NoteException catch (error) {
      emit(
        state.copyWith(
          status: NoteListStatus.failure,
          errorMessage: error.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: NoteListStatus.failure,
          errorMessage: 'Unable to load notes right now.',
        ),
      );
    }
  }

  Future<void> toggleFavorite(String id) async {
    final int index = state.notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      return;
    }

    final List<Note> previous = List<Note>.from(state.notes);
    final bool updatedValue = !state.notes[index].isFavorite;
    final List<Note> optimistic = state.notes
        .map(
          (Note note) =>
              note.id == id ? note.copyWith(isFavorite: updatedValue) : note,
        )
        .toList(growable: false);

    _emitWith(notes: optimistic, removeErrorMessage: true);

    try {
      await _toggleFavorite(id: id, isFavorite: updatedValue);
    } on NoteException catch (error) {
      _emitWith(notes: previous, errorMessage: error.message);
    } catch (_) {
      _emitWith(
        notes: previous,
        errorMessage: 'Unable to update favorite state.',
      );
    }
  }

  void searchChanged(String query) {
    _emitWith(searchQuery: query.trim(), removeErrorMessage: true);
  }

  void toggleFavoritesOnly() {
    _emitWith(
      showFavoritesOnly: !state.showFavoritesOnly,
      removeErrorMessage: true,
    );
  }

  void toggleSharedOnly() {
    _emitWith(showSharedOnly: !state.showSharedOnly, removeErrorMessage: true);
  }

  void toggleTag(String tag) {
    final List<String> updated = List<String>.from(state.selectedTags);
    if (updated.contains(tag)) {
      updated.remove(tag);
    } else {
      updated.add(tag);
    }
    _emitWith(selectedTags: updated, removeErrorMessage: true);
  }

  void changeSortOrder(NoteSort sort) {
    if (sort == state.sortOrder) {
      return;
    }
    _emitWith(sortOrder: sort, removeErrorMessage: true);
  }

  void _emitWith({
    List<Note>? notes,
    String? searchQuery,
    bool? showFavoritesOnly,
    bool? showSharedOnly,
    List<String>? availableTags,
    List<String>? selectedTags,
    NoteSort? sortOrder,
    String? errorMessage,
    bool removeErrorMessage = false,
  }) {
    final NoteListState intermediate = state.copyWith(
      notes: notes,
      searchQuery: searchQuery,
      showFavoritesOnly: showFavoritesOnly,
      showSharedOnly: showSharedOnly,
      availableTags: availableTags,
      selectedTags: selectedTags,
      sortOrder: sortOrder,
      errorMessage: errorMessage,
      removeErrorMessage: removeErrorMessage,
    );

    emit(
      intermediate.copyWith(
        visibleNotes: _applyFilters(intermediate.notes, intermediate),
      ),
    );
  }

  List<Note> _applyFilters(List<Note> notes, NoteListState state) {
    final List<Note> filtered = _filterNotes(
      notes,
      state.searchQuery,
      state.showFavoritesOnly,
      state.showSharedOnly,
      state.selectedTags,
    );
    return _sortNotes(filtered, state.sortOrder);
  }

  List<Note> _filterNotes(
    List<Note> base,
    String query,
    bool favoritesOnly,
    bool sharedOnly,
    List<String> selectedTags,
  ) {
    final String needle = query.trim().toLowerCase();
    final Set<String> requiredTags = selectedTags
        .map((String tag) => tag.toLowerCase())
        .toSet();

    return base
        .where((Note note) {
          if (favoritesOnly && !note.isFavorite) {
            return false;
          }
          if (sharedOnly && !note.isShared) {
            return false;
          }
          if (requiredTags.isNotEmpty) {
            final Set<String> noteTags = note.tags
                .map((String tag) => tag.toLowerCase())
                .toSet();
            if (!requiredTags.every(noteTags.contains)) {
              return false;
            }
          }
          if (needle.isEmpty) {
            return true;
          }
          final String lowerTitle = note.title.toLowerCase();
          final String lowerPreview = note.contentPreview.toLowerCase();
          final String lowerTags = note.tags.join(' ').toLowerCase();
          return lowerTitle.contains(needle) ||
              lowerPreview.contains(needle) ||
              lowerTags.contains(needle);
        })
        .toList(growable: false);
  }

  List<Note> _sortNotes(List<Note> notes, NoteSort sortOrder) {
    final List<Note> sorted = List<Note>.from(notes);
    switch (sortOrder) {
      case NoteSort.updatedDesc:
        sorted.sort((Note a, Note b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case NoteSort.updatedAsc:
        sorted.sort((Note a, Note b) => a.updatedAt.compareTo(b.updatedAt));
        break;
      case NoteSort.titleAsc:
        sorted.sort(
          (Note a, Note b) =>
              a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
    }
    return sorted;
  }

  List<String> _collectTags(List<Note> notes) {
    final Set<String> tags = <String>{};
    for (final Note note in notes) {
      tags.addAll(note.tags);
    }
    final List<String> sorted = tags.toList(growable: false)..sort();
    return sorted;
  }
}
