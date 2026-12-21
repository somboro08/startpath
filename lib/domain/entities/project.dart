import 'package:equatable/equatable.dart';

class Project extends Equatable {
  const Project({
    required this.id,
    required this.name,
    required this.problem,
    required this.targetAudience,
    required this.currentStageId,
    required this.createdAt,
    this.pactRolesAndShares = '',
    this.pactDecisionRules = 'consensus',
    this.pactDepartureRules = '',
    this.pactReviewed = false,
  });

  final String id;
  final String name;
  final String problem;
  final String targetAudience;
  final String currentStageId;
  final DateTime createdAt;
  final String pactRolesAndShares;
  final String pactDecisionRules;
  final String pactDepartureRules;
  final bool pactReviewed;

  Project copyWith({
    String? id,
    String? name,
    String? problem,
    String? targetAudience,
    String? currentStageId,
    DateTime? createdAt,
    String? pactRolesAndShares,
    String? pactDecisionRules,
    String? pactDepartureRules,
    bool? pactReviewed,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      problem: problem ?? this.problem,
      targetAudience: targetAudience ?? this.targetAudience,
      currentStageId: currentStageId ?? this.currentStageId,
      createdAt: createdAt ?? this.createdAt,
      pactRolesAndShares: pactRolesAndShares ?? this.pactRolesAndShares,
      pactDecisionRules: pactDecisionRules ?? this.pactDecisionRules,
      pactDepartureRules: pactDepartureRules ?? this.pactDepartureRules,
      pactReviewed: pactReviewed ?? this.pactReviewed,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, problem, targetAudience, currentStageId, createdAt,
        pactRolesAndShares, pactDecisionRules, pactDepartureRules, pactReviewed];
}
