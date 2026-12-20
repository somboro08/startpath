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
import '../../shared/shared.dart';
import '../../shared/scaffolds/form_window_scaffold.dart';

const _uuid = Uuid();

/// Liste des initiatives du projet (toutes étapes) + création.
class InitiativesScreen extends ConsumerStatefulWidget {
  const InitiativesScreen({super.key, this.stageId});

  final String? stageId;

  @override
  ConsumerState<InitiativesScreen> createState() => _InitiativesScreenState();
}

class _InitiativesScreenState extends ConsumerState<InitiativesScreen> {
  String? _selectedId;
  String? _error;
  InitiativeStatus? _statusFilter;

  Future<void> _create() async {
    final titleCtrl = TextEditingController();
    var kind = InitiativeKind.participate;
    String? stageId = widget.stageId;

    final project = await ref.read(projectRepositoryProvider).getCurrent();
    if (project == null) {
      setState(() => _error = 'Aucun projet chargé.');
      return;
    }
    final stages =
        await ref.read(stageRepositoryProvider).listByProject(project.id);
    stageId ??= project.currentStageId;
    if (!mounted) return;

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return Dialog(
              child: FormWindowScaffold(
                title: 'Nouvelle initiative',
                submitLabel: 'Créer',
                onSubmit: () async {
                  final title = titleCtrl.text.trim();
                  if (title.isEmpty) {
                    return const Failure('Le titre est obligatoire.');
                  }
                  if (stageId == null || stageId!.isEmpty) {
                    return const Failure('Choisissez une étape.');
                  }
                  return Result.guard(() async {
                    final id = _uuid.v4();
                    await ref.read(initiativeRepositoryProvider).save(
                          Initiative(
                            id: id,
                            stageId: stageId!,
                            kind: kind,
                            title: title,
                            status: InitiativeStatus.preparation,
                          ),
                        );
                    await ref.read(journalRepositoryProvider).add(JournalEntry(
                          id: _uuid.v4(),
                          kind: JournalKind.initiative,
                          title: 'Initiative créée',
                          summary: title,
                          linkedEntityType: 'initiative',
                          linkedEntityId: id,
                          occurredAt: ref.read(clockProvider).now(),
                        ));
                  }, fallback: 'Création impossible.');
                },
                child: Column(
                  children: [
                    AppTextField(
                      controller: titleCtrl,
                      label: 'Titre',
                      hint: 'Ex. Salon AgriTech',
                    ),
                    const SizedBox(height: 12),
                    AppSelect<InitiativeKind>(
                      label: 'Type',
                      value: kind,
                      items: InitiativeKind.values,
                      itemLabel: (k) => k == InitiativeKind.participate
                          ? 'Participer'
                          : 'Organiser',
                      onChanged: (v) {
                        if (v != null) setLocal(() => kind = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    AppSelect<String>(
                      label: 'Étape',
                      value: stageId,
                      items: stages.map((s) => s.id).toList(),
                      itemLabel: (id) => stages
                          .firstWhere((s) => s.id == id,
                              orElse: () => stages.first)
                          .name,
                      onChanged: (v) => setLocal(() => stageId = v),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    titleCtrl.dispose();
    if (result != null && mounted) {
      result.when(
        success: (_) {
          setState(() => _error = null);
          AppToast.show(context, message: 'Initiative créée');
        },
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  Future<void> _launch(Initiative ini) async {
    final result = await Result.guard(() async {
      await ref.read(initiativeRepositoryProvider).save(
            ini.copyWith(status: InitiativeStatus.inProgress),
          );
      await ref.read(journalRepositoryProvider).add(JournalEntry(
            id: _uuid.v4(),
            kind: JournalKind.initiative,
            title: 'Initiative lancée',
            summary: ini.title,
            linkedEntityType: 'initiative',
            linkedEntityId: ini.id,
            occurredAt: ref.read(clockProvider).now(),
          ));
    }, fallback: 'Lancement impossible.');

    if (!mounted) return;
    result.when(
      success: (_) => AppToast.show(context, message: 'Initiative en cours'),
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _completeBilan(Initiative ini) async {
    final benefitCtrl = TextEditingController(text: ini.outcomeBenefit ?? '');
    final impactCtrl = TextEditingController(text: ini.progressImpact ?? '');
    final summaryCtrl = TextEditingController(text: ini.summary ?? '');

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: FormWindowScaffold(
            title: 'Bilan — ${ini.title}',
            submitLabel: 'Enregistrer le bilan',
            onSubmit: () async {
              return Result.guard(() async {
                await ref.read(initiativeRepositoryProvider).save(
                      ini.copyWith(
                        status: InitiativeStatus.completed,
                        outcomeBenefit: benefitCtrl.text.trim(),
                        progressImpact: impactCtrl.text.trim(),
                        summary: summaryCtrl.text.trim(),
                      ),
                    );
                await ref.read(journalRepositoryProvider).add(JournalEntry(
                      id: _uuid.v4(),
                      kind: JournalKind.initiative,
                      title: 'Bilan enregistré',
                      summary: summaryCtrl.text.trim().isEmpty
                          ? ini.title
                          : summaryCtrl.text.trim(),
                      linkedEntityType: 'initiative',
                      linkedEntityId: ini.id,
                      occurredAt: ref.read(clockProvider).now(),
                    ));
              }, fallback: 'Enregistrement du bilan impossible.');
            },
            child: Column(
              children: [
                AppTextArea(
                  controller: benefitCtrl,
                  label: 'Ce que l\'initiative a apporté',
                  minLines: 2,
                  maxLines: 4,
                ),
                const SizedBox(height: 12),
                AppTextArea(
                  controller: impactCtrl,
                  label: 'Avancement du projet',
                  minLines: 2,
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                AppTextArea(
                  controller: summaryCtrl,
                  label: 'Résumé',
                  minLines: 2,
                  maxLines: 4,
                ),
              ],
            ),
          ),
        );
      },
    );

    benefitCtrl.dispose();
    impactCtrl.dispose();
    summaryCtrl.dispose();

    if (result != null && mounted) {
      result.when(
        success: (_) => AppToast.show(context, message: 'Bilan enregistré'),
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
          return _errorBody('Projet indisponible.');
        }
        final project = projectSnap.data;
        if (project == null) {
          return const EmptyState(
            title: 'Aucun projet',
            message: 'Chargez un projet pour gérer les initiatives.',
          );
        }

        // Aggregate initiatives from all stages via stages list
        return StreamBuilder<List<Stage>>(
          stream: ref
              .watch(stageRepositoryProvider)
              .watchByProject(project.id),
          builder: (context, stageSnap) {
            final stages = stageSnap.data ?? const [];
            final stageIds = widget.stageId != null
                ? [widget.stageId!]
                : stages.map((s) => s.id).toList();

            if (stageIds.isEmpty) {
              return const EmptyState(
                title: 'Aucune étape',
                message: 'Créez d\'abord une feuille de route.',
              );
            }

            // Watch first stage and merge — simple approach: parallel streams via FutureBuilder on list
            return FutureBuilder<List<Initiative>>(
              future: _loadAll(stageIds),
              builder: (context, iniSnap) {
                if (iniSnap.hasError) {
                  return _errorBody('Initiatives indisponibles.');
                }
                if (!iniSnap.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: AppSkeletonText(lines: 3),
                  );
                }

                var list = iniSnap.data!;
                if (_statusFilter != null) {
                  list = list
                      .where((i) => i.status == _statusFilter)
                      .toList();
                }

                final selected = list.cast<Initiative?>().firstWhere(
                      (i) => i?.id == _selectedId,
                      orElse: () => list.isNotEmpty ? list.first : null,
                    );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                      child: Row(
                        children: [
                          Text('Initiatives', style: AppText.title),
                          const Spacer(),
                          AppButton(
                            label: 'Nouvelle initiative',
                            variant: AppButtonVariant.dark,
                            icon: AppIcons.add,
                            onPressed: _create,
                          ),
                        ],
                      ),
                    ),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          AppChip(
                            label: 'Tous',
                            selected: _statusFilter == null,
                            onTap: () =>
                                setState(() => _statusFilter = null),
                          ),
                          const SizedBox(width: 6),
                          for (final s in InitiativeStatus.values) ...[
                            AppChip(
                              label: _statusLabel(s),
                              selected: _statusFilter == s,
                              onTap: () =>
                                  setState(() => _statusFilter = s),
                            ),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child:
                            InlineBanner(isError: true, message: _error!),
                      ),
                    Expanded(
                      child: list.isEmpty
                          ? EmptyState(
                              title: 'Aucune initiative',
                              message:
                                  'Créez la première action (salon, challenge, atelier…).',
                              actionLabel: 'Nouvelle initiative',
                              onAction: _create,
                            )
                          : SplitListDetail(
                              list: AppListView<Initiative>(
                                items: list,
                                selectedId: selected?.id,
                                idOf: (i) => i.id,
                                onSelect: (i) =>
                                    setState(() => _selectedId = i.id),
                                itemBuilder: (context, ini, sel) {
                                  return Row(
                                    children: [
                                      Expanded(
                                        child: Text(ini.title,
                                            style: AppText.ui,
                                            overflow:
                                                TextOverflow.ellipsis),
                                      ),
                                      Text(
                                        _statusLabel(ini.status),
                                        style: AppText.caption.copyWith(
                                            color: AppColors.ink500),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              detail: selected == null
                                  ? const SizedBox.shrink()
                                  : _Detail(
                                      initiative: selected,
                                      onLaunch: () => _launch(selected),
                                      onBilan: () =>
                                          _completeBilan(selected),
                                    ),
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

  Future<List<Initiative>> _loadAll(List<String> stageIds) async {
    final repo = ref.read(initiativeRepositoryProvider);
    final all = <Initiative>[];
    for (final id in stageIds) {
      // list via one-shot: watch first event
      final list = await repo.watchByStage(id).first;
      all.addAll(list);
    }
    return all;
  }

  Widget _errorBody(String msg) => Center(
        child: InlineBanner(
          isError: true,
          message: msg,
          actions: [
            AppButton(
              label: AppStrings.retry,
              variant: AppButtonVariant.secondary,
              onPressed: () => setState(() {}),
            ),
          ],
        ),
      );

  String _statusLabel(InitiativeStatus s) => switch (s) {
        InitiativeStatus.preparation => 'Préparation',
        InitiativeStatus.ready => 'Prête',
        InitiativeStatus.inProgress => 'En cours',
        InitiativeStatus.completed => 'Terminée',
        InitiativeStatus.postponed => 'Reportée',
      };
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.initiative,
    required this.onLaunch,
    required this.onBilan,
  });

  final Initiative initiative;
  final VoidCallback onLaunch;
  final VoidCallback onBilan;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(initiative.title, style: AppText.title),
          const SizedBox(height: 4),
          Text(
            initiative.kind == InitiativeKind.participate
                ? 'Participer'
                : 'Organiser',
            style: AppText.caption.copyWith(color: AppColors.ink500),
          ),
          const SizedBox(height: 16),
          if (initiative.why != null) ...[
            Text('Pourquoi', style: AppText.heading),
            Text(initiative.why!, style: AppText.body),
            const SizedBox(height: 12),
          ],
          if (initiative.expectedBenefit != null) ...[
            Text('Apport attendu', style: AppText.heading),
            Text(initiative.expectedBenefit!, style: AppText.body),
            const SizedBox(height: 12),
          ],
          if (initiative.summary != null) ...[
            Text('Résumé', style: AppText.heading),
            Text(initiative.summary!, style: AppText.body),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 16),
          if (initiative.status == InitiativeStatus.preparation ||
              initiative.status == InitiativeStatus.ready)
            AppButton(
              label: 'Lancer l\'initiative',
              variant: AppButtonVariant.primary,
              onPressed: onLaunch,
            ),
          if (initiative.status == InitiativeStatus.inProgress)
            AppButton(
              label: 'Enregistrer le bilan',
              variant: AppButtonVariant.primary,
              onPressed: onBilan,
            ),
        ],
      ),
    );
  }
}
