import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class WorkshopSession extends Equatable {
  const WorkshopSession({
    required this.id,
    required this.projectId,
    required this.kind,
    required this.title,
    required this.summary,
    required this.content,
    required this.createdAt,
    this.linkedTaskId,
  });

  final String id;
  final String projectId;
  final WorkshopKind kind;
  final String title;
  final String summary;
  final Map<String, String> content;
  final DateTime createdAt;
  final String? linkedTaskId;

  @override
  List<Object?> get props => [
        id, projectId, kind, title, summary, content, createdAt, linkedTaskId,
      ];
}
