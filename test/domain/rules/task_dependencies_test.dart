import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/domain/entities/task.dart';
import 'package:pilotage/domain/enums/enums.dart';
import 'package:pilotage/domain/rules/business_rules.dart';

Task task(String id, {List<String> dependencies = const []}) => Task(
  id: id,
  stageId: 'stage',
  title: id,
  status: TaskStatus.todo,
  origin: TaskOrigin.created,
  dependsOnTaskIds: dependencies,
);

void main() {
  group('task dependency graph', () {
    test('accepts a valid prerequisite chain', () {
      final tasks = [task('a'), task('b', dependencies: ['a'])];
      expect(
        wouldCreateTaskDependencyCycle(
          tasks: tasks,
          taskId: 'c',
          dependsOnTaskIds: ['b'],
        ),
        isFalse,
      );
    });

    test('rejects direct and transitive cycles', () {
      final tasks = [
        task('a', dependencies: ['b']),
        task('b', dependencies: ['c']),
        task('c'),
      ];
      expect(
        wouldCreateTaskDependencyCycle(
          tasks: tasks,
          taskId: 'c',
          dependsOnTaskIds: ['a'],
        ),
        isTrue,
      );
      expect(
        wouldCreateTaskDependencyCycle(
          tasks: tasks,
          taskId: 'c',
          dependsOnTaskIds: ['c'],
        ),
        isTrue,
      );
    });
  });
}
