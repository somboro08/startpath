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
  late final Stream<List<Initiative>> _initiativeStream;

  @override
  void initState() {
    super.initState();
    _initiativeStream = ref.read(initiativeRepositoryProvider).watchAll();
  }

  Future<void> _create() async {
    final titleCtrl = TextEditingController();
    final objectiveCtrl = TextEditingController();
    final targetCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'résultats');
    var priorityScore = 3;
    var strategicFitScore = 3;
    var effortScore = 3;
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
                    final target = targetCtrl.text.trim().isEmpty ? null : double.tryParse(targetCtrl.text.trim().replaceAll(',', '.'));
                    if (targetCtrl.text.trim().isNotEmpty && (target == null || target < 0)) {
                      throw const FormatException('La cible doit être un nombre positif.');
                    }
                    await ref.read(initiativeRepositoryProvider).save(
                          Initiative(
                            id: id,
                            stageId: stageId!,
                            kind: kind,
                            title: title,
                            status: InitiativeStatus.preparation,
                            objective: objectiveCtrl.text.trim().isEmpty ? null : objectiveCtrl.text.trim(),
                            targetValue: target,
                            metricUnit: unitCtrl.text.trim().isEmpty ? null : unitCtrl.text.trim(),
                            priorityScore: priorityScore,
                            strategicFitScore: strategicFitScore,
                            effortScore: effortScore,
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
                    AppTextArea(controller: objectiveCtrl, label: 'Objectif mesurable', hint: 'Quel résultat concret doit produire cette initiative ?', minLines: 2, maxLines: 3),
                    const SizedBox(height: 12),
                    AppTextField(controller: targetCtrl, label: 'Cible chiffrée (facultatif)', hint: 'Ex. 20', keyboardType: const TextInputType.numberWithOptions(decimal: true)),
                    const SizedBox(height: 12),
                    AppTextField(controller: unitCtrl, label: 'Unité de mesure', hint: 'Ex. prospects, ventes, participants'),
                    const SizedBox(height: 12),
                    AppSelect<int>(label: 'Priorité / impact', value: priorityScore, items: [1, 2, 3, 4, 5], itemLabel: (v) => '$v / 5', onChanged: (v) => setLocal(() => priorityScore = v ?? 3)),
                    const SizedBox(height: 8),
                    AppSelect<int>(label: 'Alignement stratégique', value: strategicFitScore, items: [1, 2, 3, 4, 5], itemLabel: (v) => '$v / 5', onChanged: (v) => setLocal(() => strategicFitScore = v ?? 3)),
                    const SizedBox(height: 8),
                    AppSelect<int>(label: 'Effort requis (1 = faible)', value: effortScore, items: [1, 2, 3, 4, 5], itemLabel: (v) => '$v / 5', onChanged: (v) => setLocal(() => effortScore = v ?? 3)),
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

    titleCtrl.dispose(); objectiveCtrl.dispose(); targetCtrl.dispose(); unitCtrl.dispose();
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
    final actualCtrl = TextEditingController(text: ini.actualValue?.toString() ?? '');

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: FormWindowScaffold(
            title: 'Bilan — ${ini.title}',
            submitLabel: 'Enregistrer le bilan',
            onSubmit: () async {
              final actual = actualCtrl.text.trim().isEmpty ? null : double.tryParse(actualCtrl.text.trim().replaceAll(',', '.'));
              if (actualCtrl.text.trim().isNotEmpty && (actual == null || actual < 0)) return const Failure('Le résultat mesuré doit être un nombre positif.');
              return Result.guard(() async {
                await ref.read(initiativeRepositoryProvider).save(
                      ini.copyWith(
                        status: InitiativeStatus.completed,
                        outcomeBenefit: benefitCtrl.text.trim(),
                        progressImpact: impactCtrl.text.trim(),
                        summary: summaryCtrl.text.trim(),
                        actualValue: actual,
                        clearActualValue: actual == null,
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
                if (ini.targetValue != null) Text('Cible : ${ini.targetValue} ${ini.metricUnit ?? ''}', style: AppText.uiStrong),
                AppTextField(controller: actualCtrl, label: 'Résultat obtenu', hint: 'Valeur mesurée', keyboardType: const TextInputType.numberWithOptions(decimal: true)),
                const SizedBox(height: 12),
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
    summaryCtrl.dispose(); actualCtrl.dispose();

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
            return StreamBuilder<List<Initiative>>(
              stream: _initiativeStream,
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

                var list = iniSnap.data!
                    .where((initiative) => stageIds.contains(initiative.stageId))
                    .toList()
                  ..sort((a, b) => b.evaluationScore.compareTo(a.evaluationScore));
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
                                        child: Text('${ini.title} · ${ini.evaluationScore.toStringAsFixed(1)}/5',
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
          if (initiative.objective != null) ...[
            Text('Objectif', style: AppText.heading),
            Text(initiative.objective!, style: AppText.body),
            const SizedBox(height: 12),
          ],
          Text('Évaluation stratégique', style: AppText.heading),
          Text('Score : ${initiative.evaluationScore.toStringAsFixed(1)} / 5', style: AppText.uiStrong),
          Text('Impact ${initiative.priorityScore}/5 · Alignement ${initiative.strategicFitScore}/5 · Effort ${initiative.effortScore}/5', style: AppText.caption),
          if (initiative.targetValue != null) ...[
            const SizedBox(height: 12),
            Text('Indicateur de résultat', style: AppText.heading),
            Text('${initiative.actualValue?.toString() ?? 'Non mesuré'} / ${initiative.targetValue} ${initiative.metricUnit ?? ''}', style: AppText.body),
            if (initiative.actualValue != null && initiative.targetValue! > 0)
              LinearProgressIndicator(value: (initiative.actualValue! / initiative.targetValue!).clamp(0.0, 1.0)),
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
