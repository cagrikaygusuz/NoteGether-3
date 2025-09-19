import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:app/src/core/config/router/app_router.dart';
import 'package:app/src/features/notes/presentation/bloc/note_list_cubit.dart';
import 'package:app/src/features/notes/presentation/widgets/note_card.dart';

class NotesListScreen extends StatelessWidget {
  const NotesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: <Widget>[
          IconButton(
            onPressed: () => context.read<NoteListCubit>().loadNotes(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: BlocConsumer<NoteListCubit, NoteListState>(
          listenWhen: (NoteListState previous, NoteListState current) =>
              current.errorMessage != null &&
              current.errorMessage != previous.errorMessage &&
              current.status != NoteListStatus.failure,
          listener: (BuildContext context, NoteListState state) {
            final String? message = state.errorMessage;
            if (message != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(message)));
            }
          },
          builder: (BuildContext context, NoteListState state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _NotesSearchBar(
                  query: state.searchQuery,
                  onChanged: context.read<NoteListCubit>().searchChanged,
                  onClear: () =>
                      context.read<NoteListCubit>().searchChanged(''),
                ),
                const SizedBox(height: 12),
                _NotesFilterBar(state: state),
                const SizedBox(height: 16),
                Expanded(child: _NotesListContent(state: state)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final NoteListCubit cubit = context.read<NoteListCubit>();
          final bool? didCreate =
              await context.pushNamed(AppRoute.noteEditor.name) as bool?;
          if (didCreate == true) {
            await cubit.loadNotes();
            if (!context.mounted) return;
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Note saved')));
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
    );
  }
}

class _NotesFilterBar extends StatelessWidget {
  const _NotesFilterBar({required this.state});

  final NoteListState state;

  @override
  Widget build(BuildContext context) {
    final NoteListCubit cubit = context.read<NoteListCubit>();
    final List<Widget> chips = <Widget>[
      FilterChip(
        label: const Text('Favorites'),
        selected: state.showFavoritesOnly,
        onSelected: (_) => cubit.toggleFavoritesOnly(),
      ),
      FilterChip(
        label: const Text('Shared'),
        selected: state.showSharedOnly,
        onSelected: (_) => cubit.toggleSharedOnly(),
      ),
      ...state.availableTags.map(
        (String tag) => FilterChip(
          label: Text('#$tag'),
          selected: state.selectedTags.contains(tag),
          onSelected: (_) => cubit.toggleTag(tag),
        ),
      ),
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(child: Wrap(spacing: 8, runSpacing: 8, children: chips)),
        const SizedBox(width: 8),
        PopupMenuButton<NoteSort>(
          initialValue: state.sortOrder,
          tooltip: 'Sort notes',
          onSelected: cubit.changeSortOrder,
          itemBuilder: (BuildContext context) => NoteSort.values
              .map(
                (NoteSort sort) => PopupMenuItem<NoteSort>(
                  value: sort,
                  child: Text(_readableSort(sort)),
                ),
              )
              .toList(growable: false),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.sort),
              const SizedBox(width: 4),
              Text(_readableSort(state.sortOrder)),
            ],
          ),
        ),
      ],
    );
  }

  String _readableSort(NoteSort sort) {
    switch (sort) {
      case NoteSort.updatedDesc:
        return 'Newest';
      case NoteSort.updatedAsc:
        return 'Oldest';
      case NoteSort.titleAsc:
        return 'Title A-Z';
    }
  }
}

class _NotesListContent extends StatelessWidget {
  const _NotesListContent({required this.state});

  final NoteListState state;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case NoteListStatus.initial:
      case NoteListStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case NoteListStatus.failure:
        return _FailureView(message: state.errorMessage);
      case NoteListStatus.success:
        if (state.visibleNotes.isEmpty) {
          return const _EmptySearchState();
        }
        return ListView.builder(
          itemCount: state.visibleNotes.length,
          itemBuilder: (BuildContext context, int index) {
            final note = state.visibleNotes[index];
            return NoteCard(
              note: note,
              onTap: () async {
                final NoteListCubit cubit = context.read<NoteListCubit>();
                final bool? didChange =
                    await context.pushNamed(
                          AppRoute.noteEditor.name,
                          extra: note.id,
                        )
                        as bool?;
                if (didChange == true) {
                  await cubit.loadNotes();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notes updated')),
                  );
                }
              },
              onFavoriteToggle: () =>
                  context.read<NoteListCubit>().toggleFavorite(note.id),
            );
          },
        );
    }
  }
}

class _NotesSearchBar extends StatefulWidget {
  const _NotesSearchBar({
    required this.query,
    required this.onChanged,
    required this.onClear,
  });

  final String query;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  State<_NotesSearchBar> createState() => _NotesSearchBarState();
}

class _NotesSearchBarState extends State<_NotesSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
  }

  @override
  void didUpdateWidget(_NotesSearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query && widget.query != _controller.text) {
      _controller
        ..text = widget.query
        ..selection = TextSelection.collapsed(offset: widget.query.length);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: (String value) {
        setState(() {});
        widget.onChanged(value);
      },
      decoration: InputDecoration(
        labelText: 'Search notes',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _controller
                    ..clear()
                    ..selection = const TextSelection.collapsed(offset: 0);
                  setState(() {});
                  widget.onClear();
                },
                icon: const Icon(Icons.clear),
              ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const <Widget>[
          Icon(Icons.note_alt_outlined, size: 48),
          SizedBox(height: 16),
          Text('Create your first note to get started.'),
        ],
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const <Widget>[
          Icon(Icons.search_off, size: 48),
          SizedBox(height: 16),
          Text('No notes match your filters yet.'),
        ],
      ),
    );
  }
}

class _FailureView extends StatelessWidget {
  const _FailureView({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(message ?? 'Unable to load notes. Try again.'),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: context.read<NoteListCubit>().loadNotes,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
