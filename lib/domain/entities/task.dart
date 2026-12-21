import 'package:equatable/equatable.dart';

import '../enums/enums.dart';

class Task extends Equatable {
  const Task({
    required this.id,
    required this.stageId,
    required this.title,
    required this.status,
    required this.origin,
    this.initiativeId,
    this.assigneeId,
    this.note,
    this.estimateMinutes,
    this.weekStart,
    this.blockedReason,
  });

  final String id;
  final String stageId;
  final String? initiativeId;
  final String? assigneeId;
  final String title;
  final String? note;
  final TaskStatus status;
  final TaskOrigin origin;
  final int? estimateMinutes;
  final DateTime? weekStart;
  final String? blockedReason;

  bool get isDone => status == TaskStatus.done;
  bool get isBlocked => status == TaskStatus.blocked;
  bool get isSuggested => origin == TaskOrigin.suggested;

  Task copyWith({
    String? id,
    String? stageId,
    String? initiativeId,
    String? assigneeId,
    String? title,
    String? note,
    TaskStatus? status,
    TaskOrigin? origin,
    int? estimateMinutes,
    DateTime? weekStart,
    String? blockedReason,
    bool clearBlockedReason = false,
    bool clearAssignee = false,
  }) {
    return Task(
      id: id ?? this.id,
      stageId: stageId ?? this.stageId,
      initiativeId: initiativeId ?? this.initiativeId,
      assigneeId: clearAssignee ? null : (assigneeId ?? this.assigneeId),
      title: title ?? this.title,
      note: note ?? this.note,
      status: status ?? this.status,
      origin: origin ?? this.origin,
      estimateMinutes: estimateMinutes ?? this.estimateMinutes,
      weekStart: weekStart ?? this.weekStart,
      blockedReason:
          clearBlockedReason ? null : (blockedReason ?? this.blockedReason),
    );
  }

  @override
  List<Object?> get props => [
        id,
        stageId,
        initiativeId,
        assigneeId,
        title,
        note,
        status,
        origin,
        estimateMinutes,
        weekStart,
        blockedReason,
      ];
}
