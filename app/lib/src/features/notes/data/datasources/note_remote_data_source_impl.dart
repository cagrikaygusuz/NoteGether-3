import 'package:app/src/core/errors/exceptions.dart';
import 'package:app/src/core/storage/storage_service.dart';
import 'package:app/src/features/notes/data/datasources/note_remote_data_source.dart';
import 'package:app/src/features/notes/data/models/note_model.dart';

class NoteRemoteDataSourceImpl implements NoteRemoteDataSource {
  NoteRemoteDataSourceImpl({required StorageService storage})
    : _storage = storage;

  final StorageService _storage;
  static const String _storageFile = 'notes.json';

  final List<NoteModel> _notes = <NoteModel>[];
  bool _initialized = false;

  @override
  Future<List<NoteModel>> fetchNotes() async {
    await _ensureLoaded();
    return List<NoteModel>.unmodifiable(_notes);
  }

  @override
  Future<NoteModel> getNote({required String id}) async {
    await _ensureLoaded();
    final int index = _notes.indexWhere((NoteModel note) => note.id == id);
    if (index == -1) {
      throw NoteException('Note not found');
    }
    return _notes[index];
  }

  @override
  Future<NoteModel> createNote({
    required String title,
    required String content,
    List<String> tags = const <String>[],
  }) async {
    await _ensureLoaded();
    final NoteModel note = NoteModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.isEmpty ? 'Untitled note' : title,
      content: content,
      contentPreview: _buildPreview(content),
      updatedAt: DateTime.now(),
      tags: tags,
    );
    _notes.insert(0, note);
    await _persist();
    return note;
  }

  @override
  Future<NoteModel> updateNote({
    required String id,
    required String title,
    required String content,
    List<String> tags = const <String>[],
  }) async {
    await _ensureLoaded();
    final int index = _notes.indexWhere((NoteModel note) => note.id == id);
    if (index == -1) {
      throw NoteException('Note not found');
    }

    final NoteModel updated = NoteModel(
      id: id,
      title: title.isEmpty ? 'Untitled note' : title,
      content: content,
      contentPreview: _buildPreview(content),
      updatedAt: DateTime.now(),
      tags: tags,
      isFavorite: _notes[index].isFavorite,
      isShared: _notes[index].isShared,
    );

    _notes
      ..removeAt(index)
      ..insert(0, updated);
    await _persist();
    return updated;
  }

  @override
  Future<void> toggleFavorite({
    required String id,
    required bool isFavorite,
  }) async {
    await _ensureLoaded();
    final int index = _notes.indexWhere((NoteModel note) => note.id == id);
    if (index == -1) {
      throw NoteException('Note not found');
    }

    _notes[index] = NoteModel(
      id: _notes[index].id,
      title: _notes[index].title,
      content: _notes[index].content,
      contentPreview: _notes[index].contentPreview,
      updatedAt: DateTime.now(),
      tags: _notes[index].tags,
      isFavorite: isFavorite,
      isShared: _notes[index].isShared,
    );
    await _persist();
  }

  Future<void> _ensureLoaded() async {
    if (_initialized) {
      return;
    }

    final List<dynamic> rawList = await _storage.readList(_storageFile);
    if (rawList.isEmpty) {
      _seedNotes();
      await _persist();
      _initialized = true;
      return;
    }

    _notes
      ..clear()
      ..addAll(
        rawList.map(
          (dynamic item) =>
              NoteModel.fromJson(Map<String, dynamic>.from(item as Map)),
        ),
      );
    _initialized = true;
  }

  Future<void> _persist() async {
    await _storage.write(
      _storageFile,
      _notes.map((NoteModel note) => note.toJson()).toList(growable: false),
    );
  }

  void _seedNotes() {
    _notes
      ..clear()
      ..addAll(<NoteModel>[
        NoteModel(
          id: '1',
          title: 'Sprint planning recap',
          content:
              'Capture action items, owners, and target dates from the sprint planning sync to keep the team aligned.',
          contentPreview: _buildPreview(
            'Capture action items, owners, and target dates from the sprint planning sync to keep the team aligned.',
          ),
          updatedAt: DateTime.now().subtract(const Duration(minutes: 12)),
          tags: const <String>['planning', 'team'],
          isFavorite: true,
          isShared: true,
        ),
        NoteModel(
          id: '2',
          title: 'Collaboration research',
          content:
              'Summaries of interviews exploring multi-editor latency expectations and desired collaboration cues.',
          contentPreview: _buildPreview(
            'Summaries of interviews exploring multi-editor latency expectations and desired collaboration cues.',
          ),
          updatedAt: DateTime.now().subtract(
            const Duration(hours: 2, minutes: 4),
          ),
          tags: const <String>['research'],
          isShared: true,
        ),
        NoteModel(
          id: '3',
          title: 'Personal daily log',
          content:
              'Wins accomplished today, blockers that need attention, and reminders queued for tomorrow morning.',
          contentPreview: _buildPreview(
            'Wins accomplished today, blockers that need attention, and reminders queued for tomorrow morning.',
          ),
          updatedAt: DateTime.now().subtract(const Duration(days: 1, hours: 3)),
          tags: const <String>['personal'],
        ),
      ]);
  }

  String _buildPreview(String content) {
    const int maxLength = 96;
    if (content.length <= maxLength) {
      return content;
    }
    return '${content.substring(0, maxLength)}...';
  }
}
