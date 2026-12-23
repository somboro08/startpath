import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../data/providers.dart';
import '../../../design/design.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/enums/enums.dart';
import '../../../shared/shared.dart';

class WorkshopArchiveScreen extends ConsumerWidget {
  const WorkshopArchiveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StreamBuilder<Project?>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent(),
      builder: (context, projectSnap) {
        final project = projectSnap.data;
        if (project == null) {
          return const EmptyState(
            title: 'Aucun projet actif',
            message: 'Sélectionnez un projet pour consulter ses ateliers sauvegardés.',
          );
        }
        return StreamBuilder<List<WorkshopSession>>(
          stream: ref.watch(workshopRepositoryProvider).watchByProject(project.id),
          builder: (context, snap) {
            if (snap.hasError) {
              return const Center(child: InlineBanner(
                isError: true, message: 'Impossible de charger les ateliers sauvegardés.',
              ));
            }
            if (!snap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: AppSkeletonText(lines: 5),
              );
            }
            final sessions = snap.data!;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                  child: Text('Ateliers sauvegardés', style: AppText.title),
                ),
                Expanded(
                  child: sessions.isEmpty
                    ? const EmptyState(
                        title: 'Aucun atelier sauvegardé',
                        message: 'Les sessions 5 pourquoi et design thinking apparaîtront ici après leur enregistrement.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(24),
                        itemCount: sessions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final session = sessions[index];
                          return AppCard(
                            onTap: () => _showDetails(context, session),
                            child: Row(
                              children: [
                                AppIcon(session.kind == WorkshopKind.fiveWhys
                                  ? AppIcons.flag : AppIcons.idea, size: 22),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(session.title, style: AppText.uiStrong),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${session.kind == WorkshopKind.fiveWhys ? '5 pourquoi' : 'Design thinking'} · ${DateFormat.yMMMd('fr').format(session.createdAt)}',
                                        style: AppText.caption.copyWith(color: AppColors.ink500),
                                      ),
                                      if (session.summary.isNotEmpty)
                                        Text(session.summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.ui),
                                    ],
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value != 'delete') return;
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text('Supprimer cette session ?'),
                                        content: const Text('Cette session sera retirée de la mémoire du projet.'),
                                        actions: [
                                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
                                          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
                                        ],
                                      ),
                                    );
                                    if (confirm == true) {
                                      await ref.read(workshopRepositoryProvider).delete(session.id);
                                    }
                                  },
                                  itemBuilder: (_) => const [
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
      },
    );
  }

  void _showDetails(BuildContext context, WorkshopSession session) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(session.title),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(session.kind == WorkshopKind.fiveWhys ? 'Atelier · 5 pourquoi' : 'Atelier · Design thinking', style: AppText.caption),
                const SizedBox(height: 12),
                for (final entry in session.content.entries)
                  if (entry.value.trim().isNotEmpty) ...[
                    Text(_label(entry.key), style: AppText.uiStrong),
                    const SizedBox(height: 3),
                    Text(entry.value, style: AppText.body),
                    const SizedBox(height: 12),
                  ],
                if (session.linkedTaskId != null)
                  Text('Une tâche a été créée à partir de cette session.', style: AppText.caption),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fermer')),
        ],
      ),
    );
  }

  String _label(String key) {
    if (key == 'problem') return 'Problème';
    if (key == 'rootCause') return 'Cause racine';
    if (key.startsWith('why')) return 'Pourquoi ${key.substring(3)}';
    return switch (key) {
      'empathy' => 'Empathie',
      'definition' => 'Définition',
      'ideation' => 'Idéation',
      'prototype' => 'Prototype',
      'test' => 'Test',
      _ => key,
    };
  }
}
