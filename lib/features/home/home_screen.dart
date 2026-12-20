import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../domain/rules/business_rules.dart';
import '../../shared/shared.dart';

/// Home tab: what to do this week, current stage, team pulse, metrics.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _error;
  String? _currentMemberId;

  Future<void> _toggleTask(Task task, bool done) async {
    final result = await Result.guard(() async {
      final repo = ref.read(taskRepositoryProvider);
      final updated = task.copyWith(
        status: done ? TaskStatus.done : TaskStatus.todo,
        clearBlockedReason: done,
      );
      await repo.save(updated);
      if (done) {
        final clock = ref.read(clockProvider);
        await ref.read(journalRepositoryProvider).add(JournalEntry(
              id: 'j_${task.id}_${clock.now().millisecondsSinceEpoch}',
              kind: JournalKind.taskDone,
              title: 'Tâche terminée',
              summary: task.title,
              linkedEntityType: 'task',
              linkedEntityId: task.id,
              occurredAt: clock.now(),
            ));
      }
    }, fallback: 'Impossible de mettre à jour la tâche.');

    if (!mounted) return;
    result.when(
      success: (_) {
        setState(() => _error = null);
        AppToast.show(context, message: done ? 'Tâche terminée' : 'Tâche réouverte');
      },
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    final projectRepo = ref.watch(projectRepositoryProvider);

    return StreamBuilder<Project?>(
      stream: projectRepo.watchCurrent(),
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return _ErrorBody(
            message: 'Erreur : ${projectSnap.error}',
            onRetry: () => setState(() {}),
          );
        }
        if (projectSnap.connectionState == ConnectionState.waiting &&
            !projectSnap.hasData) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: AppSkeletonText(lines: 5),
          );
        }

        final project = projectSnap.data;
        if (project == null) {
          return EmptyState(
            title: 'Aucun projet',
            message: 'Créez votre premier projet pour commencer.',
            actionLabel: 'Créer un projet',
            onAction: () => context.go('/onboarding'),
          );
        }

        return StreamBuilder<List<Member>>(
          stream: ref
              .watch(memberRepositoryProvider)
              .watchByProject(project.id),
          builder: (context, memberSnap) {
            final members = memberSnap.data ?? const [];
            _currentMemberId ??=
                members.isNotEmpty ? members.first.id : null;

            return StreamBuilder<List<Stage>>(
              stream: ref
                  .watch(stageRepositoryProvider)
                  .watchByProject(project.id),
              builder: (context, stageSnap) {
                final stages = stageSnap.data ?? const [];
                final currentStage = stages.cast<Stage?>().firstWhere(
                      (s) => s?.id == project.currentStageId,
                      orElse: () => stages.isNotEmpty ? stages.first : null,
                    );

                return StreamBuilder<List<Task>>(
                  stream: _currentMemberId != null
                      ? ref
                          .watch(taskRepositoryProvider)
                          .watchByAssignee(_currentMemberId!)
                      : Stream.value(const []),
                  builder: (context, taskSnap) {
                    if (taskSnap.hasError) {
                      return _ErrorBody(
                        message: 'Tâches indisponibles.',
                        onRetry: () => setState(() {}),
                      );
                    }

                    final allTasks = taskSnap.data ?? const [];
                    final clock = ref.read(clockProvider);
                    final weekStart = startOfWeek(clock.now());

                    // Prefer committed tasks for the week
                    final weekTasks = allTasks
                        .where((t) =>
                            t.weekStart != null &&
                            t.weekStart!
                                    .difference(weekStart)
                                    .inDays
                                    .abs() <
                                2 &&
                            t.status != TaskStatus.done)
                        .take(3)
                        .toList();

                    final displayTasks = weekTasks.isNotEmpty
                        ? weekTasks
                        : allTasks
                            .where((t) => t.status != TaskStatus.done)
                            .take(3)
                            .toList();

                    final member = members.cast<Member?>().firstWhere(
                          (m) => m?.id == _currentMemberId,
                          orElse: () =>
                              members.isNotEmpty ? members.first : null,
                        );

                    final load = member != null
                        ? computeWeeklyLoad(
                            member: member,
                            committedTasks: allTasks
                                .where((t) =>
                                    t.weekStart != null &&
                                    t.status != TaskStatus.done)
                                .toList(),
                          )
                        : null;

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 720;
                        return SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSpace.xl),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                                maxWidth: 960),
                            child: AppStagger(
                              children: [
                                // Header
                                Text(
                                  member != null
                                      ? 'Bonjour ${member.name.split(' ').first}'
                                      : 'Bonjour',
                                  style: AppText.title,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Semaine du ${_fmt(weekStart)} · '
                                  '${project.name}',
                                  style: AppText.ui
                                      .copyWith(color: AppColors.ink500),
                                ),
                                if (_error != null) ...[
                                  const SizedBox(height: 12),
                                  InlineBanner(
                                      isError: true, message: _error!),
                                ],
                                const SizedBox(height: AppSpace.xl),

                                // My week tasks
                                AppCard(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      SectionHeader(
                                        title: 'Mes tâches de la semaine',
                                        subtitle: displayTasks.isEmpty
                                            ? 'Choisissez vos engagements'
                                            : null,
                                      ),
                                      const SizedBox(height: 8),
                                      if (displayTasks.isEmpty)
                                        Text(
                                          'Aucune tâche engagée. Planifiez votre semaine.',
                                          style: AppText.ui.copyWith(
                                              color: AppColors.ink500),
                                        )
                                      else
                                        for (final t in displayTasks)
                                          ChecklistItem(
                                            title: t.title,
                                            done: t.status ==
                                                TaskStatus.done,
                                            meta: t.estimateMinutes != null
                                                ? '${t.estimateMinutes} min'
                                                : null,
                                            onChanged: (v) =>
                                                _toggleTask(t, v ?? false),
                                          ),
                                      if (load != null) ...[
                                        const SizedBox(height: 12),
                                        AppProgressBar(
                                          value: load.ratio.clamp(0.0, 1.0),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${load.engagedHours.toStringAsFixed(1)} h prévues sur ${load.availableHours.toStringAsFixed(0)} h disponibles',
                                          style: AppText.caption.copyWith(
                                              color: load.isOverloaded
                                                  ? AppColors.danger600
                                                  : AppColors.ink500),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(height: AppSpace.lg),

                                // Stage + team side by side
                                if (wide)
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: _StageCard(
                                              stage: currentStage,
                                              project: project)),
                                      const SizedBox(width: AppSpace.lg),
                                      Expanded(
                                          child: _TeamCard(members: members)),
                                    ],
                                  )
                                else ...[
                                  _StageCard(
                                      stage: currentStage, project: project),
                                  const SizedBox(height: AppSpace.lg),
                                  _TeamCard(members: members),
                                ],
                                const SizedBox(height: AppSpace.lg),

                                // Metrics
                                Wrap(
                                  spacing: AppSpace.md,
                                  runSpacing: AppSpace.md,
                                  children: [
                                    SizedBox(
                                      width: 160,
                                      child: MetricTile(
                                        value: currentStage?.order
                                                .toDouble() ??
                                            0,
                                        label: 'Étape atteinte',
                                        suffix: ' / ${stages.length}',
                                      ),
                                    ),
                                    SizedBox(
                                      width: 160,
                                      child: MetricTile(
                                        value: members.length.toDouble(),
                                        label: 'Membres',
                                      ),
                                    ),
                                    SizedBox(
                                      width: 160,
                                      child: MetricTile(
                                        value: allTasks
                                            .where((t) =>
                                                t.status == TaskStatus.done)
                                            .length
                                            .toDouble(),
                                        label: 'Tâches terminées',
                                      ),
                                    ),
                                    SizedBox(
                                      width: 160,
                                      child: MetricTile(
                                        value: allTasks
                                            .where((t) =>
                                                t.status ==
                                                TaskStatus.blocked)
                                            .length
                                            .toDouble(),
                                        label: 'Bloquées',
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
}

class _StageCard extends StatelessWidget {
  const _StageCard({required this.stage, required this.project});
  final Stage? stage;
  final Project project;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Étape actuelle'),
          const SizedBox(height: 8),
          Text(stage?.name ?? '—', style: AppText.uiStrong),
          if (stage?.objective != null) ...[
            const SizedBox(height: 4),
            Text(stage!.objective,
                style: AppText.ui.copyWith(color: AppColors.ink600)),
          ],
        ],
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard({required this.members});
  final List<Member> members;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'État de l\'équipe'),
          const SizedBox(height: 8),
          if (members.isEmpty)
            Text('Aucun membre',
                style: AppText.ui.copyWith(color: AppColors.ink500))
          else ...[
            AvatarStack(names: members.map((m) => m.name).toList()),
            const SizedBox(height: 8),
            Text(
              '${members.where((m) => !m.isOnPause).length} actifs'
              '${members.any((m) => m.isOnPause) ? ' · ${members.where((m) => m.isOnPause).length} en pause' : ''}',
              style: AppText.caption.copyWith(color: AppColors.ink500),
            ),
          ],
        ],
      ),
    );
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: InlineBanner(
          isError: true,
          message: message,
          actions: [
            AppButton(
              label: AppStrings.retry,
              variant: AppButtonVariant.secondary,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
