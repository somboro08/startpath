import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/domain/entities/task.dart';
import 'package:pilotage/domain/enums/enums.dart';

void main() {
  test('priority and due date are copied and can be cleared', () {
    final due = DateTime(2026, 12, 31);
    const task = Task(
      id: 'task-priority',
      stageId: 'stage-1',
      title: 'Préparer le lancement',
      status: TaskStatus.todo,
      origin: TaskOrigin.created,
    );
    final scheduled = task.copyWith(priority: TaskPriority.urgent, dueDate: due);
    expect(scheduled.priority, TaskPriority.urgent);
    expect(scheduled.dueDate, due);
    final cleared = scheduled.copyWith(clearDueDate: true);
    expect(cleared.dueDate, isNull);
    expect(cleared.priority, TaskPriority.urgent);
  });

  test('copyWith can clear optional note and estimate', () {
    const task = Task(
      id: 'task-optional',
      stageId: 'stage-1',
      title: 'Préparer le lancement',
      note: 'Ancienne note',
      estimateMinutes: 45,
      status: TaskStatus.todo,
      origin: TaskOrigin.created,
    );
    final updated = task.copyWith(clearNote: true, clearEstimate: true);
    expect(updated.note, isNull);
    expect(updated.estimateMinutes, isNull);
  });

  test('copyWith can explicitly clear an assignee', () {
    const task = Task(
      id: 'task-1',
      stageId: 'stage-1',
      assigneeId: 'member-1',
      title: 'Préparer le lancement',
      status: TaskStatus.todo,
      origin: TaskOrigin.created,
    );

    final unassigned = task.copyWith(clearAssignee: true);

    expect(unassigned.assigneeId, isNull);
    expect(unassigned.title, task.title);
    expect(unassigned.stageId, task.stageId);
  });

  test('copyWith keeps assignee unless explicitly cleared or replaced', () {
    const task = Task(
      id: 'task-2',
      stageId: 'stage-1',
      assigneeId: 'member-1',
      title: 'Valider le budget',
      status: TaskStatus.todo,
      origin: TaskOrigin.created,
    );

    expect(task.copyWith().assigneeId, 'member-1');
    expect(task.copyWith(assigneeId: 'member-2').assigneeId, 'member-2');
  });
}
