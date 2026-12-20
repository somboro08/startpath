import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/clock.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/result/result.dart';
import '../../../data/providers.dart';
import '../../../design/design.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/enums/enums.dart';
import '../../../shared/shared.dart';

const _uuid = Uuid();

const _blockTitles = {
  'keyPartners': 'Partenaires clés',
  'keyActivities': 'Activités clés',
  'keyResources': 'Ressources clés',
  'valueProposition': 'Proposition de valeur',
  'customerRelationships': 'Relations clients',
  'channels': 'Canaux',
  'customerSegments': 'Segments de clientèle',
  'costStructure': 'Structure de coûts',
  'revenueStreams': 'Sources de revenus',
};

class BmcScreen extends ConsumerStatefulWidget {
  const BmcScreen({super.key});

  @override
  ConsumerState<BmcScreen> createState() => _BmcScreenState();
}

class _BmcScreenState extends ConsumerState<BmcScreen> {
  String? _error;
  String? _activeVersionId;
  String? _editingKey;
  final _editCtrl = TextEditingController();

  @override
  void dispose() {
    _editCtrl.dispose();
    super.dispose();
  }

  Future<void> _newVersion(String projectId, BmcVersion? current) async {
    final result = await Result.guard(() async {
      final clock = ref.read(clockProvider);
      final blocks = current?.blocks ??
          BmcVersion.blockKeys
              .map((k) => BmcBlock(
                    key: k,
                    text: '',
                    status: BmcBlockStatus.hypothesis,
                  ))
              .toList();
      final v = BmcVersion(
        id: _uuid.v4(),
        projectId: projectId,
        createdAt: clock.now(),
        label: 'Version ${(current == null ? 1 : 2)}',
        blocks: blocks
            .map((b) => BmcBlock(
                  key: b.key,
                  text: b.text,
                  status: b.status,
                ))
            .toList(),
      );
      await ref.read(bmcRepositoryProvider).save(v);
      return v.id;
    }, fallback: 'Création de version impossible.');

    if (!mounted) return;
    result.when(
      success: (id) {
        setState(() {
          _activeVersionId = id;
          _error = null;
        });
        AppToast.show(context, message: 'Nouvelle version créée');
      },
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _saveBlock(BmcVersion version, String key, String text) async {
    final result = await Result.guard(() async {
      final blocks = version.blocks.map((b) {
        if (b.key == key) return b.copyWith(text: text);
        return b;
      }).toList();
      // Ensure key exists
      if (!blocks.any((b) => b.key == key)) {
        blocks.add(BmcBlock(
          key: key,
          text: text,
          status: BmcBlockStatus.hypothesis,
        ));
      }
      await ref.read(bmcRepositoryProvider).save(
            BmcVersion(
              id: version.id,
              projectId: version.projectId,
              createdAt: version.createdAt,
              label: version.label,
              blocks: blocks,
            ),
          );
    }, fallback: 'Enregistrement impossible.');

    if (!mounted) return;
    result.when(
      success: (_) {
        setState(() {
          _editingKey = null;
          _error = null;
        });
      },
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _toggleStatus(BmcVersion version, BmcBlock block) async {
    final next = block.status == BmcBlockStatus.hypothesis
        ? BmcBlockStatus.verified
        : BmcBlockStatus.hypothesis;
    final result = await Result.guard(() async {
      final blocks = version.blocks
          .map((b) => b.key == block.key ? b.copyWith(status: next) : b)
          .toList();
      await ref.read(bmcRepositoryProvider).save(
            BmcVersion(
              id: version.id,
              projectId: version.projectId,
              createdAt: version.createdAt,
              label: version.label,
              blocks: blocks,
            ),
          );
    }, fallback: 'Mise à jour impossible.');

    if (!mounted) return;
    result.when(
      success: (_) {},
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _generate(String projectId, BmcVersion version) async {
    final result = await Result.guard(() async {
      final gen = ref.read(generationServiceProvider);
      final project = await ref.read(projectRepositoryProvider).getCurrent();
      final draft = await gen.generateBmc(
        projectId: projectId,
        factIds: [
          if (project != null) project.problem,
          if (project != null) project.targetAudience,
        ],
      );
      // Apply a simple fill on empty blocks
      final blocks = version.blocks.map((b) {
        if (b.text.trim().isEmpty) {
          return b.copyWith(
            text: 'Brouillon : ${draft.content} (${_blockTitles[b.key]})',
          );
        }
        return b;
      }).toList();
      await ref.read(bmcRepositoryProvider).save(
            BmcVersion(
              id: version.id,
              projectId: version.projectId,
              createdAt: version.createdAt,
              label: version.label,
              blocks: blocks,
            ),
          );
    }, fallback: 'Génération impossible.');

    if (!mounted) return;
    result.when(
      success: (_) =>
          AppToast.show(context, message: 'Brouillon généré — à valider'),
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Project?>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent(),
      builder: (context, projectSnap) {
        if (projectSnap.hasError) {
          return const Center(
            child: InlineBanner(
              isError: true,
              message: 'Projet indisponible.',
            ),
          );
        }
        final project = projectSnap.data;
        if (project == null) {
          return const EmptyState(
            title: 'Aucun projet',
            message: 'Chargez un projet pour le BMC.',
          );
        }

        return StreamBuilder<List<BmcVersion>>(
          stream: ref
              .watch(bmcRepositoryProvider)
              .watchByProject(project.id),
          builder: (context, snap) {
            if (snap.hasError) {
              return Center(
                child: InlineBanner(
                  isError: true,
                  message: 'BMC indisponible.',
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

            final versions = snap.data!;
            if (versions.isEmpty) {
              return EmptyState(
                title: 'Aucun BMC',
                message: 'Créez la première version du canevas.',
                actionLabel: 'Nouvelle version',
                onAction: () => _newVersion(project.id, null),
              );
            }

            final active = versions.firstWhere(
              (v) => v.id == (_activeVersionId ?? versions.first.id),
              orElse: () => versions.first,
            );
            final filled = active.blocks
                .where((b) => b.text.trim().isNotEmpty)
                .length;
            final hypotheses = active.blocks
                .where((b) =>
                    b.text.trim().isNotEmpty &&
                    b.status == BmcBlockStatus.hypothesis)
                .length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Text('Business Model Canvas', style: AppText.heading),
                      const SizedBox(width: 12),
                      DropdownButton<String>(
                        value: active.id,
                        items: [
                          for (final v in versions)
                            DropdownMenuItem(
                              value: v.id,
                              child: Text(v.label, style: AppText.chrome),
                            ),
                        ],
                        onChanged: (id) {
                          if (id != null) {
                            setState(() => _activeVersionId = id);
                          }
                        },
                      ),
                      const Spacer(),
                      AppButton(
                        label: 'Nouvelle version',
                        variant: AppButtonVariant.secondary,
                        size: AppButtonSize.small,
                        onPressed: () => _newVersion(project.id, active),
                      ),
                      const SizedBox(width: 8),
                      AppButton(
                        label: 'Générer un brouillon',
                        variant: AppButtonVariant.dark,
                        size: AppButtonSize.small,
                        onPressed: () => _generate(project.id, active),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    '$filled cases sur 9 remplies · $hypotheses hypothèses non vérifiées',
                    style: AppText.caption.copyWith(color: AppColors.ink500),
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: InlineBanner(isError: true, message: _error!),
                  ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 900) {
                        return ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            for (final key in BmcVersion.blockKeys)
                              _blockCard(active, key),
                          ],
                        );
                      }
                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: _CanvasGrid(
                          version: active,
                          editingKey: _editingKey,
                          editCtrl: _editCtrl,
                          onEdit: (key) {
                            final block = active.blocks.cast<BmcBlock?>().firstWhere(
                                  (b) => b?.key == key,
                                  orElse: () => null,
                                );
                            setState(() {
                              _editingKey = key;
                              _editCtrl.text = block?.text ?? '';
                            });
                          },
                          onSave: (key) =>
                              _saveBlock(active, key, _editCtrl.text),
                          onToggle: (block) =>
                              _toggleStatus(active, block),
                          onCancel: () =>
                              setState(() => _editingKey = null),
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

  Widget _blockCard(BmcVersion version, String key) {
    final block = version.blocks.cast<BmcBlock?>().firstWhere(
          (b) => b?.key == key,
          orElse: () => BmcBlock(
            key: key,
            text: '',
            status: BmcBlockStatus.hypothesis,
          ),
        )!;
    final editing = _editingKey == key;
    return AppCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(_blockTitles[key] ?? key, style: AppText.uiStrong),
              ),
              AppChip(
                label: block.status == BmcBlockStatus.verified
                    ? 'Vérifié'
                    : 'Hypothèse',
                selected: block.status == BmcBlockStatus.verified,
                onTap: () => _toggleStatus(version, block),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (editing) ...[
            AppTextArea(controller: _editCtrl, minLines: 2, maxLines: 5),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton(
                  label: AppStrings.cancel,
                  variant: AppButtonVariant.secondary,
                  size: AppButtonSize.small,
                  onPressed: () => setState(() => _editingKey = null),
                ),
                const SizedBox(width: 8),
                AppButton(
                  label: AppStrings.save,
                  variant: AppButtonVariant.dark,
                  size: AppButtonSize.small,
                  onPressed: () => _saveBlock(version, key, _editCtrl.text),
                ),
              ],
            ),
          ] else
            AppPressable(
              onTap: () {
                setState(() {
                  _editingKey = key;
                  _editCtrl.text = block.text;
                });
              },
              child: Text(
                block.text.isEmpty ? 'Cliquer pour éditer…' : block.text,
                style: AppText.ui.copyWith(
                  color: block.text.isEmpty
                      ? AppColors.ink400
                      : AppColors.ink900,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CanvasGrid extends StatelessWidget {
  const _CanvasGrid({
    required this.version,
    required this.editingKey,
    required this.editCtrl,
    required this.onEdit,
    required this.onSave,
    required this.onToggle,
    required this.onCancel,
  });

  final BmcVersion version;
  final String? editingKey;
  final TextEditingController editCtrl;
  final ValueChanged<String> onEdit;
  final ValueChanged<String> onSave;
  final ValueChanged<BmcBlock> onToggle;
  final VoidCallback onCancel;

  BmcBlock _block(String key) {
    return version.blocks.cast<BmcBlock?>().firstWhere(
          (b) => b?.key == key,
          orElse: () => BmcBlock(
            key: key,
            text: '',
            status: BmcBlockStatus.hypothesis,
          ),
        )!;
  }

  @override
  Widget build(BuildContext context) {
    Widget cell(String key, {int flex = 1}) {
      final b = _block(key);
      final editing = editingKey == key;
      return Expanded(
        flex: flex,
        child: Container(
          margin: const EdgeInsets.all(2),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.ink200),
            color: AppColors.paper,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _blockTitles[key] ?? key,
                      style: AppText.caption,
                    ),
                  ),
                  AppPressable(
                    onTap: () => onToggle(b),
                    child: Text(
                      b.status == BmcBlockStatus.verified ? '✓' : '?',
                      style: AppText.caption,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (editing) ...[
                AppTextArea(controller: editCtrl, minLines: 2, maxLines: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AppButton(
                      label: 'OK',
                      variant: AppButtonVariant.dark,
                      size: AppButtonSize.small,
                      onPressed: () => onSave(key),
                    ),
                  ],
                ),
              ] else
                Expanded(
                  child: AppPressable(
                    onTap: () => onEdit(key),
                    child: Text(
                      b.text.isEmpty ? '…' : b.text,
                      style: AppText.ui.copyWith(
                        color: b.text.isEmpty
                            ? AppColors.ink400
                            : AppColors.ink900,
                      ),
                      maxLines: 6,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          cell('keyPartners'),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          cell('keyActivities'),
                          cell('keyResources'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              cell('valueProposition', flex: 2),
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: Row(children: [cell('customerRelationships')]),
                    ),
                    Expanded(
                      child: Row(children: [cell('channels')]),
                    ),
                    Expanded(
                      child: Row(children: [cell('customerSegments')]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 120,
          child: Row(
            children: [
              cell('costStructure'),
              cell('revenueStreams'),
            ],
          ),
        ),
      ],
    );
  }
}
