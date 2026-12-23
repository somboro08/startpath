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

class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  JournalKind? _kindFilter;
  bool _milestonesOnly = false;
  String? _error;

  Future<void> _addNote() async {
    final titleCtrl = TextEditingController();
    final summaryCtrl = TextEditingController();

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: FormWindowScaffold(
            title: 'Note ou événement marquant',
            submitLabel: 'Ajouter',
            onSubmit: () async {
              final title = titleCtrl.text.trim();
              if (title.isEmpty) {
                return const Failure('Le titre est obligatoire.');
              }
              return Result.guard(() async {
                final project = await ref.read(projectRepositoryProvider).getCurrent();
                if (project == null) throw StateError('Aucun projet actif.');
                final clock = ref.read(clockProvider);
                await ref.read(journalRepositoryProvider).add(JournalEntry(
                      id: _uuid.v4(),
                      kind: JournalKind.decision,
                      title: title,
                      summary: summaryCtrl.text.trim(),
                      projectId: project.id,
                      occurredAt: clock.now(),
                    ));
              }, fallback: 'Impossible d\'ajouter l\'entrée.');
            },
            child: Column(
              children: [
                AppTextField(
                  controller: titleCtrl,
                  label: 'Titre',
                  hint: 'Ex. Premier client rencontré',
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

    titleCtrl.dispose();
    summaryCtrl.dispose();

    if (result != null && mounted) {
      result.when(
        success: (_) {
          setState(() => _error = null);
          AppToast.show(context, message: 'Entrée ajoutée');
        },
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(projectRepositoryProvider);
    final journal = ref.watch(journalRepositoryProvider);
    return StreamBuilder<List<JournalEntry>>(
      stream: projects.watchCurrent().asyncExpand((project) => project == null
          ? Stream<List<JournalEntry>>.value(const [])
          : journal.watchByProject(project.id, limit: 200)),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: InlineBanner(
              isError: true,
              message: 'Journal indisponible.',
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
            child: AppSkeletonText(lines: 5),
          );
        }

        var entries = snap.data!;
        if (_kindFilter != null) {
          entries = entries.where((e) => e.kind == _kindFilter).toList();
        }
        if (_milestonesOnly) {
          entries = entries
              .where((e) =>
                  e.kind == JournalKind.stagePassed ||
                  e.kind == JournalKind.initiative ||
                  e.kind == JournalKind.decision)
              .toList();
        }

        final dateFmt = DateFormat.yMMMd('fr');

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  Text(AppStrings.journal, style: AppText.title),
                  const Spacer(),
                  AppChip(
                    label: 'Parcours',
                    selected: _milestonesOnly,
                    onTap: () =>
                        setState(() => _milestonesOnly = !_milestonesOnly),
                  ),
                  const SizedBox(width: 8),
                  AppButton(
                    label: 'Ajouter une note',
                    variant: AppButtonVariant.dark,
                    icon: AppIcons.add,
                    onPressed: _addNote,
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
                    selected: _kindFilter == null,
                    onTap: () => setState(() => _kindFilter = null),
                  ),
                  const SizedBox(width: 6),
                  for (final k in [
                    JournalKind.taskDone,
                    JournalKind.stagePassed,
                    JournalKind.decision,
                    JournalKind.document,
                    JournalKind.initiative,
                    JournalKind.pause,
                  ]) ...[
                    AppChip(
                      label: _kindLabel(k),
                      selected: _kindFilter == k,
                      onTap: () => setState(() => _kindFilter = k),
                    ),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: InlineBanner(isError: true, message: _error!),
              ),
            Expanded(
              child: entries.isEmpty
                  ? const EmptyState(
                      title: 'Journal vide',
                      message:
                          'Les actions de l\'équipe apparaîtront ici automatiquement.',
                    )
                  : ListView(
                      padding: const EdgeInsets.all(24),
                      children: [
                        AppTimeline(
                          entries: entries
                              .map(
                                (e) => TimelineEntry(
                                  id: e.id,
                                  dateLabel: dateFmt.format(e.occurredAt),
                                  title: e.title,
                                  summary: e.summary,
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }

  String _kindLabel(JournalKind k) => switch (k) {
        JournalKind.taskDone => 'Tâches',
        JournalKind.stagePassed => 'Étapes',
        JournalKind.decision => 'Décisions',
        JournalKind.document => 'Documents',
        JournalKind.initiative => 'Initiatives',
        JournalKind.pause => 'Pauses',
        JournalKind.workshop => 'Ateliers',
        JournalKind.contact => 'Contacts',
      };
}
