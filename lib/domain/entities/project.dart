import 'package:equatable/equatable.dart';

class Project extends Equatable {
  const Project({
    required this.id,
    required this.name,
    required this.problem,
    required this.targetAudience,
    required this.currentStageId,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String problem;
  final String targetAudience;
  final String currentStageId;
  final DateTime createdAt;

  Project copyWith({
    String? id,
    String? name,
    String? problem,
    String? targetAudience,
    String? currentStageId,
    DateTime? createdAt,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      problem: problem ?? this.problem,
      targetAudience: targetAudience ?? this.targetAudience,
      currentStageId: currentStageId ?? this.currentStageId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, name, problem, targetAudience, currentStageId, createdAt];
}
