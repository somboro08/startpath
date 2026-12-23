import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../shared/shared.dart';
import '../../shared/scaffolds/form_window_scaffold.dart';

const _uuid = Uuid();

const _defaultSections = [
  'contexte',
  'problème',
  'solution',
  'marché',
  'équipe',
  'besoin',
];

String _dossierKindLabel(DossierKind k) => switch (k) {
      DossierKind.callForProjects => 'Appel à projets',
      DossierKind.grant => 'Subvention',
      DossierKind.investor => 'Investisseur',
      DossierKind.contest => 'Concours',
      DossierKind.program => 'Programme',
    };

class DossiersScreen extends ConsumerStatefulWidget {
  const DossiersScreen({super.key});

  @override
  ConsumerState<DossiersScreen> createState() => _DossiersScreenState();
}

class _DossiersScreenState extends ConsumerState<DossiersScreen> {
  String? _selectedId;
  String? _error;
  String? _editingSection;
  final _sectionCtrl = TextEditingController();

  @override
  void dispose() {
    _sectionCtrl.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final nameCtrl = TextEditingController();
    var kind = DossierKind.callForProjects;
    var deadline = DateTime.now().add(const Duration(days: 30));

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return Dialog(
              child: FormWindowScaffold(
                title: 'Nouveau dossier',
                submitLabel: 'Créer',
                onSubmit: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) {
                    return const Failure('Le destinataire est obligatoire.');
                  }
                  return Result.guard(() async {
                    final project = await ref.read(projectRepositoryProvider).getCurrent();
                    if (project == null) throw StateError('Aucun projet actif.');
                    final sections = {
                      for (final k in _defaultSections) k: '',
                    };
                    await ref.read(dossierRepositoryProvider).save(Dossier(
                          id: _uuid.v4(),
                          projectId: project.id,
                          kind: kind,
                          targetName: name,
                          deadline: deadline,
                          sections: sections,
                          sourceEntries: const [],
                        ));
                  }, fallback: 'Création du dossier impossible.');
                },
                child: Column(
                  children: [
                    AppSelect<DossierKind>(
                      label: 'Type',
                      value: kind,
                      items: DossierKind.values,
                      itemLabel: _dossierKindLabel,
                      onChanged: (v) {
                        if (v != null) setLocal(() => kind = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: nameCtrl,
                      label: 'Destinataire / programme',
                      hint: 'Ex. BPI, concours régional…',
                    ),
                    const SizedBox(height: 12),
                    AppDatePicker(
                      label: 'Échéance',
                      value: deadline,
                      onChanged: (d) {
                        if (d != null) setLocal(() => deadline = d);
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

    nameCtrl.dispose();
    if (result != null && mounted) {
      result.when(
        success: (_) {
          setState(() => _error = null);
          AppToast.show(context, message: 'Dossier créé');
        },
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  Future<void> _generateSection(Dossier dossier, String key) async {
    final result = await Result.guard(() async {
      final gen = ref.read(generationServiceProvider);
      final project = await ref.read(projectRepositoryProvider).getCurrent();
      final draft = await gen.generateDossierSection(
        sectionKey: key,
        factIds: [
          if (project != null) project.problem,
          if (project != null) project.targetAudience,
          if (project != null) project.name,
        ],
      );
      final sections = Map<String, String>.from(dossier.sections);
      sections[key] =
          'Brouillon — à valider :\n${draft.content}';
      await ref.read(dossierRepositoryProvider).save(Dossier(
            id: dossier.id,
            projectId: dossier.projectId,
            kind: dossier.kind,
            targetName: dossier.targetName,
            deadline: dossier.deadline,
            sections: sections,
            sourceEntries: dossier.sourceEntries,
          ));
    }, fallback: 'Génération de section impossible.');

    if (!mounted) return;
    result.when(
      success: (_) =>
          AppToast.show(context, message: 'Brouillon généré — à valider'),
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _saveSection(Dossier dossier, String key, String text) async {
    final result = await Result.guard(() async {
      final sections = Map<String, String>.from(dossier.sections);
      sections[key] = text;
      await ref.read(dossierRepositoryProvider).save(Dossier(
            id: dossier.id,
            projectId: dossier.projectId,
            kind: dossier.kind,
            targetName: dossier.targetName,
            deadline: dossier.deadline,
            sections: sections,
            sourceEntries: dossier.sourceEntries,
          ));
    }, fallback: 'Enregistrement impossible.');

    if (!mounted) return;
    result.when(
      success: (_) {
        setState(() => _editingSection = null);
        AppToast.show(context, message: 'Section enregistrée');
      },
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _exportPath() async {
    final result = await Result.guard(() async {
      final project = await ref.read(projectRepositoryProvider).getCurrent();
      final entries = await ref
          .read(journalRepositoryProvider)
          .watchAll(limit: 100)
          .first;
      final export = ref.read(exportServiceProvider);
      return export.exportJournalPath(
        projectName: project?.name ?? 'projet',
        entries: entries
            .map((e) => {
                  'title': e.title,
                  'summary': e.summary,
                  'date': e.occurredAt.toIso8601String(),
                })
            .toList(),
      );
    }, fallback: 'Export du parcours impossible.');

    if (!mounted) return;
    result.when(
      success: (file) => AppToast.show(
        context,
        message: 'Export parcours simulé : ${file.filename}',
      ),
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _exportMentorPack() async {
    final result = await Result.guard(() async {
      final project = await ref.read(projectRepositoryProvider).getCurrent();
      if (project == null) {
        throw StateError('Aucun projet');
      }
      final export = ref.read(exportServiceProvider);
      // Compose path export as mentor pack placeholder
      final entries = await ref
          .read(journalRepositoryProvider)
          .watchAll(limit: 50)
          .first;
      return export.exportJournalPath(
        projectName: '${project.name}_mentor',
        entries: [
          {
            'title': 'Projet',
            'summary': '${project.name} — ${project.problem}',
            'date': project.createdAt.toIso8601String(),
          },
          ...entries.map((e) => {
                'title': e.title,
                'summary': e.summary,
                'date': e.occurredAt.toIso8601String(),
              }),
        ],
      );
    }, fallback: 'Pack mentor impossible.');

    if (!mounted) return;
    result.when(
      success: (file) => AppToast.show(
        context,
        message: 'Pack mentor simulé : ${file.filename}',
      ),
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat.yMMMd('fr');

    return StreamBuilder<List<Dossier>>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent().asyncExpand(
        (project) => project == null
            ? Stream<List<Dossier>>.value(const [])
            : ref.watch(dossierRepositoryProvider).watchByProject(project.id),
      ),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: InlineBanner(
              isError: true,
              message: 'Dossiers indisponibles.',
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
        if (!snap.hasData) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: AppSkeletonText(lines: 3),
          );
        }

        final dossiers = snap.data!;
        final selected = dossiers.cast<Dossier?>().firstWhere(
              (d) => d?.id == _selectedId,
              orElse: () => dossiers.isNotEmpty ? dossiers.first : null,
            );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  Text('Dossiers & exports', style: AppText.title),
                  const Spacer(),
                  AppButton(
                    label: 'Export parcours',
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.small,
                    onPressed: _exportPath,
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    label: 'Pack mentor',
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.small,
                    onPressed: _exportMentorPack,
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    label: 'Nouveau dossier',
                    variant: AppButtonVariant.dark,
                    icon: AppIcons.add,
                    onPressed: _create,
                  ),
                ],
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: InlineBanner(isError: true, message: _error!),
              ),
            Expanded(
              child: dossiers.isEmpty
                  ? EmptyState(
                      title: 'Aucun dossier',
                      message:
                          'Préparez un dossier d\'appel, subvention ou investisseur.',
                      actionLabel: 'Nouveau dossier',
                      onAction: _create,
                    )
                  : SplitListDetail(
                      list: AppListView<Dossier>(
                        items: dossiers,
                        selectedId: selected?.id,
                        idOf: (d) => d.id,
                        onSelect: (d) => setState(() {
                          _selectedId = d.id;
                          _editingSection = null;
                        }),
                        itemBuilder: (context, d, sel) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.targetName,
                                  style: AppText.ui,
                                  overflow: TextOverflow.ellipsis),
                              Text(
                                '${_dossierKindLabel(d.kind)} · ${dateFmt.format(d.deadline)}',
                                style: AppText.caption
                                    .copyWith(color: AppColors.ink500),
                              ),
                            ],
                          );
                        },
                      ),
                      detail: selected == null
                          ? const SizedBox.shrink()
                          : _DossierDetail(
                              dossier: selected,
                              editingSection: _editingSection,
                              sectionCtrl: _sectionCtrl,
                              onEdit: (key) {
                                setState(() {
                                  _editingSection = key;
                                  _sectionCtrl.text =
                                      selected.sections[key] ?? '';
                                });
                              },
                              onSave: (key) => _saveSection(
                                  selected, key, _sectionCtrl.text),
                              onCancel: () =>
                                  setState(() => _editingSection = null),
                              onGenerate: (key) =>
                                  _generateSection(selected, key),
                            ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _DossierDetail extends StatelessWidget {
  const _DossierDetail({
    required this.dossier,
    required this.editingSection,
    required this.sectionCtrl,
    required this.onEdit,
    required this.onSave,
    required this.onCancel,
    required this.onGenerate,
  });

  final Dossier dossier;
  final String? editingSection;
  final TextEditingController sectionCtrl;
  final ValueChanged<String> onEdit;
  final ValueChanged<String> onSave;
  final VoidCallback onCancel;
  final ValueChanged<String> onGenerate;

  @override
  Widget build(BuildContext context) {
    final dateFmt = DateFormat.yMMMd('fr');
    final filled = dossier.sections.values
        .where((v) => v.trim().isNotEmpty)
        .length;

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(dossier.targetName, style: AppText.title),
        const SizedBox(height: 4),
        Text(
          '${_dossierKindLabel(dossier.kind)} · échéance ${dateFmt.format(dossier.deadline)}',
          style: AppText.caption.copyWith(color: AppColors.ink500),
        ),
        const SizedBox(height: 8),
        Text(
          '$filled / ${dossier.sections.length} sections remplies',
          style: AppText.ui,
        ),
        const SizedBox(height: 4),
        AppProgressBar(
          value: dossier.sections.isEmpty
              ? 0
              : filled / dossier.sections.length,
        ),
        const SizedBox(height: 20),
        for (final entry in dossier.sections.entries) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  entry.key[0].toUpperCase() + entry.key.substring(1),
                  style: AppText.heading,
                ),
              ),
              AppButton(
                label: 'Générer',
                variant: AppButtonVariant.discrete,
                size: AppButtonSize.small,
                onPressed: () => onGenerate(entry.key),
              ),
            ],
          ),
          const SizedBox(height: 6),
          if (editingSection == entry.key) ...[
            AppTextArea(
              controller: sectionCtrl,
              minLines: 4,
              maxLines: 10,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: AppStrings.cancel,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  onPressed: onCancel,
                ),
                const SizedBox(width: 8),
                AppButton(
                  label: AppStrings.save,
                  variant: AppButtonVariant.primary,
                  size: AppButtonSize.small,
                  onPressed: () => onSave(entry.key),
                ),
              ],
            ),
          ] else
            AppPressable(
              onTap: () => onEdit(entry.key),
              child: Text(
                entry.value.trim().isEmpty
                    ? 'Cliquer pour éditer…'
                    : entry.value,
                style: AppText.ui.copyWith(
                  color: entry.value.trim().isEmpty
                      ? AppColors.ink400
                      : AppColors.ink900,
                ),
              ),
            ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}
