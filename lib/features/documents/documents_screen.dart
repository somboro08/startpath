import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  String? _selectedId;
  String? _error;
  String _filter = '';

  Future<void> _addDocument() async {
    final nameCtrl = TextEditingController();
    final kindCtrl = TextEditingController(text: 'document');

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: FormWindowScaffold(
            title: 'Ajouter un document',
            submitLabel: 'Ajouter',
            onSubmit: () async {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) {
                return const Failure('Le nom est obligatoire.');
              }
              return Result.guard(() async {
                final clock = ref.read(clockProvider);
                final project =
                    await ref.read(projectRepositoryProvider).getCurrent();
                if (project == null) throw StateError('Aucun projet actif.');
                final doc = Document(
                  id: _uuid.v4(),
                  name: name,
                  kind: kindCtrl.text.trim().isEmpty
                      ? 'document'
                      : kindCtrl.text.trim(),
                  stageId: project.currentStageId,
                  projectId: project.id,
                  versions: [
                    DocumentVersion(
                      id: _uuid.v4(),
                      createdAt: clock.now(),
                      label: 'v1',
                    ),
                  ],
                  recipients: const [],
                  createdBy: 'local',
                );
                await ref.read(documentRepositoryProvider).save(doc);
                await ref.read(journalRepositoryProvider).add(JournalEntry(
                      id: _uuid.v4(),
                      kind: JournalKind.document,
                      title: 'Document ajouté',
                      summary: name,
                      linkedEntityType: 'document',
                      linkedEntityId: doc.id,
                      occurredAt: clock.now(),
                    ));
              }, fallback: 'Impossible d\'ajouter le document.');
            },
            child: Column(
              children: [
                AppTextField(
                  controller: nameCtrl,
                  label: 'Nom',
                  hint: 'Ex. Synthèse entretiens',
                ),
                const SizedBox(height: 12),
                AppSelect<String>(
                  label: 'Type',
                  value: 'document',
                  items: const ['document', 'fichier', 'lien'],
                  onChanged: (v) {
                    if (v != null) kindCtrl.text = v;
                  },
                ),
              ],
            ),
          ),
        );
      },
    );

    nameCtrl.dispose();
    kindCtrl.dispose();

    if (result != null && mounted) {
      result.when(
        success: (_) {
          setState(() => _error = null);
          AppToast.show(context, message: 'Document ajouté');
        },
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Document>>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent().asyncExpand(
        (project) => project == null
            ? Stream<List<Document>>.value(const [])
            : ref.watch(documentRepositoryProvider).watchByProject(project.id),
      ),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: InlineBanner(
              isError: true,
              message: 'Documents indisponibles.',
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
            child: AppSkeletonText(lines: 4),
          );
        }

        var docs = snap.data!;
        if (_filter.isNotEmpty) {
          final q = _filter.toLowerCase();
          docs = docs
              .where((d) =>
                  d.name.toLowerCase().contains(q) ||
                  d.kind.toLowerCase().contains(q))
              .toList();
        }

        final selected = docs.cast<Document?>().firstWhere(
              (d) => d?.id == _selectedId,
              orElse: () => docs.isNotEmpty ? docs.first : null,
            );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      hint: AppStrings.search,
                      onChanged: (v) => setState(() => _filter = v),
                      prefix: const AppIcon(AppIcons.search, size: 14),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AppButton(
                    label: 'Ajouter un document',
                    variant: AppButtonVariant.dark,
                    icon: AppIcons.add,
                    onPressed: _addDocument,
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
              child: docs.isEmpty
                  ? EmptyState(
                      title: 'Aucun document',
                      message:
                          'Ajoutez le premier : il sera relié à son étape.',
                      actionLabel: 'Ajouter',
                      onAction: _addDocument,
                    )
                  : SplitListDetail(
                      list: AppListView<Document>(
                        items: docs,
                        selectedId: selected?.id,
                        idOf: (d) => d.id,
                        onSelect: (d) => setState(() => _selectedId = d.id),
                        itemBuilder: (context, doc, selected) {
                          return Row(
                            children: [
                              Expanded(
                                child: Text(doc.name,
                                    style: AppText.ui,
                                    overflow: TextOverflow.ellipsis),
                              ),
                              Text(doc.kind,
                                  style: AppText.caption
                                      .copyWith(color: AppColors.ink500)),
                            ],
                          );
                        },
                      ),
                      detail: selected == null
                          ? const Center(
                              child: Text('Sélectionnez un document',
                                  style: TextStyle(fontSize: 13)))
                          : _DocumentDetail(document: selected),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _DocumentDetail extends StatelessWidget {
  const _DocumentDetail({required this.document});
  final Document document;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(document.name, style: AppText.title),
          const SizedBox(height: 4),
          Text('${document.kind} · ${document.versions.length} version(s)',
              style: AppText.caption.copyWith(color: AppColors.ink500)),
          const SizedBox(height: 16),
          Text('Versions', style: AppText.heading),
          const SizedBox(height: 8),
          for (final v in document.versions)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(v.label, style: AppText.ui),
              subtitle: Text(
                '${v.createdAt.day}/${v.createdAt.month}/${v.createdAt.year}',
                style: AppText.caption,
              ),
            ),
          const SizedBox(height: 16),
          Text('Destinataires', style: AppText.heading),
          const SizedBox(height: 8),
          if (document.recipients.isEmpty)
            Text('Aucun envoi enregistré',
                style: AppText.ui.copyWith(color: AppColors.ink500))
          else
            for (final r in document.recipients)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(r.name, style: AppText.ui),
                subtitle: Text(
                  '${r.sentAt.day}/${r.sentAt.month}${r.note != null ? ' · ${r.note}' : ''}',
                  style: AppText.caption,
                ),
              ),
        ],
      ),
    );
  }
}
