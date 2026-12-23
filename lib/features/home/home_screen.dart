import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../shared/shared.dart';

/// Tableau de bord du projet, alimenté par les données locales persistées.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<Project?>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent(),
      builder: (context, projectSnap) {
        final project = projectSnap.data;
        if (projectSnap.hasError) {
          return const _EmptyHome(title: 'Accueil indisponible', message: 'Impossible de lire le projet actif.');
        }
        if (project == null) {
          return const _EmptyHome(title: 'Aucun projet actif', message: 'Créez ou sélectionnez un projet pour commencer.');
        }
        return StreamBuilder<List<Stage>>(
          stream: ref.watch(stageRepositoryProvider).watchByProject(project.id),
          builder: (context, stageSnap) {
            final stages = stageSnap.data ?? const <Stage>[];
            final stageIds = stages.map((s) => s.id).toSet();
            final current = stages.where((s) => s.id == project.currentStageId).firstOrNull
                ?? stages.where((s) => s.status == StageStatus.inProgress).firstOrNull;
            return StreamBuilder<List<Task>>(
              stream: ref.watch(taskRepositoryProvider).watchAll(),
              builder: (context, taskSnap) {
                final tasks = (taskSnap.data ?? const <Task>[]).where((t) => stageIds.contains(t.stageId)).toList();
                final done = tasks.where((t) => t.status == TaskStatus.done).length;
                final todo = tasks.where((t) => t.status == TaskStatus.todo).length;
                final active = tasks.where((t) => t.status == TaskStatus.inProgress).length;
                final blocked = tasks.where((t) => t.status == TaskStatus.blocked).toList();
                final progress = tasks.isEmpty ? 0.0 : done / tasks.length;
                final actions = [...blocked, ...tasks.where((t) => t.status == TaskStatus.todo)]
                  ..sort((a, b) => _rank(a).compareTo(_rank(b)));
                return StreamBuilder<List<Member>>(
                  stream: ref.watch(memberRepositoryProvider).watchByProject(project.id),
                  builder: (context, memberSnap) => StreamBuilder<List<JournalEntry>>(
                    stream: ref.watch(journalRepositoryProvider).watchByProject(project.id, limit: 5),
                    builder: (context, journalSnap) => _Dashboard(
                      project: project, stages: stages, current: current,
                      taskCount: tasks.length, done: done, todo: todo, active: active,
                      blocked: blocked, progress: progress, actions: actions.take(5).toList(),
                      members: memberSnap.data ?? const [],
                      journal: journalSnap.data ?? const [],
                      loading: stageSnap.data == null || taskSnap.data == null,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  static int _rank(Task task) {
    final statusRank = task.status == TaskStatus.blocked ? -5 : 0;
    final priorityRank = switch (task.priority) {
      TaskPriority.urgent => 0,
      TaskPriority.high => 1,
      TaskPriority.normal => 2,
      TaskPriority.low => 3,
    };
    return statusRank + priorityRank;
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.project, required this.stages, required this.current,
    required this.taskCount, required this.done, required this.todo, required this.active,
    required this.blocked, required this.progress, required this.actions,
    required this.members, required this.journal, required this.loading});

  final Project project;
  final List<Stage> stages;
  final Stage? current;
  final int taskCount, done, todo, active;
  final List<Task> blocked, actions;
  final double progress;
  final List<Member> members;
  final List<JournalEntry> journal;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final stagesDone = stages.where((s) => s.status == StageStatus.completed).length;
    return ColoredBox(
      color: AppColors.contentSurface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.xl),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Espace projet', style: AppText.caption),
                  const SizedBox(height: 4),
                  Text(project.name, style: AppText.display),
                  if (project.problem.isNotEmpty) Text(project.problem, style: AppText.body.copyWith(color: AppColors.ink500)),
                ])),
                AppButton(label: 'Feuille de route', icon: AppIcons.roadmap,
                  variant: AppButtonVariant.secondary, onPressed: () => context.go('/roadmap')),
              ]),
              const SizedBox(height: AppSpace.xl),
              Text('Vue d’ensemble', style: AppText.heading),
              const SizedBox(height: AppSpace.md),
              LayoutBuilder(builder: (context, c) {
                final columns = c.maxWidth >= 760 ? 4 : 2;
                final width = (c.maxWidth - (columns - 1) * AppSpace.md) / columns;
                return Wrap(spacing: AppSpace.md, runSpacing: AppSpace.md, children: [
                  SizedBox(width: width, child: _Metric('Progression', (progress * 100).round().toString() + ' %', done.toString() + ' / ' + taskCount.toString() + ' tâches terminées', Icons.trending_up)),
                  SizedBox(width: width, child: _Metric('À traiter', todo.toString(), 'Tâches à faire', Icons.radio_button_unchecked)),
                  SizedBox(width: width, child: _Metric('En cours', active.toString(), 'Tâches actives', Icons.play_circle_outline)),
                  SizedBox(width: width, child: _Metric('Bloquées', blocked.length.toString(), 'Nécessitent une décision', Icons.block, warning: blocked.isNotEmpty)),
                ]);
              }),
              const SizedBox(height: AppSpace.xl),
              LayoutBuilder(builder: (context, c) {
                final main = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _Panel(title: 'Étape actuelle', action: TextButton(onPressed: () => context.go('/roadmap'), child: const Text('Ouvrir la roadmap')),
                    child: current == null ? const _Hint('Aucune étape active. Configurez la feuille de route.')
                    : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Container(width: 30, height: 30, alignment: Alignment.center,
                          decoration: const BoxDecoration(color: AppColors.ink950, shape: BoxShape.circle),
                          child: Text(current!.order.toString(), style: AppText.uiStrong.copyWith(color: AppColors.paper))),
                        const SizedBox(width: AppSpace.md),
                        Expanded(child: Text(current!.name, style: AppText.title)),
                        StatusPill(label: current!.status == StageStatus.inProgress ? 'En cours' : current!.status == StageStatus.completed ? 'Terminée' : 'À venir'),
                      ]),
                      const SizedBox(height: AppSpace.md),
                      Text(current!.objective, style: AppText.body),
                      if (current!.passCondition.isNotEmpty) ...[
                        const SizedBox(height: AppSpace.md),
                        Text('CONDITION DE PASSAGE', style: AppText.caption),
                        Text(current!.passCondition, style: AppText.ui),
                      ],
                      const SizedBox(height: AppSpace.lg),
                      Row(children: [
                        Expanded(child: AppProgressBar(value: progress.clamp(0.0, 1.0))),
                        const SizedBox(width: AppSpace.md),
                        Text(stagesDone.toString() + '/' + stages.length.toString() + ' étapes', style: AppText.caption),
                      ]),
                    ])),
                  const SizedBox(height: AppSpace.md),
                  _Panel(title: 'Prochaines actions', action: TextButton(onPressed: () => context.go('/roadmap'), child: const Text('Toutes les tâches')),
                    child: actions.isEmpty ? const _Hint('Aucune action en attente.')
                    : Column(children: [
                      for (var i = 0; i < actions.length; i++) ...[
                        if (i > 0) const Divider(height: 1, color: AppColors.ink100),
                        _TaskLine(task: actions[i]),
                      ],
                    ])),
                ]);
                final side = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  _Panel(title: 'Équipe', action: TextButton(onPressed: () => context.go('/team'), child: const Text('Voir l’équipe')),
                    child: members.isEmpty ? const _Hint('Aucun membre enregistré.')
                    : Column(children: [
                      for (final member in members.take(6))
                        Padding(padding: const EdgeInsets.only(bottom: AppSpace.md), child: Row(children: [
                          AppAvatar(name: member.name, colorIndex: member.avatarColorIndex, size: 32),
                          const SizedBox(width: AppSpace.md),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(member.name, style: AppText.uiStrong), Text(member.role, style: AppText.caption),
                          ])),
                          if (member.isOnPause) const StatusPill(label: 'En pause'),
                        ])),
                    ])),
                  const SizedBox(height: AppSpace.md),
                  _Panel(title: 'Journal récent', action: TextButton(onPressed: () => context.go('/journal'), child: const Text('Tout voir')),
                    child: journal.isEmpty ? const _Hint('Les décisions et avancées apparaîtront ici.')
                    : Column(children: [
                      for (var i = 0; i < journal.length; i++) ...[
                        if (i > 0) const Divider(height: 1, color: AppColors.ink100),
                        Padding(padding: const EdgeInsets.symmetric(vertical: AppSpace.sm), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Icon(Icons.history, size: 16, color: AppColors.ink500),
                          const SizedBox(width: AppSpace.md),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(journal[i].title, style: AppText.uiStrong),
                            Text(journal[i].summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.caption),
                          ])),
                        ])),
                      ],
                    ])),
                ]);
                if (c.maxWidth < 800) return Column(children: [main, const SizedBox(height: AppSpace.md), side]);
                return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(flex: 3, child: main), const SizedBox(width: AppSpace.md), Expanded(flex: 2, child: side),
                ]);
              }),
              if (loading) ...[const SizedBox(height: AppSpace.md), const LinearProgressIndicator(minHeight: 2)],
            ]),
          ),
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value, this.detail, this.icon, {this.warning = false});
  final String label, value, detail;
  final IconData icon;
  final bool warning;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpace.lg),
    decoration: BoxDecoration(color: AppColors.paper, border: Border.all(color: AppColors.ink200), borderRadius: BorderRadius.circular(AppRadius.md)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [Icon(icon, size: 17, color: warning ? AppColors.danger600 : AppColors.ink500), const SizedBox(width: AppSpace.sm), Expanded(child: Text(label, style: AppText.caption))]),
      const SizedBox(height: AppSpace.md),
      Text(value, style: AppText.title.copyWith(color: warning ? AppColors.danger600 : AppColors.ink950)),
      Text(detail, style: AppText.caption, maxLines: 2, overflow: TextOverflow.ellipsis),
    ]),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child, this.action});
  final String title;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpace.lg),
    decoration: BoxDecoration(color: AppColors.paper, border: Border.all(color: AppColors.ink200), borderRadius: BorderRadius.circular(AppRadius.md)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [Expanded(child: Text(title, style: AppText.heading)), if (action != null) action!]),
      const SizedBox(height: AppSpace.md), child,
    ]),
  );
}

