import 'package:flutter_test/flutter_test.dart';

import 'package:app/src/core/errors/exceptions.dart';
import 'package:app/src/features/notes/domain/entities/note.dart';
import 'package:app/src/features/notes/domain/repositories/note_repository.dart';
import 'package:app/src/features/notes/domain/usecases/get_notes.dart';
import 'package:app/src/features/notes/domain/usecases/toggle_favorite.dart';
import 'package:app/src/features/notes/presentation/bloc/note_list_cubit.dart';

void main() {
  late FakeNoteRepository repository;
  late NoteListCubit cubit;

  setUp(() {
    repository = FakeNoteRepository();
    cubit = NoteListCubit(
      getNotes: GetNotes(repository),
      toggleFavorite: ToggleFavorite(repository),
    );
  });

  tearDown(() => cubit.close());

  test('loadNotes populates notes, tags, and visibleNotes', () async {
    await cubit.loadNotes();

    expect(cubit.state.status, NoteListStatus.success);
    expect(cubit.state.notes.length, 3);
    expect(cubit.state.visibleNotes.length, 3);
    expect(cubit.state.availableTags, <String>[
      'personal',
      'planning',
      'research',
    ]);
  });

  test('searchChanged filters notes by query', () async {
    await cubit.loadNotes();

    cubit.searchChanged('research');

    expect(cubit.state.visibleNotes.length, 1);
    expect(
      cubit.state.visibleNotes.first.title,
      contains('Collaboration research'),
    );
  });

  test('toggleFavoritesOnly filters favorites', () async {
    await cubit.loadNotes();

    cubit.toggleFavoritesOnly();

    expect(
      cubit.state.visibleNotes.every((Note note) => note.isFavorite),
      isTrue,
    );
  });

  test('toggleSharedOnly filters shared notes', () async {
    await cubit.loadNotes();

    cubit.toggleSharedOnly();

    expect(
      cubit.state.visibleNotes.every((Note note) => note.isShared),
      isTrue,
    );
  });

  test('toggleTag filters by selected tags', () async {
    await cubit.loadNotes();

    cubit.toggleTag('planning');

    expect(cubit.state.selectedTags, <String>['planning']);
    expect(
      cubit.state.visibleNotes.every(
        (Note note) => note.tags.contains('planning'),
      ),
      isTrue,
    );
  });

  test('changeSortOrder sorts notes', () async {
    await cubit.loadNotes();

    cubit.changeSortOrder(NoteSort.titleAsc);

    expect(cubit.state.sortOrder, NoteSort.titleAsc);
    expect(
      cubit.state.visibleNotes
          .map((Note note) => note.title)
          .toList(growable: false),
      <String>[
        'Collaboration research',
        'Personal log',
        'Sprint planning recap',
      ],
    );
  });

  test('toggleFavorite updates note and reapplies filters', () async {
    await cubit.loadNotes();
    cubit.toggleFavoritesOnly();

    final String noteId = cubit.state.visibleNotes.first.id;
    await cubit.toggleFavorite(noteId);

    expect(cubit.state.visibleNotes, isEmpty);
    expect(repository.allNotes.first.isFavorite, isFalse);
  });
}

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository() {
    _notes.addAll(<Note>[
      Note(
        id: '1',
        title: 'Sprint planning recap',
        content: 'Recap content',
        contentPreview: 'Recap content',
        updatedAt: DateTime(2025, 1, 1, 9),
        isFavorite: true,
        isShared: true,
        tags: const <String>['planning'],
      ),
      Note(
        id: '2',
        title: 'Collaboration research',
        content: 'Research',
        contentPreview: 'Research',
        updatedAt: DateTime(2025, 1, 3, 13),
        isShared: true,
        tags: const <String>['research'],
      ),
      Note(
        id: '3',
        title: 'Personal log',
        content: 'Log entry',
        contentPreview: 'Log entry',
        updatedAt: DateTime(2025, 1, 2, 8),
        tags: const <String>['personal'],
      ),
    ]);
  }

  final List<Note> _notes = <Note>[];

  List<Note> get allNotes => List<Note>.unmodifiable(_notes);

  @override
  Future<Note> createNote({
    required String title,
    required String content,
    List<String> tags = const <String>[],
  }) {
    throw UnimplementedError();
  }

  @override
  Future<List<Note>> fetchNotes() async {
    return List<Note>.unmodifiable(_notes);
  }

  @override
  Future<Note> getNote({required String id}) {
    throw UnimplementedError();
  }

  @override
  Future<void> toggleFavorite({
    required String id,
    required bool isFavorite,
  }) async {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      throw NoteException('Note not found');
    }
    _notes[index] = _notes[index].copyWith(isFavorite: isFavorite);
  }

  @override
  Future<Note> updateNote({
    required String id,
    required String title,
    required String content,
    List<String> tags = const <String>[],
  }) {
    throw UnimplementedError();
  }
}
