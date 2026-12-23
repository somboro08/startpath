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

String _pitchKindLabel(PitchKind k) => switch (k) {
      PitchKind.thirtySeconds => '30 secondes',
      PitchKind.jury => 'Jury',
      PitchKind.investor => 'Investisseur',
      PitchKind.client => 'Client',
      PitchKind.partner => 'Partenaire',
    };

int _defaultDuration(PitchKind k) => switch (k) {
      PitchKind.thirtySeconds => 30,
      PitchKind.jury => 180,
      PitchKind.investor => 300,
      PitchKind.client => 120,
      PitchKind.partner => 120,
    };

class PitchesScreen extends ConsumerStatefulWidget {
  const PitchesScreen({super.key});

  @override
  ConsumerState<PitchesScreen> createState() => _PitchesScreenState();
}

class _PitchesScreenState extends ConsumerState<PitchesScreen> {
  String? _selectedId;
  String? _error;
  bool _rehearsal = false;

  Future<void> _create() async {
    var kind = PitchKind.thirtySeconds;
    final durationCtrl =
        TextEditingController(text: '${_defaultDuration(kind)}');

    final result = await showDialog<Result<void>>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setLocal) {
            return Dialog(
              child: FormWindowScaffold(
                title: 'Nouveau pitch',
                submitLabel: 'Créer',
                onSubmit: () async {
                  final duration =
                      int.tryParse(durationCtrl.text.trim()) ?? 0;
                  if (duration < 10) {
                    return const Failure(
                        'Durée minimale : 10 secondes.');
                  }
                  return Result.guard(() async {
                    final clock = ref.read(clockProvider);
                    final project = await ref.read(projectRepositoryProvider).getCurrent();
                    if (project == null) throw StateError('Aucun projet actif.');
                    final pitch = Pitch(
                      id: _uuid.v4(),
                      projectId: project.id,
                      kind: kind,
                      durationSeconds: duration,
                      versions: [
                        PitchVersion(
                          id: _uuid.v4(),
                          text: '',
                          slidePlan: const [],
                          createdAt: clock.now(),
                        ),
                      ],
                    );
                    await ref.read(pitchRepositoryProvider).save(pitch);
                  }, fallback: 'Création du pitch impossible.');
                },
                child: Column(
                  children: [
                    AppSelect<PitchKind>(
                      label: 'Type',
                      value: kind,
                      items: PitchKind.values,
                      itemLabel: _pitchKindLabel,
                      onChanged: (v) {
                        if (v != null) {
                          setLocal(() {
                            kind = v;
                            durationCtrl.text = '${_defaultDuration(v)}';
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: durationCtrl,
                      label: 'Durée (secondes)',
                      keyboardType: TextInputType.number,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    durationCtrl.dispose();
    if (result != null && mounted) {
      result.when(
        success: (_) {
          setState(() => _error = null);
          AppToast.show(context, message: 'Pitch créé');
        },
        failure: (msg, _) => setState(() => _error = msg),
      );
    }
  }

  Future<void> _generate(Pitch pitch) async {
    final result = await Result.guard(() async {
      final project = await ref.read(projectRepositoryProvider).getCurrent();
      final gen = ref.read(generationServiceProvider);
      final draft = await gen.generatePitch(
        projectId: project?.id ?? 'local',
        kind: pitch.kind.name,
        factIds: [
          if (project != null) project.problem,
          if (project != null) project.targetAudience,
        ],
      );
      final clock = ref.read(clockProvider);
      final plan = draft.content
          .split('\n')
          .map((l) => l.trim())
          .where((l) => l.isNotEmpty)
          .take(6)
          .toList();
      final version = PitchVersion(
        id: _uuid.v4(),
        text: draft.content,
        slidePlan: plan.isEmpty
            ? ['Problème', 'Solution', 'Marché', 'Appel à l\'action']
            : plan,
        createdAt: clock.now(),
      );
      final updated = Pitch(
        id: pitch.id,
        projectId: pitch.projectId,
        kind: pitch.kind,
        durationSeconds: pitch.durationSeconds,
        versions: [version, ...pitch.versions],
      );
      await ref.read(pitchRepositoryProvider).save(updated);
    }, fallback: 'Génération du pitch impossible.');

    if (!mounted) return;
    result.when(
      success: (_) {
        setState(() => _error = null);
        AppToast.show(context, message: 'Brouillon généré — à valider');
      },
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _saveText(Pitch pitch, String text) async {
    final result = await Result.guard(() async {
      final clock = ref.read(clockProvider);
      final current = pitch.versions.isNotEmpty
          ? pitch.versions.first
          : PitchVersion(
              id: _uuid.v4(),
              text: '',
              slidePlan: const [],
              createdAt: clock.now(),
            );
      final version = PitchVersion(
        id: current.id,
        text: text,
        slidePlan: current.slidePlan,
        createdAt: current.createdAt,
      );
      final others = pitch.versions.skip(1).toList();
      await ref.read(pitchRepositoryProvider).save(
            Pitch(
              id: pitch.id,
              projectId: pitch.projectId,
              kind: pitch.kind,
              durationSeconds: pitch.durationSeconds,
              versions: [version, ...others],
            ),
          );
    }, fallback: 'Enregistrement impossible.');

    if (!mounted) return;
    result.when(
      success: (_) => AppToast.show(context, message: 'Pitch enregistré'),
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  Future<void> _export(Pitch pitch) async {
    final version =
        pitch.versions.isNotEmpty ? pitch.versions.first : null;
    final result = await Result.guard(() async {
      final export = ref.read(exportServiceProvider);
      return export.exportPitch(
        title: _pitchKindLabel(pitch.kind),
        text: version?.text ?? '',
        slidePlan: version?.slidePlan ?? const [],
      );
    }, fallback: 'Export PDF impossible.');

    if (!mounted) return;
    result.when(
      success: (file) {
        AppToast.show(
          context,
          message: 'Export simulé : ${file.filename}',
        );
      },
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Pitch>>(
      stream: ref.watch(projectRepositoryProvider).watchCurrent().asyncExpand(
        (project) => project == null
            ? Stream<List<Pitch>>.value(const [])
            : ref.watch(pitchRepositoryProvider).watchByProject(project.id),
      ),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(
            child: InlineBanner(
              isError: true,
              message: 'Pitchs indisponibles.',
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

        final pitches = snap.data!;
        final selected = pitches.cast<Pitch?>().firstWhere(
              (p) => p?.id == _selectedId,
              orElse: () => pitches.isNotEmpty ? pitches.first : null,
            );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                children: [
                  Text('Pitchs', style: AppText.title),
                  const Spacer(),
                  AppButton(
                    label: 'Nouveau pitch',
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
              child: pitches.isEmpty
                  ? EmptyState(
                      title: 'Aucun pitch',
                      message:
                          'Créez un pitch 30 s, jury, investisseur…',
                      actionLabel: 'Nouveau pitch',
                      onAction: _create,
                    )
                  : SplitListDetail(
                      list: AppListView<Pitch>(
                        items: pitches,
                        selectedId: selected?.id,
                        idOf: (p) => p.id,
                        onSelect: (p) =>
                            setState(() {
                              _selectedId = p.id;
                              _rehearsal = false;
                            }),
                        itemBuilder: (context, p, sel) {
                          return Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _pitchKindLabel(p.kind),
                                  style: AppText.ui,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${p.durationSeconds}s',
                                style: AppText.caption
                                    .copyWith(color: AppColors.ink500),
                              ),
                            ],
                          );
                        },
                      ),
                      detail: selected == null
                          ? const SizedBox.shrink()
                          : _PitchDetail(
                              pitch: selected,
                              rehearsal: _rehearsal,
                              onToggleRehearsal: () =>
                                  setState(() => _rehearsal = !_rehearsal),
                              onGenerate: () => _generate(selected),
                              onSave: (text) => _saveText(selected, text),
                              onExport: () => _export(selected),
                            ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _PitchDetail extends StatefulWidget {
  const _PitchDetail({
    required this.pitch,
    required this.rehearsal,
    required this.onToggleRehearsal,
    required this.onGenerate,
    required this.onSave,
    required this.onExport,
  });

  final Pitch pitch;
  final bool rehearsal;
  final VoidCallback onToggleRehearsal;
  final VoidCallback onGenerate;
  final ValueChanged<String> onSave;
  final VoidCallback onExport;

  @override
  State<_PitchDetail> createState() => _PitchDetailState();
}

class _PitchDetailState extends State<_PitchDetail> {
  late TextEditingController _ctrl;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: widget.pitch.versions.isNotEmpty
          ? widget.pitch.versions.first.text
          : '',
    );
  }

  @override
  void didUpdateWidget(covariant _PitchDetail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pitch.id != widget.pitch.id ||
        oldWidget.pitch.versions != widget.pitch.versions) {
      _ctrl.text = widget.pitch.versions.isNotEmpty
          ? widget.pitch.versions.first.text
          : '';
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final version = widget.pitch.versions.isNotEmpty
        ? widget.pitch.versions.first
        : null;

    if (widget.rehearsal) {
      return _RehearsalView(
        text: version?.text ?? '',
        durationSeconds: widget.pitch.durationSeconds,
        onExit: widget.onToggleRehearsal,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              Text(
                _pitchKindLabel(widget.pitch.kind),
                style: AppText.heading,
              ),
              const Spacer(),
              AppButton(
                label: 'Générer',
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.small,
                onPressed: widget.onGenerate,
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Répéter',
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.small,
                onPressed: widget.onToggleRehearsal,
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Exporter PDF',
                variant: AppButtonVariant.dark,
                size: AppButtonSize.small,
                onPressed: widget.onExport,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppTabs(
            tabs: const ['Texte', 'Plan de slides'],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
        ),
        Expanded(
          child: _tab == 0
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Expanded(
                        child: AppTextArea(
                          controller: _ctrl,
                          minLines: 10,
                          maxLines: 30,
                          hint: 'Texte du pitch…',
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AppButton(
                          label: AppStrings.save,
                          variant: AppButtonVariant.primary,
                          onPressed: () => widget.onSave(_ctrl.text),
                        ),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (version == null || version.slidePlan.isEmpty)
                      Text(
                        'Aucun plan. Générez un brouillon ou ajoutez des points.',
                        style: AppText.ui.copyWith(color: AppColors.ink500),
                      )
                    else
                      for (var i = 0; i < version.slidePlan.length; i++)
                        ListTile(
                          dense: true,
                          leading: Text('${i + 1}.', style: AppText.uiStrong),
                          title: Text(version.slidePlan[i], style: AppText.ui),
                        ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _RehearsalView extends StatefulWidget {
  const _RehearsalView({
    required this.text,
    required this.durationSeconds,
    required this.onExit,
  });

  final String text;
  final int durationSeconds;
  final VoidCallback onExit;

  @override
  State<_RehearsalView> createState() => _RehearsalViewState();
}

class _RehearsalViewState extends State<_RehearsalView> {
  late int _remaining;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _remaining = widget.durationSeconds;
  }

  void _tick() async {
    if (!_running) return;
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted || !_running) return;
    setState(() => _remaining = (_remaining - 1).clamp(0, 9999));
    if (_remaining > 0) {
      _tick();
    } else {
      setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final minutes = _remaining ~/ 60;
    final seconds = _remaining % 60;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                style: AppText.title,
              ),
              const Spacer(),
              AppButton(
                label: _running ? 'Pause' : 'Démarrer',
                variant: AppButtonVariant.dark,
                onPressed: () {
                  setState(() => _running = !_running);
                  if (_running) _tick();
                },
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Quitter',
                variant: AppButtonVariant.secondary,
                onPressed: widget.onExit,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                widget.text.isEmpty
                    ? 'Aucun texte — revenez éditer le pitch.'
                    : widget.text,
                style: AppText.body.copyWith(height: 1.5, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
