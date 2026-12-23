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
  bool _showArchived = false;

  Future<void> _addDocument() async {
    final nameCtrl = TextEditingController();
    final descriptionCtrl = TextEditingController();
    final tagsCtrl = TextEditingController();
    final kindCtrl = TextEditingController(text: 'document');

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) => Dialog(
        child: FormWindowScaffold(
          title: 'Ajouter un document',
          submitLabel: 'Ajouter',
          onSubmit: () async {
            final name = nameCtrl.text.trim();
            if (name.isEmpty) return const Failure('Le nom est obligatoire.');
            return Result.guard(() async {
              final clock = ref.read(clockProvider);
              final project = await ref.read(projectRepositoryProvider).getCurrent();
              if (project == null) throw StateError('Aucun projet actif.');
              final now = clock.now();
              final doc = Document(
                id: _uuid.v4(),
                name: name,
                kind: kindCtrl.text.trim().isEmpty ? 'document' : kindCtrl.text.trim(),
                description: descriptionCtrl.text.trim(),
                tags: _parseTags(tagsCtrl.text),
                stageId: project.currentStageId,
                projectId: project.id,
                updatedAt: now,
                versions: [DocumentVersion(id: _uuid.v4(), createdAt: now, label: 'v1')],
                recipients: const [],
                createdBy: 'local',
              );
              await ref.read(documentRepositoryProvider).save(doc);
              await ref.read(journalRepositoryProvider).add(JournalEntry(
                id: _uuid.v4(),
                kind: JournalKind.document,
                title: 'Document ajouté',
                summary: name,
                projectId: project.id,
                linkedEntityType: 'document',
                linkedEntityId: doc.id,
                occurredAt: now,
              ));
            }, fallback: 'Impossible d\'ajouter le document.');
          },
          child: Column(
            children: [
              AppTextField(controller: nameCtrl, label: 'Nom', hint: 'Ex. Synthèse entretiens'),
              const SizedBox(height: 12),
              AppSelect<String>(
                label: 'Type',
                value: 'document',
                items: const ['document', 'fichier', 'lien', 'livrable', 'contrat', 'financier', 'autre'],
                onChanged: (v) { if (v != null) kindCtrl.text = v; },
              ),
              const SizedBox(height: 12),
              AppTextField(controller: descriptionCtrl, label: 'Description', hint: 'Objet et contenu du document'),
              const SizedBox(height: 12),
              AppTextField(controller: tagsCtrl, label: 'Mots-clés', hint: 'ex. juridique, prototype, jury'),
            ],
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    descriptionCtrl.dispose();
    tagsCtrl.dispose();
    kindCtrl.dispose();

    if (result != null && mounted) {
      result.when(
        success: (_) { setState(() => _error = null); AppToast.show(context, message: 'Document ajouté'); },
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  Future<void> _addVersion(Document document) async {
    final labelCtrl = TextEditingController(text: 'v${document.versions.length + 1}');
    final fileCtrl = TextEditingController();
    final mimeCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Nouvelle version'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: labelCtrl, decoration: const InputDecoration(labelText: 'Libellé de version')),
            TextField(controller: fileCtrl, decoration: const InputDecoration(labelText: 'Nom du fichier (facultatif)')),
            TextField(controller: mimeCtrl, decoration: const InputDecoration(labelText: 'Type MIME (facultatif)')),
            TextField(controller: notesCtrl, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes de version')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Enregistrer')),
        ],
      ),
    );
    if (result == true && labelCtrl.text.trim().isNotEmpty) {
      final now = ref.read(clockProvider).now();
      final version = DocumentVersion(
        id: _uuid.v4(), createdAt: now, label: labelCtrl.text.trim(),
        fileName: fileCtrl.text.trim().isEmpty ? null : fileCtrl.text.trim(),
        mimeType: mimeCtrl.text.trim().isEmpty ? null : mimeCtrl.text.trim(),
        notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
      );
      await ref.read(documentRepositoryProvider).save(_copyDocument(
        document, versions: [...document.versions, version], updatedAt: now,
      ));
      if (mounted) AppToast.show(context, message: 'Version enregistrée');
    }
    labelCtrl.dispose(); fileCtrl.dispose(); mimeCtrl.dispose(); notesCtrl.dispose();
  }

  Future<void> _toggleArchive(Document document) async {
    final now = ref.read(clockProvider).now();
    await ref.read(documentRepositoryProvider).save(_copyDocument(
      document, archivedAt: document.isArchived ? null : now,
      clearArchivedAt: document.isArchived, updatedAt: now,
    ));
    if (mounted) AppToast.show(context, message: document.isArchived ? 'Document restauré' : 'Document archivé');
  }

  Future<void> _deleteDocument(Document document) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer le document ?'),
        content: Text('« ${document.name} » sera retiré de la liste.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(documentRepositoryProvider).delete(document.id);
      if (mounted) setState(() => _selectedId = null);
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
          return Center(child: InlineBanner(
            isError: true, message: 'Documents indisponibles.',
            actions: [AppButton(label: AppStrings.retry, variant: AppButtonVariant.secondary, onPressed: () => setState(() {}) )],
          ));
        }
        if (!snap.hasData) return const Padding(padding: EdgeInsets.all(24), child: AppSkeletonText(lines: 4));

        var docs = snap.data!.where((d) => _showArchived || !d.isArchived).toList();
        if (_filter.isNotEmpty) {
          final q = _filter.toLowerCase();
          docs = docs.where((d) => d.name.toLowerCase().contains(q) ||
              d.kind.toLowerCase().contains(q) || d.description.toLowerCase().contains(q) ||
              d.tags.any((tag) => tag.toLowerCase().contains(q))).toList();
        }
        final selected = docs.cast<Document?>().firstWhere(
          (d) => d?.id == _selectedId,
          orElse: () => docs.isNotEmpty ? docs.first : null,
        );

        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
            child: Row(children: [
              Expanded(child: AppTextField(
                hint: 'Rechercher par nom, type, description ou mot-clé',
                onChanged: (v) => setState(() => _filter = v),
                prefix: const AppIcon(AppIcons.search, size: 14),
              )),
              const SizedBox(width: 12),
              FilterChip(
                label: Text(_showArchived ? 'Archives incluses' : 'Actifs'),
                selected: _showArchived,
                onSelected: (v) => setState(() => _showArchived = v),
              ),
              const SizedBox(width: 8),
              AppButton(label: 'Ajouter un document', variant: AppButtonVariant.dark, icon: AppIcons.add, onPressed: _addDocument),
            ]),
          ),
          if (_error != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: InlineBanner(isError: true, message: _error!)),
          Expanded(child: docs.isEmpty
            ? EmptyState(title: 'Aucun document', message: _showArchived ? 'Aucun document dans cette vue.' : 'Ajoutez le premier : il sera relié à son étape.', actionLabel: 'Ajouter', onAction: _addDocument)
            : SplitListDetail(
                list: AppListView<Document>(
                  items: docs, selectedId: selected?.id, idOf: (d) => d.id,
                  onSelect: (d) => setState(() => _selectedId = d.id),
                  itemBuilder: (context, doc, selected) => Row(children: [
                    Expanded(child: Text(doc.name, style: AppText.ui, overflow: TextOverflow.ellipsis)),
                    if (doc.isArchived) const Padding(padding: EdgeInsets.only(right: 6), child: Icon(Icons.archive_outlined, size: 13)),
                    Text(doc.kind, style: AppText.caption.copyWith(color: AppColors.ink500)),
                  ]),
                ),
                detail: selected == null ? const Center(child: Text('Sélectionnez un document', style: TextStyle(fontSize: 13)))
                  : _DocumentDetail(
                      document: selected,
                      onAddVersion: () => _addVersion(selected),
                      onToggleArchive: () => _toggleArchive(selected),
                      onDelete: () => _deleteDocument(selected),
                    ),
              ),
          ),
        ]);
      },
    );
  }
}

