import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class Stage extends Equatable {
  const Stage({
    required this.id,
    required this.projectId,
    required this.order,
    required this.name,
    required this.objective,
    required this.status,
    this.passCondition = '',
  });

  final String id;
  final String projectId;
  final int order;
  final String name;
  final String objective;
  final StageStatus status;
  final String passCondition;

  Stage copyWith({
    String? id,
    String? projectId,
    int? order,
    String? name,
    String? objective,
    StageStatus? status,
    String? passCondition,
  }) {
    return Stage(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      order: order ?? this.order,
      name: name ?? this.name,
      objective: objective ?? this.objective,
      status: status ?? this.status,
      passCondition: passCondition ?? this.passCondition,
    );
  }

  @override
  List<Object?> get props =>
      [id, projectId, order, name, objective, status, passCondition];
}
