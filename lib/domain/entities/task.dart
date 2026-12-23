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
    this.priority = TaskPriority.normal,
    this.dueDate,
    this.dependsOnTaskIds = const [],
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
  final TaskPriority priority;
  final DateTime? dueDate;
  /// Tasks that must be completed before this task can start.
  final List<String> dependsOnTaskIds;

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
    TaskPriority? priority,
    DateTime? dueDate,
    bool clearDueDate = false,
    bool clearWeekStart = false,
    bool clearNote = false,
    bool clearEstimate = false,
    List<String>? dependsOnTaskIds,
  }) {
    return Task(
      id: id ?? this.id,
      stageId: stageId ?? this.stageId,
      initiativeId: initiativeId ?? this.initiativeId,
      assigneeId: clearAssignee ? null : (assigneeId ?? this.assigneeId),
      title: title ?? this.title,
      note: clearNote ? null : (note ?? this.note),
      status: status ?? this.status,
      origin: origin ?? this.origin,
      estimateMinutes: clearEstimate ? null : (estimateMinutes ?? this.estimateMinutes),
      weekStart: clearWeekStart ? null : (weekStart ?? this.weekStart),
      blockedReason:
          clearBlockedReason ? null : (blockedReason ?? this.blockedReason),
      priority: priority ?? this.priority,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      dependsOnTaskIds: dependsOnTaskIds ?? this.dependsOnTaskIds,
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
        priority,
        dueDate,
        dependsOnTaskIds,
      ];
}
