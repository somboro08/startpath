import 'package:flutter_test/flutter_test.dart';
import 'package:pilotage/domain/entities/entities.dart';
import 'package:pilotage/domain/enums/enums.dart';
import 'package:pilotage/domain/rules/business_rules.dart';

void main() {
  group('computeNeedsCoverage', () {
    test('empty needs', () {
      final c = computeNeedsCoverage([]);
      expect(c.total, 0);
      expect(c.available, 0);
      expect(c.ratio, 0.0);
      expect(c.isComplete, false);
    });

    test('partial coverage', () {
      final needs = [
        const Need(
          id: '1',
          parentType: NeedParentType.stage,
          parentId: 's1',
          category: NeedCategory.contact,
          label: 'A',
          status: NeedStatus.available,
        ),
        const Need(
          id: '2',
          parentType: NeedParentType.stage,
          parentId: 's1',
          category: NeedCategory.money,
          label: 'B',
          status: NeedStatus.missing,
        ),
        const Need(
          id: '3',
          parentType: NeedParentType.stage,
          parentId: 's1',
          category: NeedCategory.document,
          label: 'C',
          status: NeedStatus.available,
        ),
      ];
      final c = computeNeedsCoverage(needs);
      expect(c.available, 2);
      expect(c.total, 3);
      expect(c.missing, 1);
      expect(c.isComplete, false);
    });

    test('full coverage', () {
      final needs = [
        const Need(
          id: '1',
          parentType: NeedParentType.stage,
          parentId: 's1',
          category: NeedCategory.other,
          label: 'A',
          status: NeedStatus.available,
        ),
      ];
      expect(computeNeedsCoverage(needs).isComplete, true);
    });
  });

  group('computeWeeklyLoad', () {
    test('under capacity', () {
      const member = Member(
        id: 'm1',
        projectId: 'p1',
        name: 'Léa',
        email: 'lea@test.com',
        role: 'produit',
        weeklyHours: 8,
      );
      final tasks = [
        const Task(
          id: 't1',
          stageId: 's1',
          title: 'A',
          status: TaskStatus.todo,
          origin: TaskOrigin.created,
          estimateMinutes: 120,
        ),
        const Task(
          id: 't2',
          stageId: 's1',
          title: 'B',
          status: TaskStatus.todo,
          origin: TaskOrigin.created,
          estimateMinutes: 60,
        ),
      ];
      final load = computeWeeklyLoad(member: member, committedTasks: tasks);
      expect(load.engagedMinutes, 180);
      expect(load.availableMinutes, 480);
      expect(load.isOverloaded, false);
    });

    test('overloaded', () {
      const member = Member(
        id: 'm1',
        projectId: 'p1',
        name: 'Sam',
        email: 'sam@test.com',
        role: 'tech',
        weeklyHours: 3,
      );
      final tasks = [
        const Task(
          id: 't1',
          stageId: 's1',
          title: 'Big',
          status: TaskStatus.todo,
          origin: TaskOrigin.created,
          estimateMinutes: 240,
        ),
      ];
      final load = computeWeeklyLoad(member: member, committedTasks: tasks);
      expect(load.isOverloaded, true);
    });
  });

  group('isInactiveFromDates', () {
    final now = DateTime(2026, 12, 19);

    test('no completions → inactive', () {
      expect(
        isInactiveFromDates(completionDates: [], now: now),
        true,
      );
    });

    test('recent completion → active', () {
      expect(
        isInactiveFromDates(
          completionDates: [now.subtract(const Duration(days: 3))],
          now: now,
        ),
        false,
      );
    });

    test('old completion → inactive', () {
      expect(
        isInactiveFromDates(
          completionDates: [now.subtract(const Duration(days: 12))],
          now: now,
          thresholdDays: 10,
        ),
        true,
      );
    });
  });

  group('suggestTasks', () {
    test('picks 2–3 fitting available minutes', () {
      final candidates = [
        const Task(
          id: 't1',
          stageId: 's1',
          title: 'Small suggested',
          status: TaskStatus.todo,
          origin: TaskOrigin.suggested,
          estimateMinutes: 30,
        ),
        const Task(
          id: 't2',
          stageId: 's1',
          title: 'Medium',
          status: TaskStatus.todo,
          origin: TaskOrigin.created,
          estimateMinutes: 60,
        ),
        const Task(
          id: 't3',
          stageId: 's1',
          title: 'Large',
          status: TaskStatus.todo,
          origin: TaskOrigin.created,
          estimateMinutes: 180,
        ),
        const Task(
          id: 't4',
          stageId: 's1',
          title: 'Done',
          status: TaskStatus.done,
          origin: TaskOrigin.created,
          estimateMinutes: 30,
        ),
      ];
      final suggested =
          suggestTasks(candidates: candidates, availableMinutes: 120);
      expect(suggested.length, inInclusiveRange(2, 3));
      expect(suggested.any((t) => t.id == 't4'), false);
      expect(suggested.first.id, 't1'); // suggested origin first
    });
  });

  group('computeRegularity', () {
    test('full', () {
      expect(computeRegularity(weeksTracked: 4, commitmentsKept: 4), 1.0);
    });
    test('half', () {
      expect(computeRegularity(weeksTracked: 4, commitmentsKept: 2), 0.5);
    });
    test('zero weeks', () {
      expect(computeRegularity(weeksTracked: 0, commitmentsKept: 0), 0.0);
    });
  });
}
