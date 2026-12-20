import 'package:equatable/equatable.dart';

class DocumentRecipient extends Equatable {
  const DocumentRecipient({
    required this.name,
    required this.sentAt,
    this.note,
  });

  final String name;
  final DateTime sentAt;
  final String? note;

  @override
  List<Object?> get props => [name, sentAt, note];
}

class DocumentVersion extends Equatable {
  const DocumentVersion({
    required this.id,
    required this.createdAt,
    required this.label,
    this.contentPath,
  });

  final String id;
  final DateTime createdAt;
  final String label;
  final String? contentPath;

  @override
  List<Object?> get props => [id, createdAt, label, contentPath];
}

class Document extends Equatable {
  const Document({
    required this.id,
    required this.name,
    required this.kind,
    required this.versions,
    required this.recipients,
    required this.createdBy,
    this.stageId,
  });

  final String id;
  final String? stageId;
  final String name;
  final String kind;
  final List<DocumentVersion> versions;
  final List<DocumentRecipient> recipients;
  final String createdBy;

  @override
  List<Object?> get props =>
      [id, stageId, name, kind, versions, recipients, createdBy];
}
