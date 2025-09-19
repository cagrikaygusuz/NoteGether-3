import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/src/core/errors/exceptions.dart';
import 'package:app/src/features/notes/domain/entities/note.dart';
import 'package:app/src/features/notes/domain/repositories/note_repository.dart';
import 'package:app/src/features/notes/domain/usecases/create_note.dart';
import 'package:app/src/features/notes/domain/usecases/get_note.dart';
import 'package:app/src/features/notes/domain/usecases/update_note.dart';
import 'package:app/src/features/notes/presentation/bloc/note_editor_cubit.dart';

void main() {
  late FakeNoteRepository repository;
  late NoteEditorCubit cubit;

  setUp(() {
    repository = FakeNoteRepository();
    cubit = NoteEditorCubit(
      getNote: GetNote(repository),
      createNote: CreateNote(repository),
      updateNote: UpdateNote(repository),
    );
  });

  tearDown(() => cubit.close());

  test('initialize with null noteId prepares new note state', () async {
    await cubit.initialize();

    expect(cubit.state.status, NoteEditorStatus.ready);
    expect(cubit.state.isNewNote, isTrue);
    expect(cubit.state.title, isEmpty);
    expect(cubit.state.content, isEmpty);
    expect(cubit.state.tags, isEmpty);
  });

  test('initialize with existing note loads data', () async {
    final Note seeded = await repository.createNote(
      title: 'Existing note',
      content: 'Some body',
      tags: <String>['existing'],
    );

    await cubit.initialize(noteId: seeded.id);

    expect(cubit.state.status, NoteEditorStatus.ready);
    expect(cubit.state.isNewNote, isFalse);
    expect(cubit.state.title, 'Existing note');
    expect(cubit.state.content, 'Some body');
    expect(cubit.state.tags, <String>['existing']);
  });

  test('tagInputChanged normalizes and deduplicates tags', () {
    cubit.tagInputChanged('project, planning, project');

    expect(cubit.state.tags, <String>['project', 'planning']);
    expect(cubit.state.tagInput, 'project, planning, project');
    expect(cubit.state.hasPendingChanges, isTrue);
  });

  test('save creates a new note and emits success', () async {
    await cubit.initialize();
    cubit.titleChanged('Meeting notes');
    cubit.contentChanged('Discussed roadmap items.');
    cubit.tagInputChanged('meeting, planning');

    await cubit.save();

    expect(cubit.state.status, NoteEditorStatus.success);
    expect(cubit.state.savedNote, isNotNull);
    expect(cubit.state.savedNote?.title, 'Meeting notes');
    expect(cubit.state.tags, <String>['meeting', 'planning']);
    expect(repository.notes.length, 1);
    expect(repository.notes.first.tags, <String>['meeting', 'planning']);
    expect(cubit.state.lastSavedAt, isNotNull);
  });

  test('save update propagates note changes', () async {
    final Note seeded = await repository.createNote(
      title: 'Original',
      content: 'Initial content',
      tags: <String>['initial'],
    );

    await cubit.initialize(noteId: seeded.id);
    cubit.titleChanged('Original updated');
    cubit.contentChanged('Updated content');
    cubit.tagInputChanged('updated, planning');

    await cubit.save();

    expect(cubit.state.status, NoteEditorStatus.success);
    expect(cubit.state.savedNote?.content, 'Updated content');
    expect(repository.notes.first.content, 'Updated content');
    expect(repository.notes.first.tags, <String>['updated', 'planning']);
  });

  test('autosave triggers after inactivity', () {
    fakeAsync((async) {
      cubit.initialize();
      async.flushMicrotasks();

      cubit.contentChanged('Auto content');

      async.elapse(const Duration(seconds: 3));
      async.flushMicrotasks();

      expect(cubit.state.status, NoteEditorStatus.success);
      expect(repository.notes.length, 1);
    });
  });
}

class FakeNoteRepository implements NoteRepository {
  FakeNoteRepository();

  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  @override
  Future<Note> createNote({
    required String title,
    required String content,
    List<String> tags = const <String>[],
  }) async {
    final Note note = Note(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.isEmpty ? 'Untitled note' : title,
      content: content,
      contentPreview: _preview(content),
      updatedAt: DateTime.now(),
      tags: tags,
    );
    _notes.insert(0, note);
    return note;
  }

  @override
  Future<List<Note>> fetchNotes() async {
    return List<Note>.unmodifiable(_notes);
  }

  @override
  Future<Note> getNote({required String id}) async {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      throw NoteException('Note not found');
    }
    return _notes[index];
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
  }) async {
    final int index = _notes.indexWhere((Note note) => note.id == id);
    if (index == -1) {
      throw NoteException('Note not found');
    }
    final Note updated = _notes[index].copyWith(
      title: title.isEmpty ? 'Untitled note' : title,
      content: content,
      contentPreview: _preview(content),
      updatedAt: DateTime.now(),
      tags: tags,
    );
    _notes
      ..removeAt(index)
      ..insert(0, updated);
    return updated;
  }

  String _preview(String content) {
    if (content.length <= 96) {
      return content;
    }
    return '${content.substring(0, 96)}...';
  }
}
