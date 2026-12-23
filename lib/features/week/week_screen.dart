import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/clock.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../domain/rules/business_rules.dart';
import '../../shared/shared.dart';
import '../../shared/scaffolds/form_window_scaffold.dart';

const _uuid = Uuid();

/// Ma semaine — engagements, charge, actions terminées / bloquées.
class WeekScreen extends ConsumerStatefulWidget {
  const WeekScreen({super.key});

  @override
  ConsumerState<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends ConsumerState<WeekScreen> {
  String? _error;
  String? _memberId;
  late DateTime _weekStart;

  @override
  void initState() {
    super.initState();
    _weekStart = startOfWeek(DateTime.now());
  }

  Future<void> _shiftWeek(int delta) async {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: 7 * delta));
      _error = null;
    });
  }

  Future<String?> _projectIdForTask(Task task) async {
    final stage = await ref.read(stageRepositoryProvider).get(task.stageId);
    return stage?.projectId;
  }

  Future<void> _confirmCommitments(List<String> taskIds) async {
    final memberId = _memberId;
    if (memberId == null) {
      setState(() => _error = 'Aucun membre sélectionné.');
      return;
    }
    final result = await Result.guard(() async {
      await ref.read(commitmentRepositoryProvider).save(Commitment(
            id: _uuid.v4(),
            memberId: memberId,
            weekStart: _weekStart,
            taskIds: taskIds,
          ));
      for (final id in taskIds) {
        final task = await ref.read(taskRepositoryProvider).get(id);
        if (task != null) {
          await ref.read(taskRepositoryProvider).save(
                task.copyWith(weekStart: _weekStart),
              );
        }
      }
    }, fallback: 'Impossible d\'enregistrer les engagements.');

    if (!mounted) return;
    result.when(
      success: (_) {
        setState(() => _error = null);
        AppToast.show(context, message: 'Engagements confirmés');
      },
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _openProofDialog(Task task) async {
    final contentCtrl = TextEditingController();
    ProofKind kind = ProofKind.phrase;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return Dialog(
              child: FormWindowScaffold(
                title: 'Une preuve en quelques secondes',
                isDirty: contentCtrl.text.isNotEmpty,
                submitLabel: 'Terminer',
                onSubmit: () async {
                  if (contentCtrl.text.trim().isEmpty &&
                      kind != ProofKind.phrase) {
                    return const Failure('Indiquez une preuve ou une phrase.');
                  }
                  return Result.guard(() async {
                    final clock = ref.read(clockProvider);
                    final now = clock.now();
                    await ref.read(proofRepositoryProvider).save(Proof(
                          id: _uuid.v4(),
                          taskId: task.id,
                          kind: kind,
                          content: contentCtrl.text.trim().isEmpty
                              ? 'sans preuve'
                              : contentCtrl.text.trim(),
                          createdAt: now,
                        ));
                    await ref.read(taskRepositoryProvider).save(
                          task.copyWith(status: TaskStatus.done),
                        );
                    await ref.read(journalRepositoryProvider).add(JournalEntry(
                          id: _uuid.v4(),
                          kind: JournalKind.taskDone,
                          title: 'Tâche terminée',
                          summary: task.title,
                          projectId: await _projectIdForTask(task),
                          linkedEntityType: 'task',
                          linkedEntityId: task.id,
                          occurredAt: now,
                        ));
                  }, fallback: 'Enregistrement de la preuve impossible.');
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(task.title, style: AppText.uiStrong),
                    const SizedBox(height: 12),
                    AppSelect<ProofKind>(
                      label: 'Type',
                      value: kind,
                      items: ProofKind.values,
                      itemLabel: (k) => switch (k) {
                        ProofKind.file => 'Fichier',
                        ProofKind.photo => 'Photo',
                        ProofKind.link => 'Lien',
                        ProofKind.phrase => 'Phrase',
                      },
                      onChanged: (v) {
                        if (v != null) setLocal(() => kind = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    AppTextArea(
                      controller: contentCtrl,
                      label: 'Contenu',
                      hint: 'Lien, phrase ou nom de fichier',
                      minLines: 2,
                      maxLines: 4,
                    ),
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Passer sans preuve',
                      variant: AppButtonVariant.discrete,
                      onPressed: () async {
                        contentCtrl.text = 'sans preuve';
                        kind = ProofKind.phrase;
                        // trigger submit via popping with true after save
                        final r = await Result.guard(() async {
                          final clock = ref.read(clockProvider);
                          await ref.read(taskRepositoryProvider).save(
                                task.copyWith(status: TaskStatus.done),
                              );
                          await ref.read(journalRepositoryProvider).add(
                                JournalEntry(
                                  id: _uuid.v4(),
                                  kind: JournalKind.taskDone,
                                  title: 'Tâche terminée (sans preuve)',
                                  summary: task.title,
                                  projectId: await _projectIdForTask(task),
                                  linkedEntityType: 'task',
                                  linkedEntityId: task.id,
                                  occurredAt: clock.now(),
                                ),
                              );
                        });
                        if (ctx.mounted) {
                          Navigator.of(ctx).pop(r.isSuccess);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    contentCtrl.dispose();
    if (ok == true && mounted) {
      AppToast.show(context, message: 'Tâche terminée');
    }
  }

  Future<void> _blockTask(Task task) async {
    final reasonCtrl = TextEditingController();
    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: FormWindowScaffold(
            title: 'Signaler un blocage',
            submitLabel: 'Bloquer',
            onSubmit: () async {
              final reason = reasonCtrl.text.trim();
              if (reason.isEmpty) {
                return const Failure('Le motif est obligatoire.');
              }
              return Result.guard(() async {
                await ref.read(taskRepositoryProvider).save(
                      task.copyWith(
                        status: TaskStatus.blocked,
                        blockedReason: reason,
                      ),
                    );
                await ref.read(journalRepositoryProvider).add(JournalEntry(
                      id: _uuid.v4(),
                      kind: JournalKind.taskDone,
                      title: 'Tâche bloquée',
                      summary: '${task.title} — $reason',
                      projectId: await _projectIdForTask(task),
                      linkedEntityType: 'task',
                      linkedEntityId: task.id,
                      occurredAt: ref.read(clockProvider).now(),
                    ));
              }, fallback: 'Impossible de bloquer la tâche.');
            },
            child: AppTextField(
              controller: reasonCtrl,
              label: 'Motif',
              hint: 'Pourquoi est-ce bloqué ?',
            ),
          ),
        );
      },
    );
    reasonCtrl.dispose();
    if (result != null && mounted) {
      result.when(
        success: (_) => AppToast.show(context, message: 'Tâche bloquée'),
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectRepo = ref.watch(projectRepositoryProvider);

    return StreamBuilder<Project?>(
      stream: projectRepo.watchCurrent(),
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return _err('Projet indisponible.');
        }
        final project = projectSnap.data;
        if (project == null) {
          return const EmptyState(
            title: 'Aucun projet',
            message: 'Chargez un projet pour planifier la semaine.',
          );
        }

        return StreamBuilder<List<Member>>(
          stream: ref
              .watch(memberRepositoryProvider)
              .watchByProject(project.id),
          builder: (context, memberSnap) {
            final members = memberSnap.data ?? const [];
            _memberId ??= members.isNotEmpty ? members.first.id : null;
            final member = members.cast<Member?>().firstWhere(
                  (m) => m?.id == _memberId,
                  orElse: () => members.isNotEmpty ? members.first : null,
                );

            return StreamBuilder<List<Task>>(
              stream: ref.watch(taskRepositoryProvider).watchByAssignee(
                    _memberId ?? '',
                  ),
              builder: (context, taskSnap) {
                if (taskSnap.hasError) {
                  return _err('Tâches indisponibles.');
                }
                final tasks = taskSnap.data ?? const [];
                final weekTasks = tasks
                    .where((t) =>
                        t.weekStart != null &&
                        t.weekStart!.difference(_weekStart).inDays.abs() < 2)
                    .toList();
                final openPool = tasks
                    .where((t) =>
                        t.status != TaskStatus.done &&
                        !weekTasks.any((w) => w.id == t.id))
                    .toList();

                final load = member != null
                    ? computeWeeklyLoad(
                        member: member, committedTasks: weekTasks)
                    : null;

                final suggested = member != null
                    ? suggestTasks(
                        candidates: openPool,
                        availableMinutes:
                            (member.weeklyHours * 60) -
                                (load?.engagedMinutes ?? 0),
                      )
                    : <Task>[];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                      child: Row(
                        children: [
                          AppIconButton(
                            icon: AppIcons.chevronRight,
                            tooltip: 'Semaine précédente',
                            onPressed: () => _shiftWeek(-1),
                          ),
                          Text(
                            'Semaine du ${_fmt(_weekStart)}',
                            style: AppText.heading,
                          ),
                          AppIconButton(
                            icon: AppIcons.chevronRight,
                            tooltip: 'Semaine suivante',
                            onPressed: () => _shiftWeek(1),
                          ),
                          const Spacer(),
                          if (members.length > 1)
                            SizedBox(
                              width: 180,
                              child: AppSelect<String>(
                                value: _memberId,
                                items: members.map((m) => m.id).toList(),
                                itemLabel: (id) => members
                                    .firstWhere((m) => m.id == id)
                                    .name,
                                onChanged: (v) =>
                                    setState(() => _memberId = v),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (load != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppProgressBar(
                              value: load.ratio.clamp(0.0, 1.2).clamp(0.0, 1.0),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${load.engagedHours.toStringAsFixed(1)} h / ${load.availableHours.toStringAsFixed(0)} h'
                              '${load.isOverloaded ? ' — Vous dépassez vos heures.' : ''}',
                              style: AppText.caption.copyWith(
                                color: load.isOverloaded
                                    ? AppColors.danger600
                                    : AppColors.ink500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: InlineBanner(isError: true, message: _error!),
                      ),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final wide = constraints.maxWidth >= 800;
                          final suggestedPane = _TaskColumn(
                            title: 'Suggérées',
                            tasks: suggested,
                            trailingLabel: 'Ajouter',
                            onAction: (t) {
                              final ids = [
                                ...weekTasks.map((e) => e.id),
                                t.id,
                              ];
                              _confirmCommitments(ids);
                            },
                          );
                          final committedPane = _TaskColumn(
                            title: 'Mes engagements',
                            tasks: weekTasks,
                            trailingLabel: 'Terminer',
                            secondaryLabel: 'Bloquer',
                            onAction: _openProofDialog,
                            onSecondary: _blockTask,
                          );
                          if (wide) {
                            return ResizablePanes(
                              initialLeftWidth: constraints.maxWidth * 0.45,
                              minLeft: 280,
                              minRight: 280,
                              left: suggestedPane,
                              right: committedPane,
                            );
                          }
                          return ListView(
                            children: [suggestedPane, committedPane],
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: AppColors.chromeSurface,
                        border: Border(
                          top: BorderSide(color: AppColors.ink200, width: 1),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          AppButton(
                            label: 'Confirmer mes engagements',
                            variant: AppButtonVariant.primary,
                            onPressed: weekTasks.isEmpty
                                ? null
                                : () => _confirmCommitments(
                                      weekTasks.map((t) => t.id).toList(),
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _err(String msg) => Center(
        child: InlineBanner(
          isError: true,
          message: msg,
          actions: [
            AppButton(
              label: AppStrings.retry,
              variant: AppButtonVariant.secondary,
              onPressed: () => setState(() => _error = null),
            ),
          ],
        ),
      );

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
}

class _TaskColumn extends StatelessWidget {
  const _TaskColumn({
    required this.title,
    required this.tasks,
    required this.trailingLabel,
    required this.onAction,
    this.secondaryLabel,
    this.onSecondary,
  });

  final String title;
  final List<Task> tasks;
  final String trailingLabel;
  final ValueChanged<Task> onAction;
  final String? secondaryLabel;
  final ValueChanged<Task>? onSecondary;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.paper,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppText.heading),
          const SizedBox(height: 8),
          if (tasks.isEmpty)
            Text('Aucune tâche',
                style: AppText.ui.copyWith(color: AppColors.ink500))
          else
            Expanded(
              child: ListView.builder(
                itemCount: tasks.length,
                itemBuilder: (context, i) {
                  final t = tasks[i];
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.title, style: AppText.ui),
                    subtitle: Text(
                      [
                        if (t.estimateMinutes != null)
                          '${t.estimateMinutes} min',
                        if (t.isBlocked) t.blockedReason ?? 'Bloquée',
                        if (t.isSuggested) 'Proposée',
                      ].where((e) => e.isNotEmpty).join(' · '),
                      style:
                          AppText.caption.copyWith(color: AppColors.ink500),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (secondaryLabel != null && onSecondary != null)
                          AppButton(
                            label: secondaryLabel!,
                            variant: AppButtonVariant.discrete,
                            size: AppButtonSize.small,
                            onPressed: () => onSecondary!(t),
                          ),
                        AppButton(
                          label: trailingLabel,
                          variant: AppButtonVariant.secondary,
                          size: AppButtonSize.small,
                          onPressed: () => onAction(t),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
