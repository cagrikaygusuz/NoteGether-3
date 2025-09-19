import 'package:flutter/material.dart';

import 'package:app/src/core/utils/date_formatting.dart';
import 'package:app/src/features/notes/domain/entities/note.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    this.onTap,
    this.onFavoriteToggle,
  });

  final Note note;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteToggle;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 0,
      color: scheme.surface,
      child: ListTile(
        onTap: onTap,
        title: Text(note.title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                note.contentPreview,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 6),
              Text(
                'Updated ${formatMediumDateTime(note.updatedAt)}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              if (note.tags.isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: note.tags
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
            ],
          ),
        ),
        trailing: IconButton(
          onPressed: onFavoriteToggle,
          icon: Icon(
            note.isFavorite ? Icons.star : Icons.star_border,
            color: note.isFavorite ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
