import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/result/result.dart';
import '../../data/providers.dart';
import '../../design/design.dart';
import '../../domain/entities/entities.dart';
import '../../domain/enums/enums.dart';
import '../../shared/shared.dart';
import '../../shared/scaffolds/form_window_scaffold.dart';

const _uuid = Uuid();

class ProjectMemoryScreen extends ConsumerStatefulWidget {
  const ProjectMemoryScreen({super.key});

  @override
  ConsumerState<ProjectMemoryScreen> createState() => _ProjectMemoryScreenState();
}

class _ProjectMemoryScreenState extends ConsumerState<ProjectMemoryScreen> {
  ProjectMemoryKind? _filter;
  String? _error;

  String _kindLabel(ProjectMemoryKind kind) => switch (kind) {
    ProjectMemoryKind.decision => 'Décision',
    ProjectMemoryKind.learning => 'Apprentissage',
    ProjectMemoryKind.insight => 'Observation',
  };

  Future<void> _edit(Project project, [ProjectMemoryEntry? entry]) async {
    final title = TextEditingController(text: entry?.title ?? '');
    final content = TextEditingController(text: entry?.content ?? '');
    final contextCtrl = TextEditingController(text: entry?.context ?? '');
    final tags = TextEditingController(text: entry?.tags.join(', ') ?? '');
    var kind = entry?.kind ?? ProjectMemoryKind.learning;

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, local) => Dialog(
          child: FormWindowScaffold(
            title: entry == null ? 'Ajouter à la mémoire du projet' : 'Modifier la connaissance',
            submitLabel: entry == null ? 'Enregistrer' : 'Mettre à jour',
            onSubmit: () async {
              final name = title.text.trim();
              final body = content.text.trim();
              if (name.isEmpty) return const Failure('Le titre est obligatoire.');
              if (body.isEmpty) return const Failure('Décrivez la décision ou l’apprentissage.');
              return Result.guard(() async {
                final now = ref.read(clockProvider).now();
                final value = ProjectMemoryEntry(
                  id: entry?.id ?? _uuid.v4(),
                  projectId: project.id,
                  kind: kind,
                  title: name,
                  content: body,
                  context: contextCtrl.text.trim().isEmpty ? null : contextCtrl.text.trim(),
                  tags: tags.text.split(',').map((v) => v.trim()).where((v) => v.isNotEmpty).toSet().toList(),
                  relatedEntityType: entry?.relatedEntityType,
                  relatedEntityId: entry?.relatedEntityId,
                  createdAt: entry?.createdAt ?? now,
                  updatedAt: now,
                );
                await ref.read(projectMemoryRepositoryProvider).save(value);
                await ref.read(journalRepositoryProvider).add(JournalEntry(
                  id: _uuid.v4(),
                  projectId: project.id,
                  kind: JournalKind.decision,
                  title: entry == null ? 'Mémoire ajoutée : ${value.title}' : 'Mémoire mise à jour : ${value.title}',
                  summary: value.content,
                  linkedEntityType: 'project_memory',
                  linkedEntityId: value.id,
                  occurredAt: now,
                ));
              }, fallback: 'Impossible d’enregistrer cette connaissance.');
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSelect<ProjectMemoryKind>(
                  label: 'Type',
                  value: kind,
                  items: ProjectMemoryKind.values,
                  itemLabel: _kindLabel,
                  onChanged: (value) => local(() => kind = value ?? ProjectMemoryKind.learning),
                ),
                const SizedBox(height: 12),
                AppTextField(controller: title, label: 'Titre', hint: 'Ex. Priorité au segment des petits commerces'),
                const SizedBox(height: 12),
                AppTextArea(controller: content, label: 'Décision ou apprentissage', minLines: 4, maxLines: 8),
                const SizedBox(height: 12),
                AppTextArea(controller: contextCtrl, label: 'Contexte et justification (facultatif)', minLines: 2, maxLines: 4),
                const SizedBox(height: 12),
                AppTextField(controller: tags, label: 'Mots-clés', hint: 'marché, produit, équipe'),
              ],
            ),
          ),
        ),
      ),
    );

    title.dispose();
    content.dispose();
    contextCtrl.dispose();
    tags.dispose();

    if (!mounted || result == null) return;
    result.when(
      success: (_) {
        setState(() => _error = null);
        AppToast.show(context, message: entry == null ? 'Connaissance enregistrée' : 'Connaissance mise à jour');
      },
      failure: (message, _) => setState(() => _error = message),
    );
  }

  Future<void> _delete(ProjectMemoryEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette connaissance ?'),
        content: Text('« ${entry.title} » sera retirée de la mémoire du projet.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(projectMemoryRepositoryProvider).delete(entry.id);
    if (mounted) AppToast.show(context, message: 'Entrée supprimée');
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Project?>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent(),
      builder: (context, projectSnap) {
        final project = projectSnap.data;
        if (project == null) {
          return const EmptyState(title: 'Aucun projet actif', message: 'La mémoire est propre à chaque projet.');
        }
        return StreamBuilder<List<ProjectMemoryEntry>>(
          stream: ref.watch(projectMemoryRepositoryProvider).watchByProject(project.id),
          builder: (context, snap) {
            if (snap.hasError) {
              return const Center(child: InlineBanner(isError: true, message: 'Mémoire du projet indisponible.'));
            }
            if (!snap.hasData) {
              return const Padding(padding: EdgeInsets.all(24), child: AppSkeletonText(lines: 5));
            }
            final all = snap.data!;
            final entries = _filter == null ? all : all.where((e) => e.kind == _filter).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Mémoire du projet', style: AppText.title),
                      Text('Décisions, apprentissages et observations conservés dans le temps.', style: AppText.caption.copyWith(color: AppColors.ink500)),
                    ])),
                    AppButton(label: 'Ajouter', variant: AppButtonVariant.dark, icon: AppIcons.add, onPressed: () => _edit(project)),
                  ]),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(children: [
                    AppChip(label: 'Tout', selected: _filter == null, onTap: () => setState(() => _filter = null)),
                    const SizedBox(width: 6),
                    for (final kind in ProjectMemoryKind.values) ...[
                      AppChip(label: _kindLabel(kind), selected: _filter == kind, onTap: () => setState(() => _filter = kind)),
                      const SizedBox(width: 6),
                    ],
                  ]),
                ),
                if (_error != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: InlineBanner(isError: true, message: _error!)),
                Expanded(
                  child: entries.isEmpty
                    ? EmptyState(
                        title: all.isEmpty ? 'La mémoire est encore vide' : 'Aucune entrée dans cette catégorie',
                        message: all.isEmpty ? 'Conservez ici les décisions importantes, les apprentissages et les observations de votre équipe.' : 'Essayez un autre filtre.',
                        actionLabel: all.isEmpty ? 'Ajouter une première entrée' : null,
                        onAction: all.isEmpty ? () => _edit(project) : null,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(24),
                        itemCount: entries.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final entry = entries[index];
                          return AppCard(
                            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(entry.title, style: AppText.uiStrong),
                                const SizedBox(height: 4),
                                Text('${_kindLabel(entry.kind)} · ${DateFormat.yMMMd('fr').format(entry.updatedAt)}', style: AppText.caption.copyWith(color: AppColors.ink500)),
                                const SizedBox(height: 8),
                                Text(entry.content, style: AppText.body),
                                if ((entry.context ?? '').isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Text('Contexte : ${entry.context}', style: AppText.caption),
                                ],
                                if (entry.tags.isNotEmpty) ...[
                                  const SizedBox(height: 8),
                                  Wrap(spacing: 6, runSpacing: 4, children: entry.tags.map((tag) => AppChip(label: tag, selected: false)).toList()),
                                ],
                              ])),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') _edit(project, entry);
                                  if (value == 'delete') _delete(entry);
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(value: 'edit', child: Text('Modifier')),
                                  PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                                ],
                              ),
                            ]),
                          );
                        },
                      ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
