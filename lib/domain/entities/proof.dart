import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class Proof extends Equatable {
  const Proof({
    required this.id,
    required this.taskId,
    required this.kind,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final String taskId;
  final ProofKind kind;
  final String content;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, taskId, kind, content, createdAt];
}
