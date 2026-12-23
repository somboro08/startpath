import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class Transaction extends Equatable {
  const Transaction({
    required this.id,
    required this.kind,
    required this.amountMinor,
    required this.currency,
    required this.occurredAt,
    this.stageId,
    this.memberId,
    this.projectId,
    this.note,
  });

  final String id;
  final TransactionKind kind;
  /// Amount in minor units (e.g. cents / centimes).
  final int amountMinor;
  final String currency;
  final String? stageId;
  final String? memberId;
  /// Owning project. Null is reserved for legacy records that cannot be
  /// safely attributed during migration.
  final String? projectId;
  final String? note;
  final DateTime occurredAt;

  @override
  List<Object?> get props =>
      [id, kind, amountMinor, currency, stageId, memberId, projectId, note, occurredAt];
}

class Pact extends Equatable {
  const Pact({
    required this.id,
    required this.rolesAndShares,
    required this.decisionRules,
    required this.departureRules,
    required this.signedBy,
  });

  final String id;
  final String rolesAndShares;
  final String decisionRules;
  final String departureRules;
  final List<String> signedBy;

  @override
  List<Object?> get props =>
      [id, rolesAndShares, decisionRules, departureRules, signedBy];
}

class Dossier extends Equatable {
  const Dossier({
    required this.id,
    required this.kind,
    required this.targetName,
    required this.deadline,
    required this.sections,
    required this.sourceEntries,
    this.projectId,
  });

  final String id;
  /// Project owning this application dossier; null for legacy records.
  final String? projectId;
  final DossierKind kind;
  final String targetName;
  final DateTime deadline;
  final Map<String, String> sections;
  final List<String> sourceEntries;

  @override
  List<Object?> get props =>
      [id, projectId, kind, targetName, deadline, sections, sourceEntries];
}
