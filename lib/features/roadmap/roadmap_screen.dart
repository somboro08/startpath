import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/clock.dart';
import '../../core/errors/app_exception.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../domain/rules/business_rules.dart';
import '../../shared/shared.dart';
import '../../shared/scaffolds/form_window_scaffold.dart';

/// Roadmap: stage stepper + overview / needs / tasks tabs.
class RoadmapScreen extends ConsumerStatefulWidget {
  const RoadmapScreen({super.key});

  @override
  ConsumerState<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends ConsumerState<RoadmapScreen> {
  int _stageIndex = 0;
  int _tabIndex = 0;
  String? _error;
  bool _busy = false;

  Future<void> _toggleNeed(Need need) async {
    final result = await Result.guard(() async {
      final next = need.copyWith(
        status: need.status == NeedStatus.available
            ? NeedStatus.missing
            : NeedStatus.available,
      );
      await ref.read(needRepositoryProvider).save(next);
    }, fallback: 'Impossible de mettre à jour le besoin.');

    if (!mounted) return;
    result.when(
      success: (_) => setState(() => _error = null),
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _advanceStage(Stage stage, List<Stage> stages) async {
    setState(() => _busy = true);
    final result = await Result.guard(() async {
      final idx = stages.indexWhere((s) => s.id == stage.id);
      if (idx < 0 || idx >= stages.length - 1) {
        throw const AppException('error.validation',
            details: 'Pas d\'étape suivante.');
      }
      await ref.read(stageRepositoryProvider).save(
            stage.copyWith(status: StageStatus.completed),
          );
      final next = stages[idx + 1];
      await ref.read(stageRepositoryProvider).save(
            next.copyWith(status: StageStatus.inProgress),
          );
      final project =
          await ref.read(projectRepositoryProvider).getCurrent();
      if (project != null) {
        await ref.read(projectRepositoryProvider).save(
              project.copyWith(currentStageId: next.id),
            );
      }
      await ref.read(journalRepositoryProvider).add(JournalEntry(
            id: 'stage_pass_${stage.id}',
            kind: JournalKind.stagePassed,
            title: 'Étape franchie',
            summary: stage.name,
            linkedEntityType: 'stage',
            linkedEntityId: stage.id,
            occurredAt: DateTime.now(),
          ));
    }, fallback: 'Impossible de passer à l\'étape suivante.');

    if (!mounted) return;
    setState(() => _busy = false);
    result.when(
      success: (_) {
        setState(() {
          _error = null;
          _stageIndex = (_stageIndex + 1).clamp(0, 99);
        });
        AppToast.show(context, message: 'Étape suivante activée');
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
          return Center(
            child: InlineBanner(
              isError: true,
              message: 'Erreur : ${projectSnap.error}',
            ),
          );
        }
        final project = projectSnap.data;
        if (project == null) {
          return const EmptyState(
            title: 'Aucun projet',
            message: 'Chargez un projet pour voir la feuille de route.',
          );
        }

        return StreamBuilder<List<Stage>>(
          stream: ref
              .watch(stageRepositoryProvider)
              .watchByProject(project.id),
          builder: (context, stageSnap) {
            if (stageSnap.hasError) {
              return Center(
                child: InlineBanner(
                  isError: true,
                  message: 'Étapes indisponibles.',
                  actions: [
                    AppButton(
                      label: AppStrings.retry,
                      variant: AppButtonVariant.secondary,
                      onPressed: () => setState(() {}),
                    ),
                  ],
                ),
              );
            }
            if (!stageSnap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: AppSkeletonText(lines: 4),
              );
            }

            final stages = stageSnap.data!;
            if (stages.isEmpty) {
              return const EmptyState(
                title: 'Aucune étape',
                message: 'La feuille de route est vide.',
              );
            }

            // Align index with current stage once
            final currentIdx =
                stages.indexWhere((s) => s.id == project.currentStageId);
            if (currentIdx >= 0 && _stageIndex == 0 && currentIdx != 0) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _stageIndex = currentIdx);
              });
            }

            final index = _stageIndex.clamp(0, stages.length - 1);
            final stage = stages[index];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: AppStepper(
                    steps: stages.map((s) => s.name).toList(),
                    currentIndex: index,
                    onStepTap: (i) => setState(() {
                      _stageIndex = i;
                      _tabIndex = 0;
                    }),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: AppTabs(
                    tabs: const [
                      'Vue d\'ensemble',
                      'Besoins',
                      'Tâches',
                      'Initiatives',
                    ],
                    index: _tabIndex,
                    onChanged: (i) => setState(() => _tabIndex = i),
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child:
                        InlineBanner(isError: true, message: _error!),
                  ),
                Expanded(
                  child: _tabIndex == 0
                      ? _OverviewTab(
                          stage: stage,
                          busy: _busy,
                          onAdvance: () => _advanceStage(stage, stages),
                        )
                      : _tabIndex == 1
                          ? _NeedsTab(
                              stageId: stage.id,
                              onToggle: _toggleNeed,
                            )
                          : _tabIndex == 2
                              ? _TasksTab(stageId: stage.id)
                              : _InitiativesTab(stageId: stage.id),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _OverviewTab extends ConsumerWidget {
  const _OverviewTab({
    required this.stage,
    required this.onAdvance,
    required this.busy,
  });

  final Stage stage;
  final VoidCallback onAdvance;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<List<Need>>(
      stream: ref
          .watch(needRepositoryProvider)
          .watchByParent(NeedParentType.stage, stage.id),
      builder: (context, needSnap) {
        final needs = needSnap.data ?? const [];
        final coverage = computeNeedsCoverage(needs);

        return StreamBuilder<List<Task>>(
          stream:
              ref.watch(taskRepositoryProvider).watchByStage(stage.id),
          builder: (context, taskSnap) {
            final tasks = taskSnap.data ?? const [];
            final done =
                tasks.where((t) => t.status == TaskStatus.done).length;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints:
                    const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Objectif', style: AppText.heading),
                    const SizedBox(height: 4),
                    Text(stage.objective, style: AppText.body),
                    const SizedBox(height: 16),
                    Text('Condition de passage', style: AppText.heading),
                    const SizedBox(height: 4),
                    Text(
                      stage.passCondition.isEmpty
                          ? 'Non définie'
                          : stage.passCondition,
                      style: AppText.body,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Progression tâches : $done / ${tasks.length}',
                      style: AppText.ui,
                    ),
                    const SizedBox(height: 4),
                    AppProgressBar(
                      value: tasks.isEmpty ? 0 : done / tasks.length,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Besoins couverts : $coverage',
                      style: AppText.ui,
                    ),
                    const SizedBox(height: 4),
                    AppProgressBar(value: coverage.ratio),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'Passer à l\'étape suivante',
                      variant: AppButtonVariant.dark,
                      loading: busy,
                      onPressed: stage.status == StageStatus.completed
                          ? null
                          : onAdvance,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _NeedsTab extends ConsumerWidget {
  const _NeedsTab({required this.stageId, required this.onToggle});

  final String stageId;
  final ValueChanged<Need> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<List<Need>>(
      stream: ref
          .watch(needRepositoryProvider)
          .watchByParent(NeedParentType.stage, stageId),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: InlineBanner(
              isError: true,
              message: 'Besoins indisponibles.',
            ),
          );
        }
        final needs = snap.data;
        if (needs == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: AppSkeletonText(lines: 3),
          );
        }
        if (needs.isEmpty) {
          return const EmptyState(
            title: 'Aucun besoin',
            message: 'Listez ce qu\'il faut pour franchir cette étape.',
          );
        }

        final coverage = computeNeedsCoverage(needs);
        // Group by category
        final byCat = <NeedCategory, List<Need>>{};
        for (final n in needs) {
          byCat.putIfAbsent(n.category, () => []).add(n);
        }

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('$coverage besoins couverts', style: AppText.uiStrong),
            const SizedBox(height: 8),
            AppProgressBar(value: coverage.ratio),
            const SizedBox(height: 16),
            for (final entry in byCat.entries) ...[
              Text(
                entry.key.name,
                style: AppText.caption.copyWith(color: AppColors.ink500),
              ),
              const SizedBox(height: 4),
              for (final n in entry.value)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(n.label, style: AppText.ui),
                  trailing: AppPressable(
                    onTap: () => onToggle(n),
                    child: StatusPill.need(n.status),
                  ),
                ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}

class _TasksTab extends ConsumerStatefulWidget {
  const _TasksTab({required this.stageId});
  final String stageId;

  @override
  ConsumerState<_TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends ConsumerState<_TasksTab> {
  static const _uuid = Uuid();
  bool _calendarView = false;
  bool _ganttView = false;
  DateTime _selectedCalendarDate = DateTime.now();

  Future<void> _log(Task task, String title, String summary) async {
    await ref.read(journalRepositoryProvider).add(JournalEntry(
      id: _uuid.v4(),
      kind: task.status == TaskStatus.done ? JournalKind.taskDone : JournalKind.decision,
      title: title,
      summary: summary,
      linkedEntityType: 'task',
      linkedEntityId: task.id,
      occurredAt: ref.read(clockProvider).now(),
    ));
  }

  Future<void> _edit(Task? task) async {
    final title = TextEditingController(text: task?.title ?? '');
    final note = TextEditingController(text: task?.note ?? '');
    final estimate = TextEditingController(text: task?.estimateMinutes?.toString() ?? '');
    final blocked = TextEditingController(text: task?.blockedReason ?? '');
    final project = await ref.read(projectRepositoryProvider).getCurrent();
    if (!mounted || project == null) return;
    final members = await ref.read(memberRepositoryProvider).listByProject(project.id);
    final dependencyCandidates = await ref.read(taskRepositoryProvider).listByStage(widget.stageId);
    if (!mounted) return;
    String? assignee = task?.assigneeId;
    final dependencies = <String>{...?task?.dependsOnTaskIds}..remove(task?.id);
    TaskPriority priority = task?.priority ?? TaskPriority.normal;
    DateTime? dueDate = task?.dueDate;
    DateTime? weekStart = task?.weekStart;
    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, local) => Dialog(
          child: FormWindowScaffold(
            title: task == null ? 'Nouvelle tâche' : 'Modifier la tâche',
            submitLabel: task == null ? 'Créer la tâche' : 'Enregistrer',
            onSubmit: () async {
              final name = title.text.trim();
              final minutes = estimate.text.trim().isEmpty ? null : int.tryParse(estimate.text.trim());
              if (name.isEmpty) return const Failure('Le titre est obligatoire.');
              if (estimate.text.trim().isNotEmpty && (minutes == null || minutes < 1)) {
                return const Failure('La durée doit être un nombre positif.');
              }
              return Result.guard(() async {
                final taskId = task?.id ?? _uuid.v4();
                if (wouldCreateTaskDependencyCycle(
                  tasks: dependencyCandidates,
                  taskId: taskId,
                  dependsOnTaskIds: dependencies.toList(),
                )) {
                  throw const FormatException('Cette dépendance créerait une boucle.');
                }
                final saved = task == null
                  ? Task(id: taskId, stageId: widget.stageId, title: name,
                      note: note.text.trim().isEmpty ? null : note.text.trim(),
                      assigneeId: assignee, status: TaskStatus.todo, origin: TaskOrigin.created,
                      estimateMinutes: minutes, priority: priority, dueDate: dueDate, weekStart: weekStart,
                      dependsOnTaskIds: dependencies.toList())
                  : task.copyWith(title: name, note: note.text.trim(),
                      clearNote: note.text.trim().isEmpty, assigneeId: assignee,
                      clearAssignee: assignee == null, estimateMinutes: minutes,
                      clearEstimate: minutes == null, priority: priority,
                      dueDate: dueDate, clearDueDate: dueDate == null,
                      blockedReason: blocked.text.trim(),
                      clearBlockedReason: blocked.text.trim().isEmpty,
                      dependsOnTaskIds: dependencies.toList());
                await ref.read(taskRepositoryProvider).save(saved);
                await _log(saved, task == null ? 'Tâche créée' : 'Tâche modifiée', saved.title);
              }, fallback: 'Enregistrement de la tâche impossible.');
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(controller: title, label: 'Titre', hint: 'Action à réaliser'),
                const SizedBox(height: 12),
                AppTextArea(controller: note, label: 'Description', hint: 'Résultat attendu (facultatif)', minLines: 2, maxLines: 4),
                const SizedBox(height: 12),
                AppTextField(controller: estimate, label: 'Durée estimée (minutes)', hint: 'Ex. 45', keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                AppSelect<TaskPriority>(
                  label: 'Priorité', value: priority, items: TaskPriority.values,
                  itemLabel: (p) => switch (p) {
                    TaskPriority.low => 'Basse',
                    TaskPriority.normal => 'Normale',
                    TaskPriority.high => 'Haute',
                    TaskPriority.urgent => 'Urgente',
                  },
                  onChanged: (v) => local(() => priority = v ?? TaskPriority.normal),
                ),
                const SizedBox(height: 12),
                AppSelect<String>(
                  label: 'Responsable', hint: 'Non attribuée', value: assignee,
                  items: members.map((m) => m.id).toList(),
                  itemLabel: (id) => members.firstWhere((m) => m.id == id).name,
                  onChanged: (v) => local(() => assignee = v),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.play_circle_outline, size: 16),
                  label: Text(weekStart == null ? 'Définir le début planifié' : 'Début : ${weekStart!.day}/${weekStart!.month}/${weekStart!.year}'),
                  onPressed: () async {
                    final picked = await showDatePicker(context: ctx, initialDate: weekStart ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100));
                    if (picked != null) local(() => weekStart = picked);
                  },
                ),
                if (weekStart != null) TextButton(
                  onPressed: () => local(() => weekStart = null),
                  child: const Text('Retirer la date de début'),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.calendar_today_outlined, size: 16),
                  label: Text(dueDate == null ? 'Ajouter une échéance' : 'Échéance : ${dueDate!.day}/${dueDate!.month}/${dueDate!.year}'),
                  onPressed: () async {
                    final picked = await showDatePicker(context: ctx, initialDate: dueDate ?? DateTime.now(), firstDate: DateTime(2020), lastDate: DateTime(2100));
                    if (picked != null) local(() => dueDate = picked);
                  },
                ),
                if (dueDate != null) TextButton(
                  onPressed: () => local(() => dueDate = null),
                  child: const Text('Retirer l’échéance'),
                ),
                if (dependencyCandidates.where((candidate) => candidate.id != task?.id).isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Align(alignment: Alignment.centerLeft, child: Text('Dépendances', style: AppText.uiStrong)),
                  Text('Cette tâche ne pourra démarrer qu’après la réalisation des tâches sélectionnées.', style: AppText.caption),
                  for (final candidate in dependencyCandidates.where((candidate) => candidate.id != task?.id))
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: dependencies.contains(candidate.id),
                      title: Text(candidate.title, style: AppText.ui),
                      subtitle: Text(candidate.status == TaskStatus.done ? 'Terminée' : 'Prérequis non terminé', style: AppText.caption),
                      onChanged: (checked) => local(() {
                        if (checked == true) { dependencies.add(candidate.id); } else { dependencies.remove(candidate.id); }
                      }),
                    ),
                ],
                if (task?.status == TaskStatus.blocked) ...[
                  const SizedBox(height: 12),
                  AppTextArea(controller: blocked, label: 'Raison du blocage', hint: 'Décrivez ce qui bloque', minLines: 2, maxLines: 3),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    title.dispose(); note.dispose(); estimate.dispose(); blocked.dispose();
    if (result != null && mounted) {
      result.when(
        success: (_) => AppToast.show(context, message: task == null ? 'Tâche créée' : 'Tâche modifiée'),
        failure: (message, _) => AppToast.show(context, message: message),
      );
    }
  }

  bool _isOverdue(DateTime date) {
    final today = DateTime.now();
    return date.isBefore(DateTime(today.year, today.month, today.day));
  }

  String _status(TaskStatus s) => switch (s) {
    TaskStatus.todo => 'À faire',
    TaskStatus.inProgress => 'En cours',
    TaskStatus.blocked => 'Bloquée',
    TaskStatus.done => 'Terminée',
  };

  Future<void> _setStatus(Task task, TaskStatus status) async {
    if (status == TaskStatus.inProgress || status == TaskStatus.done) {
      final all = await ref.read(taskRepositoryProvider).listAll();
      final pending = all.where((item) => task.dependsOnTaskIds.contains(item.id) && item.status != TaskStatus.done).toList();
      if (pending.isNotEmpty) {
        if (mounted) AppToast.show(context, message: 'Prérequis à terminer : ${pending.map((item) => item.title).join(', ')}');
        return;
      }
    }
    String? reason;
    if (status == TaskStatus.blocked) {
      final input = TextEditingController(text: task.blockedReason ?? '');
      reason = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Raison du blocage'),
          content: TextField(controller: input, autofocus: true, maxLines: 3, decoration: const InputDecoration(hintText: 'Décrivez le blocage')),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            FilledButton(onPressed: () { if (input.text.trim().isNotEmpty) Navigator.pop(ctx, input.text.trim()); }, child: const Text('Confirmer')),
          ],
        ),
      );
      input.dispose();
      if (reason == null) return;
    }
    final updated = task.copyWith(status: status, blockedReason: reason, clearBlockedReason: status != TaskStatus.blocked);
    final result = await Result.guard(() async {
      await ref.read(taskRepositoryProvider).save(updated);
      await _log(updated, 'Statut modifié', '${task.title} · ${_status(status)}');
    }, fallback: 'Impossible de modifier le statut.');
    if (!mounted) return;
    result.when(
      success: (_) => AppToast.show(context, message: 'Statut mis à jour'),
      failure: (message, _) => AppToast.show(context, message: message),
    );
  }

  Future<void> _delete(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette tâche ?'),
        content: Text('« ${task.title} » sera supprimée définitivement.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true) return;
    final result = await Result.guard(() async {
      await ref.read(taskRepositoryProvider).delete(task.id);
      await ref.read(journalRepositoryProvider).add(JournalEntry(
        id: _uuid.v4(), kind: JournalKind.decision, title: 'Tâche supprimée',
        summary: task.title, linkedEntityType: 'task', linkedEntityId: task.id,
        occurredAt: ref.read(clockProvider).now(),
      ));
    }, fallback: 'Impossible de supprimer la tâche.');
    if (!mounted) return;
    result.when(
      success: (_) => AppToast.show(context, message: 'Tâche supprimée'),
      failure: (message, _) => AppToast.show(context, message: message),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Task>>(
      stream: ref.watch(taskRepositoryProvider).watchByStage(widget.stageId),
      builder: (context, snap) {
        if (snap.hasError) return const Center(child: InlineBanner(isError: true, message: 'Tâches indisponibles.'));
        final tasks = snap.data;
        if (tasks == null) return const Padding(padding: EdgeInsets.all(24), child: AppSkeletonText(lines: 3));
        final orderedTasks = [...tasks]..sort((a, b) {
          if (!_calendarView && !_ganttView) return a.title.compareTo(b.title);
          if (a.dueDate == null && b.dueDate == null) return a.title.compareTo(b.title);
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        final visibleTasks = _calendarView
            ? orderedTasks.where((task) => task.dueDate != null &&
                task.dueDate!.year == _selectedCalendarDate.year &&
                task.dueDate!.month == _selectedCalendarDate.month &&
                task.dueDate!.day == _selectedCalendarDate.day).toList()
            : orderedTasks;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(children: [
                Text('Tâches de l’étape', style: AppText.heading),
                const Spacer(),
                PopupMenuButton<String>(tooltip: 'Vue des tâches', initialValue: _ganttView ? 'gantt' : (_calendarView ? 'agenda' : 'list'), onSelected: (value) => setState(() { _calendarView = value == 'agenda'; _ganttView = value == 'gantt'; }), itemBuilder: (context) => const [PopupMenuItem(value: 'list', child: Text('Liste')), PopupMenuItem(value: 'agenda', child: Text('Agenda')), PopupMenuItem(value: 'gantt', child: Text('Gantt'))], child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(_ganttView ? Icons.view_timeline_outlined : (_calendarView ? Icons.calendar_month_outlined : Icons.list_alt)), const SizedBox(width: 6), Text(_ganttView ? 'Gantt' : (_calendarView ? 'Agenda' : 'Liste'))]))),
                AppButton(label: 'Nouvelle tâche', variant: AppButtonVariant.dark, icon: AppIcons.add, onPressed: () => _edit(null)),
              ]),
            ),
            if (_calendarView)
              CalendarDatePicker(
                initialDate: _selectedCalendarDate,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                onDateChanged: (date) => setState(() => _selectedCalendarDate = date),
              ),
            Expanded(
              child: _ganttView && tasks.isNotEmpty
                  ? _TaskGanttView(tasks: orderedTasks)
                  : tasks.isEmpty
                ? EmptyState(title: 'Aucune tâche', message: 'Créez les premières actions de cette étape.', actionLabel: 'Nouvelle tâche', onAction: () => _edit(null))
                : _calendarView && visibleTasks.isEmpty
                    ? const EmptyState(title: 'Aucune échéance ce jour', message: 'Aucune tâche n’est prévue à cette date. Choisissez un autre jour ou ajoutez une échéance.')
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: visibleTasks.length,
                    itemBuilder: (context, i) {
                      final task = visibleTasks[i];
                      final details = <String>[
                        if (task.isSuggested) 'Proposée',
                        if (task.estimateMinutes != null) '${task.estimateMinutes} min',
                        switch (task.priority) {
                          TaskPriority.low => 'Priorité basse',
                          TaskPriority.normal => 'Priorité normale',
                          TaskPriority.high => 'Priorité haute',
                          TaskPriority.urgent => 'Urgente',
                        },
                        if (task.dueDate != null) '${_isOverdue(task.dueDate!) ? 'En retard · ' : 'Échéance '}${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                        if (task.dependsOnTaskIds.isNotEmpty) '${task.dependsOnTaskIds.length} prérequis',
                      ];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(task.title, style: AppText.ui),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(details.join(' · '), style: AppText.caption.copyWith(color: AppColors.ink500)),
                            if (task.isBlocked && task.blockedReason != null) Text('Blocage : ${task.blockedReason}', style: AppText.caption.copyWith(color: AppColors.ink500)),
                          ],
                        ),
                        trailing: Wrap(
                          spacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            PopupMenuButton<TaskStatus>(
                              tooltip: 'Changer le statut',
                              onSelected: (value) => _setStatus(task, value),
                              itemBuilder: (context) => TaskStatus.values.map((s) => PopupMenuItem(value: s, child: Text(_status(s)))).toList(),
                              child: Padding(padding: const EdgeInsets.all(6), child: StatusPill.task(task.status)),
                            ),
                            PopupMenuButton<String>(
                              tooltip: 'Actions de la tâche',
                              onSelected: (value) { if (value == 'edit') _edit(task); if (value == 'delete') _delete(task); },
                              itemBuilder: (context) => const [
                                PopupMenuItem(value: 'edit', child: Text('Modifier')),
                                PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            ),
          ],
        );
      },
    );
  }
}


class _TaskGanttView extends StatelessWidget {
  const _TaskGanttView({required this.tasks});

  final List<Task> tasks;

  @override
  Widget build(BuildContext context) {
    final dated = tasks.where((task) => task.weekStart != null || task.dueDate != null).toList();
    if (dated.isEmpty) {
      return const EmptyState(
        title: 'Aucune date planifiée',
        message: 'Ajoutez une semaine de début ou une échéance aux tâches pour construire le diagramme de Gantt.',
      );
    }
    DateTime startOf(Task task) => DateUtils.dateOnly(task.weekStart ?? task.dueDate!);
    DateTime endOf(Task task) {
      final end = DateUtils.dateOnly(task.dueDate ?? (task.weekStart ?? DateTime.now()).add(const Duration(days: 6)));
      final start = startOf(task);
      return end.isBefore(start) ? start : end;
    }
    var first = startOf(dated.first);
    var last = endOf(dated.first);
    for (final task in dated.skip(1)) {
      if (startOf(task).isBefore(first)) first = startOf(task);
      if (endOf(task).isAfter(last)) last = endOf(task);
    }
    final totalDays = last.difference(first).inDays + 1;
    final timelineWidth = (totalDays * 22.0).clamp(560.0, 1600.0).toDouble();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: 190 + timelineWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                SizedBox(width: 190, child: Text('Tâche', style: AppText.caption)),
                SizedBox(
                  width: timelineWidth,
                  height: 34,
                  child: Stack(children: [
                    for (var day = 0; day < totalDays; day += 7)
                      Positioned(
                        left: day / totalDays * timelineWidth,
                        top: 0,
                        child: Text(
                          first.add(Duration(days: day)).day.toString() + '/' + first.add(Duration(days: day)).month.toString(),
                          style: AppText.caption.copyWith(color: AppColors.ink500),
                        ),
                      ),
                  ]),
                ),
              ]),
              const Divider(height: 1),
              for (final task in tasks)
                SizedBox(
                  height: 52,
                  child: Row(children: [
                    SizedBox(width: 190, child: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.ui)),
                    SizedBox(
                      width: timelineWidth,
                      height: 36,
                      child: Stack(children: [
                        Positioned.fill(child: DecoratedBox(decoration: BoxDecoration(color: AppColors.ink100, borderRadius: BorderRadius.circular(6)))),
                        if (task.weekStart != null || task.dueDate != null)
                          Positioned(
                            left: (startOf(task).difference(first).inDays / totalDays * timelineWidth).clamp(0.0, timelineWidth - 8).toDouble(),
                            width: (((endOf(task).difference(startOf(task)).inDays + 1) / totalDays) * timelineWidth).clamp(8.0, timelineWidth).toDouble(),
                            top: 9,
                            child: Container(
                              height: 18,
                              decoration: BoxDecoration(
                                color: task.status == TaskStatus.done ? AppColors.ink800 : (task.status == TaskStatus.blocked ? AppColors.danger600 : AppColors.blue600),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                          ),
                      ]),
                    ),
                  ]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InitiativesTab extends ConsumerWidget {
  const _InitiativesTab({required this.stageId});
  final String stageId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<List<Initiative>>(
      stream:
          ref.watch(initiativeRepositoryProvider).watchByStage(stageId),
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(
            child: InlineBanner(
              isError: true,
              message: 'Initiatives indisponibles.',
            ),
          );
        }
        final list = snap.data;
        if (list == null) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: AppSkeletonText(lines: 2),
          );
        }
        if (list.isEmpty) {
          return const EmptyState(
            title: 'Aucune initiative',
            message: 'Les initiatives de cette étape apparaîtront ici.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: list.length,
          itemBuilder: (context, i) {
            final ini = list[i];
            return AppCard(
              margin: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ini.title, style: AppText.uiStrong),
                  const SizedBox(height: 4),
                  Text(ini.status.name,
                      style: AppText.caption
                          .copyWith(color: AppColors.ink500)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
