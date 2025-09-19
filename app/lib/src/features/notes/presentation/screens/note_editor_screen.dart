import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:app/src/features/notes/presentation/bloc/note_editor_cubit.dart';

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.noteId});

  final String? noteId;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final TextEditingController _tagsController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
    _tagsController = TextEditingController();
    context.read<NoteEditorCubit>().initialize(noteId: widget.noteId);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteEditorCubit, NoteEditorState>(
      listenWhen: (NoteEditorState previous, NoteEditorState current) =>
          previous.status != current.status ||
          previous.title != current.title ||
          previous.content != current.content ||
          previous.tagInput != current.tagInput ||
          previous.errorMessage != current.errorMessage,
      listener: (BuildContext context, NoteEditorState state) {
        if (state.status == NoteEditorStatus.ready ||
            state.status == NoteEditorStatus.success) {
          if (_titleController.text != state.title) {
            _titleController
              ..text = state.title
              ..selection = TextSelection.collapsed(offset: state.title.length);
          }
          if (_contentController.text != state.content) {
            _contentController
              ..text = state.content
              ..selection = TextSelection.collapsed(
                offset: state.content.length,
              );
          }
          if (_tagsController.text != state.tagInput) {
            _tagsController
              ..text = state.tagInput
              ..selection = TextSelection.collapsed(
                offset: state.tagInput.length,
              );
          }
        }

        if (state.status == NoteEditorStatus.failure &&
            state.errorMessage != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        }

        if (state.status == NoteEditorStatus.success && state.closeOnSuccess) {
          if (mounted && Navigator.of(context).canPop()) {
            Navigator.of(context).pop(true);
          }
        }
      },
      builder: (BuildContext context, NoteEditorState state) {
        final ThemeData theme = Theme.of(context);
        final bool isLoading = state.status == NoteEditorStatus.loading;
        final bool isSaving = state.status == NoteEditorStatus.saving;

        return Scaffold(
          appBar: AppBar(
            title: Text(state.isNewNote ? 'New note' : 'Edit note'),
            actions: <Widget>[
              TextButton(
                onPressed: isSaving || isLoading
                    ? null
                    : () => context.read<NoteEditorCubit>().save(
                        closeEditor: true,
                      ),
                child: isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save'),
              ),
            ],
          ),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      TextField(
                        controller: _titleController,
                        textInputAction: TextInputAction.next,
                        style: theme.textTheme.headlineSmall,
                        decoration: const InputDecoration(
                          hintText: 'Untitled note',
                          border: InputBorder.none,
                        ),
                        onChanged: context.read<NoteEditorCubit>().titleChanged,
                      ),
                      const Divider(),
                      Expanded(
                        child: TextField(
                          controller: _contentController,
                          maxLines: null,
                          expands: true,
                          decoration: const InputDecoration(
                            hintText:
                                'Start typing, paste meeting notes, or add a checklist...',
                            border: InputBorder.none,
                          ),
                          onChanged: context
                              .read<NoteEditorCubit>()
                              .contentChanged,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _tagsController,
                        onChanged: context
                            .read<NoteEditorCubit>()
                            .tagInputChanged,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.label_outline),
                          labelText: 'Tags (comma separated)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      if (state.tags.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: state.tags
                              .map(
                                (String tag) => Chip(
                                  label: Text('#$tag'),
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              )
                              .toList(growable: false),
                        ),
                      ],
                      const SizedBox(height: 12),
                      _EditorStatusText(state: state),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class _EditorStatusText extends StatelessWidget {
  const _EditorStatusText({required this.state});

  final NoteEditorState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    String message;
    Color? color;

    if (state.status == NoteEditorStatus.saving) {
      message = 'Saving changes...';
      color = theme.colorScheme.primary;
    } else if (state.hasPendingChanges) {
      message = 'Unsaved changes';
      color = theme.colorScheme.secondary;
    } else if (state.lastSavedAt != null) {
      final DateFormat formatter = DateFormat('MMM d, h:mm a');
      message = 'Saved ${formatter.format(state.lastSavedAt!.toLocal())}';
      color = theme.colorScheme.onSurfaceVariant;
    } else if (state.isNewNote) {
      message = 'Fill in the details and tap save to create your note';
      color = theme.colorScheme.onSurfaceVariant;
    } else {
      message = 'All changes saved';
      color = theme.colorScheme.onSurfaceVariant;
    }

    return Text(
      message,
      textAlign: TextAlign.right,
      style: theme.textTheme.bodySmall?.copyWith(color: color),
    );
  }
}
