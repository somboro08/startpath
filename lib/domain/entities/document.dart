import 'package:equatable/equatable.dart';

class DocumentRecipient extends Equatable {
  const DocumentRecipient({required this.name, required this.sentAt, this.note});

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
    this.fileName,
    this.mimeType,
    this.sizeBytes,
    this.checksum,
    this.notes,
  });

  final String id;
  final DateTime createdAt;
  final String label;
  /// Relative path in the app-managed document store (never an external URL).
  final String? contentPath;
  final String? fileName;
  final String? mimeType;
  final int? sizeBytes;
  final String? checksum;
  final String? notes;

  @override
  List<Object?> get props => [
        id, createdAt, label, contentPath, fileName, mimeType,
        sizeBytes, checksum, notes,
      ];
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
    this.projectId,
    this.description = '',
    this.tags = const [],
    this.linkedTaskId,
    this.linkedInitiativeId,
    this.updatedAt,
    this.archivedAt,
  });

  final String id;
  final String? stageId;
  /// Project owning this document; null for unassigned legacy records.
  final String? projectId;
  final String name;
  final String kind;
  final String description;
  final List<String> tags;
  final String? linkedTaskId;
  final String? linkedInitiativeId;
  final DateTime? updatedAt;
  final DateTime? archivedAt;
  final List<DocumentVersion> versions;
  final List<DocumentRecipient> recipients;
  final String createdBy;

  bool get isArchived => archivedAt != null;

  @override
  List<Object?> get props => [
        id, stageId, projectId, name, kind, description, tags,
        linkedTaskId, linkedInitiativeId, updatedAt, archivedAt,
        versions, recipients, createdBy,
      ];
}
