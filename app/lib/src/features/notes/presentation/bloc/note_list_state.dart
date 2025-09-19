part of 'note_list_cubit.dart';

enum NoteListStatus { initial, loading, success, failure }

enum NoteSort { updatedDesc, updatedAsc, titleAsc }

class NoteListState extends Equatable {
  const NoteListState({
    this.status = NoteListStatus.initial,
    this.notes = const <Note>[],
    this.visibleNotes = const <Note>[],
    this.searchQuery = '',
    this.showFavoritesOnly = false,
    this.showSharedOnly = false,
    this.availableTags = const <String>[],
    this.selectedTags = const <String>[],
    this.sortOrder = NoteSort.updatedDesc,
    this.errorMessage,
  });

  final NoteListStatus status;
  final List<Note> notes;
  final List<Note> visibleNotes;
  final String searchQuery;
  final bool showFavoritesOnly;
  final bool showSharedOnly;
  final List<String> availableTags;
  final List<String> selectedTags;
  final NoteSort sortOrder;
  final String? errorMessage;

  NoteListState copyWith({
    NoteListStatus? status,
    List<Note>? notes,
    List<Note>? visibleNotes,
    String? searchQuery,
    bool? showFavoritesOnly,
    bool? showSharedOnly,
    List<String>? availableTags,
    List<String>? selectedTags,
    NoteSort? sortOrder,
    String? errorMessage,
    bool removeErrorMessage = false,
  }) {
    return NoteListState(
      status: status ?? this.status,
      notes: notes ?? this.notes,
      visibleNotes: visibleNotes ?? this.visibleNotes,
      searchQuery: searchQuery ?? this.searchQuery,
      showFavoritesOnly: showFavoritesOnly ?? this.showFavoritesOnly,
      showSharedOnly: showSharedOnly ?? this.showSharedOnly,
      availableTags: availableTags ?? this.availableTags,
      selectedTags: selectedTags ?? this.selectedTags,
      sortOrder: sortOrder ?? this.sortOrder,
      errorMessage: removeErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    notes,
    visibleNotes,
    searchQuery,
    showFavoritesOnly,
    showSharedOnly,
    availableTags,
    selectedTags,
    sortOrder,
    errorMessage,
  ];
}