class _TaskLine extends StatelessWidget {
  const _TaskLine({required this.task});
  final Task task;
  @override
  Widget build(BuildContext context) {
    final blocked = task.status == TaskStatus.blocked;
    return Padding(padding: const EdgeInsets.symmetric(vertical: AppSpace.sm), child: Row(children: [
      Icon(blocked ? Icons.block : Icons.circle_outlined, size: 17, color: blocked ? AppColors.danger600 : AppColors.ink400),
      const SizedBox(width: AppSpace.md),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(task.title, style: AppText.uiStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(blocked ? 'Bloquée · ' + (task.blockedReason ?? 'Motif non précisé') : 'À planifier', style: AppText.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
      ])),
      if (task.priority == TaskPriority.urgent || task.priority == TaskPriority.high) const StatusPill(label: 'Prioritaire'),
    ]));
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
    child: Text(message, style: AppText.ui.copyWith(color: AppColors.ink500)),
  );
}

class _EmptyHome extends StatelessWidget {
  const _EmptyHome({required this.title, required this.message});
  final String title, message;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(AppSpace.xl),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.dashboard_outlined, size: 36, color: AppColors.ink400),
      const SizedBox(height: AppSpace.md),
      Text(title, style: AppText.title),
      const SizedBox(height: AppSpace.sm),
      Text(message, style: AppText.body.copyWith(color: AppColors.ink500), textAlign: TextAlign.center),
    ]),
  ));
}
