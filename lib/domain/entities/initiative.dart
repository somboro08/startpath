import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class Initiative extends Equatable {
  const Initiative({
    required this.id,
    required this.stageId,
    required this.kind,
    required this.title,
    required this.status,
    this.date,
    this.why,
    this.how,
    this.expectedBenefit,
    this.outcomeBenefit,
    this.progressImpact,
    this.summary,
  });

  final String id;
  final String stageId;
  final InitiativeKind kind;
  final String title;
  final DateTime? date;
  final String? why;
  final String? how;
  final String? expectedBenefit;
  final InitiativeStatus status;
  final String? outcomeBenefit;
  final String? progressImpact;
  final String? summary;

  Initiative copyWith({
    String? id,
    String? stageId,
    InitiativeKind? kind,
    String? title,
    DateTime? date,
    String? why,
    String? how,
    String? expectedBenefit,
    InitiativeStatus? status,
    String? outcomeBenefit,
    String? progressImpact,
    String? summary,
  }) {
    return Initiative(
      id: id ?? this.id,
      stageId: stageId ?? this.stageId,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      date: date ?? this.date,
      why: why ?? this.why,
      how: how ?? this.how,
      expectedBenefit: expectedBenefit ?? this.expectedBenefit,
      status: status ?? this.status,
      outcomeBenefit: outcomeBenefit ?? this.outcomeBenefit,
      progressImpact: progressImpact ?? this.progressImpact,
      summary: summary ?? this.summary,
    );
  }

  @override
  List<Object?> get props => [
        id,
        stageId,
        kind,
        title,
        date,
        why,
        how,
        expectedBenefit,
        status,
        outcomeBenefit,
        progressImpact,
        summary,
      ];
}
