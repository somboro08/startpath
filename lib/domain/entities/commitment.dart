import 'package:equatable/equatable.dart';

class Commitment extends Equatable {
  const Commitment({
    required this.id,
    required this.memberId,
    required this.weekStart,
    required this.taskIds,
  });

  final String id;
  final String memberId;
  final DateTime weekStart;
  final List<String> taskIds;

  Commitment copyWith({
    String? id,
    String? memberId,
    DateTime? weekStart,
    List<String>? taskIds,
  }) {
    return Commitment(
      id: id ?? this.id,
      memberId: memberId ?? this.memberId,
      weekStart: weekStart ?? this.weekStart,
      taskIds: taskIds ?? this.taskIds,
    );
  }

  @override
  List<Object?> get props => [id, memberId, weekStart, taskIds];
}
