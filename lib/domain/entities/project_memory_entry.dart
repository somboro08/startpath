import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class ProjectMemoryEntry extends Equatable {
  const ProjectMemoryEntry({
    required this.id,
    required this.projectId,
    required this.kind,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.context,
    this.tags = const [],
    this.relatedEntityType,
    this.relatedEntityId,
  });

  final String id;
  final String projectId;
  final ProjectMemoryKind kind;
  final String title;
  final String content;
  final String? context;
  final List<String> tags;
  final String? relatedEntityType;
  final String? relatedEntityId;
  final DateTime createdAt;
  final DateTime updatedAt;

  ProjectMemoryEntry copyWith({
    String? title,
    String? content,
    String? context,
    List<String>? tags,
    ProjectMemoryKind? kind,
    DateTime? updatedAt,
    String? relatedEntityType,
    String? relatedEntityId,
  }) => ProjectMemoryEntry(
        id: id,
        projectId: projectId,
        kind: kind ?? this.kind,
        title: title ?? this.title,
        content: content ?? this.content,
        context: context ?? this.context,
        tags: tags ?? this.tags,
        relatedEntityType: relatedEntityType ?? this.relatedEntityType,
        relatedEntityId: relatedEntityId ?? this.relatedEntityId,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  List<Object?> get props => [
        id, projectId, kind, title, content, context, tags,
        relatedEntityType, relatedEntityId, createdAt, updatedAt,
      ];
}
