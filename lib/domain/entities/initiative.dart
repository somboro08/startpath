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
    this.objective,
    this.targetValue,
    this.actualValue,
    this.metricUnit,
    this.priorityScore = 3,
    this.strategicFitScore = 3,
    this.effortScore = 3,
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
  final String? objective;
  final double? targetValue;
  final double? actualValue;
  final String? metricUnit;
  final int priorityScore;
  final int strategicFitScore;
  final int effortScore;

  /// Weighted score on 5: impact and strategic fit matter more than effort.
  double get evaluationScore =>
      (priorityScore * 2 + strategicFitScore * 2 + (6 - effortScore)) / 5;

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
    String? objective,
    double? targetValue,
    double? actualValue,
    String? metricUnit,
    int? priorityScore,
    int? strategicFitScore,
    int? effortScore,
    bool clearActualValue = false,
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
      objective: objective ?? this.objective,
      targetValue: targetValue ?? this.targetValue,
      actualValue: clearActualValue ? null : (actualValue ?? this.actualValue),
      metricUnit: metricUnit ?? this.metricUnit,
      priorityScore: priorityScore ?? this.priorityScore,
      strategicFitScore: strategicFitScore ?? this.strategicFitScore,
      effortScore: effortScore ?? this.effortScore,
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
        objective,
        targetValue,
        actualValue,
        metricUnit,
        priorityScore,
        strategicFitScore,
        effortScore,
      ];
}
