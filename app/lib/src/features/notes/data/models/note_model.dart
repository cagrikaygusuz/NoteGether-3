import 'package:app/src/features/notes/domain/entities/note.dart';

class NoteModel extends Note {
  const NoteModel({
    required super.id,
    required super.title,
    required super.content,
    required super.contentPreview,
    required super.updatedAt,
    super.tags,
    super.isFavorite,
    super.isShared,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] as String,
      title: json['title'] as String,
      content: json['content'] as String? ?? '',
      contentPreview: json['contentPreview'] as String? ?? '',
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      tags:
          (json['tags'] as List<dynamic>?)
              ?.map((dynamic item) => item as String)
              .toList(growable: false) ??
          const <String>[],
      isFavorite: json['isFavorite'] as bool? ?? false,
      isShared: json['isShared'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'content': content,
      'contentPreview': contentPreview,
      'updatedAt': updatedAt.toIso8601String(),
      'tags': tags,
      'isFavorite': isFavorite,
      'isShared': isShared,
    };
  }
}
