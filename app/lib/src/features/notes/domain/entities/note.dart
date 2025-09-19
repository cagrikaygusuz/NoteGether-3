import 'package:equatable/equatable.dart';

class Note extends Equatable {
  const Note({
    required this.id,
    required this.title,
    required this.content,
    required this.contentPreview,
    required this.updatedAt,
    this.tags = const <String>[],
    this.isFavorite = false,
    this.isShared = false,
  });

  final String id;
  final String title;
  final String content;
  final String contentPreview;
  final DateTime updatedAt;
  final List<String> tags;
  final bool isFavorite;
  final bool isShared;

  Note copyWith({
    String? id,
    String? title,
    String? content,
    String? contentPreview,
    DateTime? updatedAt,
    List<String>? tags,
    bool? isFavorite,
    bool? isShared,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      contentPreview: contentPreview ?? this.contentPreview,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
      isFavorite: isFavorite ?? this.isFavorite,
      isShared: isShared ?? this.isShared,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    id,
    title,
    content,
    contentPreview,
    updatedAt,
    tags,
    isFavorite,
    isShared,
  ];
}
