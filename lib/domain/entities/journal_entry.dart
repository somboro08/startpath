import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class JournalEntry extends Equatable {
  const JournalEntry({
    required this.id,
    required this.kind,
    required this.title,
    required this.summary,
    required this.occurredAt,
    this.projectId,
    this.linkedEntityType,
    this.linkedEntityId,
  });

  final String id;
  final JournalKind kind;
  final String title;
  final String summary;
  /// Owning project; null is retained only for legacy unassigned entries.
  final String? projectId;
  final String? linkedEntityType;
  final String? linkedEntityId;
  final DateTime occurredAt;

  @override
  List<Object?> get props =>
      [id, kind, title, summary, projectId, linkedEntityType, linkedEntityId, occurredAt];
}
