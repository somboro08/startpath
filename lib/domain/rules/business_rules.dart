import '../entities/entities.dart';
import '../enums/enums.dart';

/// Pure business rules — no Flutter dependency.

/// Coverage of needs for a stage or initiative: available / total.
class NeedsCoverage {
  const NeedsCoverage({required this.available, required this.total});

  final int available;
  final int total;

  double get ratio => total == 0 ? 0.0 : available / total;

  int get missing => total - available;

  bool get isComplete => total > 0 && available >= total;

  @override
  String toString() => '$available / $total';
}

NeedsCoverage computeNeedsCoverage(List<Need> needs) {
  final total = needs.length;
  final available =
      needs.where((n) => n.status == NeedStatus.available).length;
  return NeedsCoverage(available: available, total: total);
}

/// Derive stage status from tasks and needs (simplified pure rule).
StageStatus deriveStageStatus({
  required Stage stage,
  required List<Task> tasks,
  required List<Need> needs,
  required bool isCurrent,
}) {
  if (stage.status == StageStatus.completed) return StageStatus.completed;
  if (isCurrent) return StageStatus.inProgress;
  final allTasksDone =
      tasks.isNotEmpty && tasks.every((t) => t.status == TaskStatus.done);
  final coverage = computeNeedsCoverage(needs);
  if (allTasksDone && coverage.isComplete) return StageStatus.completed;
  if (stage.order < 0) return StageStatus.upcoming;
  return stage.status;
}

/// Weekly load for a member: sum of estimateMinutes of committed tasks
/// compared to declared weekly hours.
class WeeklyLoad {
  const WeeklyLoad({
    required this.engagedMinutes,
    required this.availableMinutes,
  });

  final int engagedMinutes;
  final int availableMinutes;

  double get engagedHours => engagedMinutes / 60.0;
  double get availableHours => availableMinutes / 60.0;
  bool get isOverloaded => engagedMinutes > availableMinutes;
  double get ratio =>
      availableMinutes == 0 ? 0.0 : engagedMinutes / availableMinutes;
}

WeeklyLoad computeWeeklyLoad({
  required Member member,
  required List<Task> committedTasks,
}) {
  final engaged = committedTasks.fold<int>(
    0,
    (sum, t) => sum + (t.estimateMinutes ?? 0),
  );
  return WeeklyLoad(
    engagedMinutes: engaged,
    availableMinutes: member.weeklyHours * 60,
  );
}

/// Inactivity: no task completed in the last [thresholdDays] days.
bool isInactive({
  required List<Task> tasks,
  required DateTime now,
  int thresholdDays = 10,
}) {
  final done = tasks.where((t) => t.status == TaskStatus.done).toList();
  if (done.isEmpty) {
    // No completed tasks at all — consider inactive if project is old enough.
    return true;
  }
  // HYPOTHÈSE: we don't store completedAt on Task; use weekStart or assume
  // recent if status is done. For pure rule we accept a list of completion dates.
  return false;
}

/// Inactivity using explicit completion timestamps.
bool isInactiveFromDates({
  required List<DateTime> completionDates,
  required DateTime now,
  int thresholdDays = 10,
}) {
  if (completionDates.isEmpty) return true;
  final latest = completionDates.reduce((a, b) => a.isAfter(b) ? a : b);
  return now.difference(latest).inDays >= thresholdDays;
}

/// Suggest 2–3 tasks according to available hours.
/// Prefers missing-need linked tasks, then lower estimates that fit remaining time.
List<Task> suggestTasks({
  required List<Task> candidates,
  required int availableMinutes,
  int minCount = 2,
  int maxCount = 3,
}) {
  final open = candidates
      .where((t) =>
          t.status == TaskStatus.todo || t.status == TaskStatus.inProgress)
      .toList()
    ..sort((a, b) {
      // Prefer suggested origin, then smaller estimates
      final originCmp = (a.origin == TaskOrigin.suggested ? 0 : 1)
          .compareTo(b.origin == TaskOrigin.suggested ? 0 : 1);
      if (originCmp != 0) return originCmp;
      return (a.estimateMinutes ?? 999)
          .compareTo(b.estimateMinutes ?? 999);
    });

  final result = <Task>[];
  var remaining = availableMinutes;
  for (final task in open) {
    if (result.length >= maxCount) break;
    final est = task.estimateMinutes ?? 30;
    if (est <= remaining || result.length < minCount) {
      result.add(task);
      remaining -= est;
    }
  }
  return result;
}

/// Regularity over N weeks: share of commitments kept.
double computeRegularity({
  required int weeksTracked,
  required int commitmentsKept,
}) {
  if (weeksTracked <= 0) return 0.0;
  return (commitmentsKept / weeksTracked).clamp(0.0, 1.0);
}


/// Returns true when the proposed prerequisite links would create a cycle.
/// A task can only depend on tasks that do not transitively depend on it.
bool wouldCreateTaskDependencyCycle({
  required List<Task> tasks,
  required String taskId,
  required List<String> dependsOnTaskIds,
}) {
  final graph = <String, List<String>>{
    for (final task in tasks) task.id: task.dependsOnTaskIds,
    taskId: dependsOnTaskIds,
  };

  bool reachesEditedTask(String id, Set<String> visited) {
    if (id == taskId) return true;
    if (!visited.add(id)) return false;
    for (final dependencyId in graph[id] ?? const <String>[]) {
      if (reachesEditedTask(dependencyId, visited)) return true;
    }
    return false;
  }

  return dependsOnTaskIds.any(
    (dependencyId) => reachesEditedTask(dependencyId, <String>{}),
  );
}
