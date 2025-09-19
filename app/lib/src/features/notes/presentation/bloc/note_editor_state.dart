part of 'note_editor_cubit.dart';

enum NoteEditorStatus { initial, loading, ready, saving, success, failure }

class NoteEditorState extends Equatable {
  const NoteEditorState({
    this.status = NoteEditorStatus.initial,
    this.noteId,
    this.title = '',
    this.content = '',
    this.tags = const <String>[],
    this.tagInput = '',
    this.isNewNote = true,
    this.hasPendingChanges = false,
    this.errorMessage,
    this.savedNote,
    this.closeOnSuccess = false,
    this.lastSavedAt,
  });

  final NoteEditorStatus status;
  final String? noteId;
  final String title;
  final String content;
  final List<String> tags;
  final String tagInput;
  final bool isNewNote;
  final bool hasPendingChanges;
  final String? errorMessage;
  final Note? savedNote;
  final bool closeOnSuccess;
  final DateTime? lastSavedAt;

  NoteEditorState copyWith({
    NoteEditorStatus? status,
    String? noteId,
    String? title,
    String? content,
    List<String>? tags,
    String? tagInput,
    bool? isNewNote,
    bool? hasPendingChanges,
    String? errorMessage,
    bool removeErrorMessage = false,
    Note? savedNote,
    bool? closeOnSuccess,
    DateTime? lastSavedAt,
  }) {
    return NoteEditorState(
      status: status ?? this.status,
      noteId: noteId ?? this.noteId,
      title: title ?? this.title,
      content: content ?? this.content,
      tags: tags ?? this.tags,
      tagInput: tagInput ?? this.tagInput,
      isNewNote: isNewNote ?? this.isNewNote,
      hasPendingChanges: hasPendingChanges ?? this.hasPendingChanges,
      errorMessage: removeErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      savedNote: savedNote ?? this.savedNote,
      closeOnSuccess: closeOnSuccess ?? this.closeOnSuccess,
      lastSavedAt: lastSavedAt ?? this.lastSavedAt,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    noteId,
    title,
    content,
    tags,
    tagInput,
    isNewNote,
    hasPendingChanges,
    errorMessage,
    savedNote,
    closeOnSuccess,
    lastSavedAt,
  ];
}