List<String> _parseTags(String value) => value.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toSet().toList();

Document _copyDocument(
  Document source, {
  List<DocumentVersion>? versions,
  DateTime? updatedAt,
  DateTime? archivedAt,
  bool clearArchivedAt = false,
}) => Document(
  id: source.id, name: source.name, kind: source.kind, versions: versions ?? source.versions,
  recipients: source.recipients, createdBy: source.createdBy, stageId: source.stageId,
  projectId: source.projectId, description: source.description, tags: source.tags,
  linkedTaskId: source.linkedTaskId, linkedInitiativeId: source.linkedInitiativeId,
  updatedAt: updatedAt ?? source.updatedAt,
  archivedAt: clearArchivedAt ? null : (archivedAt ?? source.archivedAt),
);

class _DocumentDetail extends StatelessWidget {
  const _DocumentDetail({
    required this.document,
    required this.onAddVersion,
    required this.onToggleArchive,
    required this.onDelete,
  });
  final Document document;
  final VoidCallback onAddVersion;
  final VoidCallback onToggleArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(document.name, style: AppText.title)),
          IconButton(tooltip: document.isArchived ? 'Restaurer' : 'Archiver', onPressed: onToggleArchive,
            icon: Icon(document.isArchived ? Icons.unarchive_outlined : Icons.archive_outlined)),
          IconButton(tooltip: 'Supprimer', onPressed: onDelete, icon: const Icon(Icons.delete_outline)),
        ]),
        const SizedBox(height: 4),
        Text('${document.kind} · ${document.versions.length} version(s)${document.isArchived ? ' · Archivé' : ''}',
          style: AppText.caption.copyWith(color: AppColors.ink500)),
        if (document.description.isNotEmpty) ...[
          const SizedBox(height: 12), Text(document.description, style: AppText.ui),
        ],
        if (document.tags.isNotEmpty) ...[
          const SizedBox(height: 10), Wrap(spacing: 6, runSpacing: 6, children: document.tags.map((tag) => Chip(label: Text(tag), visualDensity: VisualDensity.compact)).toList()),
        ],
        if (document.stageId != null || document.linkedTaskId != null || document.linkedInitiativeId != null) ...[
          const SizedBox(height: 12),
          Text('Rattachements', style: AppText.heading),
          if (document.stageId != null) Text('Étape : ${document.stageId}', style: AppText.caption),
          if (document.linkedTaskId != null) Text('Tâche : ${document.linkedTaskId}', style: AppText.caption),
          if (document.linkedInitiativeId != null) Text('Initiative : ${document.linkedInitiativeId}', style: AppText.caption),
        ],
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: Text('Versions', style: AppText.heading)),
          TextButton.icon(onPressed: document.isArchived ? null : onAddVersion, icon: const Icon(Icons.add, size: 16), label: const Text('Nouvelle version')),
        ]),
        const SizedBox(height: 8),
        for (final v in [...document.versions]..sort((a, b) => b.createdAt.compareTo(a.createdAt)))
          ListTile(
            dense: true, contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined, size: 18),
            title: Text(v.label, style: AppText.ui),
            subtitle: Text([
              '${v.createdAt.day}/${v.createdAt.month}/${v.createdAt.year}',
              if (v.fileName != null) v.fileName!,
              if (v.mimeType != null) v.mimeType!,
              if (v.sizeBytes != null) '${v.sizeBytes} octets',
              if (v.notes != null) v.notes!,
            ].join(' · '), style: AppText.caption),
          ),
        const SizedBox(height: 16),
        Text('Destinataires', style: AppText.heading),
        const SizedBox(height: 8),
        if (document.recipients.isEmpty)
          Text('Aucun envoi enregistré', style: AppText.ui.copyWith(color: AppColors.ink500))
        else
          for (final r in document.recipients)
            ListTile(dense: true, contentPadding: EdgeInsets.zero, title: Text(r.name, style: AppText.ui),
              subtitle: Text('${r.sentAt.day}/${r.sentAt.month}${r.note != null ? ' · ${r.note}' : ''}', style: AppText.caption)),
      ]),
    );
  }
}
