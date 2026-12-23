import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/result/result.dart';
import '../../../data/providers.dart';
import '../../../design/design.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/enums/enums.dart';
import '../../../shared/shared.dart';

const _uuid = Uuid();

const _phases = DesignThinkingPhase.values;

String _phaseLabel(DesignThinkingPhase p) => switch (p) {
      DesignThinkingPhase.empathy => 'Empathie',
      DesignThinkingPhase.definition => 'Définition',
      DesignThinkingPhase.ideation => 'Idéation',
      DesignThinkingPhase.prototype => 'Prototype',
      DesignThinkingPhase.test => 'Test',
    };

String _phaseHint(DesignThinkingPhase p) => switch (p) {
      DesignThinkingPhase.empathy =>
        'Qui sont les utilisateurs ? Que ressentent-ils ? Observations…',
      DesignThinkingPhase.definition =>
        'Point de vue : [utilisateur] a besoin de [besoin] parce que [insight].',
      DesignThinkingPhase.ideation =>
        'Idées sans filtre, puis sélection des plus prometteuses.',
      DesignThinkingPhase.prototype =>
        'Décrivez le prototype minimal à tester.',
      DesignThinkingPhase.test =>
        'Retours utilisateurs, apprentissages, itérations.',
    };

class DesignThinkingScreen extends ConsumerStatefulWidget {
  const DesignThinkingScreen({super.key});

  @override
  ConsumerState<DesignThinkingScreen> createState() =>
      _DesignThinkingScreenState();
}

class _DesignThinkingScreenState extends ConsumerState<DesignThinkingScreen> {
  final String _sessionId = _uuid.v4();
  int _phaseIndex = 0;
  final Map<String, TextEditingController> _ctrls = {
    for (final p in _phases) p.name: TextEditingController(),
  };
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  DesignThinkingPhase get _phase => _phases[_phaseIndex];

  String? _validateCurrent() {
    final text = _ctrls[_phase.name]!.text.trim();
    if (text.isEmpty) {
      return 'Renseignez la phase « ${_phaseLabel(_phase)} » avant de continuer.';
    }
    return null;
  }

  void _next() {
    final err = _validateCurrent();
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() {
      _error = null;
      if (_phaseIndex < _phases.length - 1) _phaseIndex++;
    });
  }

  void _back() {
    if (_phaseIndex > 0) {
      setState(() {
        _phaseIndex--;
        _error = null;
      });
    }
  }

  Future<void> _saveSession({bool createTasks = false}) async {
    for (final p in _phases) {
      if (_ctrls[p.name]!.text.trim().isEmpty &&
          p.index <= _phaseIndex) {
        setState(() =>
            _error = 'La phase « ${_phaseLabel(p)} » est incomplète.');
        return;
      }
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    final result = await Result.guard(() async {
      final clock = ref.read(clockProvider);
      final project = await ref.read(projectRepositoryProvider).getCurrent();
      if (project == null) throw StateError('Aucun projet actif.');
      final content = {
        for (final p in _phases) p.name: _ctrls[p.name]!.text.trim(),
      };
      final session = DesignThinkingSession(
        id: _sessionId,
        phase: _phase,
        contentByPhase: content,
      );

      String? taskId;
      if (createTasks) {
        taskId = _uuid.v4();
        final prototype = content[DesignThinkingPhase.prototype.name] ?? '';
        await ref.read(taskRepositoryProvider).save(Task(
                id: taskId,
                stageId: project.currentStageId,
                title: prototype.isEmpty
                    ? 'Tester le prototype design thinking'
                    : 'Prototype : ${prototype.length > 60 ? '${prototype.substring(0, 60)}…' : prototype}',
                status: TaskStatus.todo,
                origin: TaskOrigin.suggested,
                note: 'Issu du design thinking (${session.id})',
              ));
      }

      await ref.read(workshopRepositoryProvider).save(WorkshopSession(
        id: session.id,
        projectId: project.id,
        kind: WorkshopKind.designThinking,
        title: 'Design thinking · ${project.name}',
        summary: content[DesignThinkingPhase.definition.name] ?? 'Session design thinking',
        content: content,
        createdAt: clock.now(),
        linkedTaskId: taskId,
      ));

      await ref.read(journalRepositoryProvider).add(JournalEntry(
            id: _uuid.v4(),
            kind: JournalKind.workshop,
            title: 'Session design thinking',
            summary: content[DesignThinkingPhase.definition.name] ??
                content.values.firstWhere(
                  (v) => v.isNotEmpty,
                  orElse: () => 'Session enregistrée',
                ),
            linkedEntityType: 'design_thinking',
            projectId: project.id,
            linkedEntityId: session.id,
            occurredAt: clock.now(),
          ));
      return taskId;
    }, fallback: 'Enregistrement de la session impossible.');

    if (!mounted) return;
    setState(() => _busy = false);
    result.when(
      success: (taskId) {
        AppToast.show(
          context,
          message: taskId != null
              ? 'Session enregistrée · tâche proposée créée'
              : 'Session enregistrée',
        );
      },
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
          child: Text('Design thinking', style: AppText.title),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AppStepper(
            steps: _phases.map(_phaseLabel).toList(),
            currentIndex: _phaseIndex,
            onStepTap: (i) {
              // Allow going back freely; forward only if previous filled
              if (i <= _phaseIndex) {
                setState(() {
                  _phaseIndex = i;
                  _error = null;
                });
              } else {
                final err = _validateCurrent();
                if (err != null) {
                  setState(() => _error = err);
                } else if (i == _phaseIndex + 1) {
                  setState(() {
                    _phaseIndex = i;
                    _error = null;
                  });
                }
              }
            },
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
            child: InlineBanner(isError: true, message: _error!),
          ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints:
                  const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_phaseLabel(_phase), style: AppText.heading),
                  const SizedBox(height: 4),
                  Text(
                    _phaseHint(_phase),
                    style: AppText.caption.copyWith(color: AppColors.ink500),
                  ),
                  const SizedBox(height: 16),
                  AppTextArea(
                    controller: _ctrls[_phase.name],
                    minLines: 6,
                    maxLines: 14,
                    hint: 'Notes de la phase…',
                    onChanged: (_) {
                      if (_error != null) setState(() => _error = null);
                    },
                  ),
                  const SizedBox(height: 24),
                  Text('Récapitulatif', style: AppText.heading),
                  const SizedBox(height: 8),
                  for (final p in _phases)
                    if (_ctrls[p.name]!.text.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_phaseLabel(p), style: AppText.uiStrong),
                              const SizedBox(height: 4),
                              Text(
                                _ctrls[p.name]!.text.trim(),
                                style: AppText.ui,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: AppColors.chromeSurface,
            border: Border(top: BorderSide(color: AppColors.ink200)),
          ),
          child: Row(
            children: [
              if (_phaseIndex > 0)
                AppButton(
                  label: AppStrings.back,
                  variant: AppButtonVariant.secondary,
                  onPressed: _busy ? null : _back,
                ),
              const Spacer(),
              if (_phaseIndex < _phases.length - 1)
                AppButton(
                  label: AppStrings.continueLabel,
                  variant: AppButtonVariant.dark,
                  onPressed: _busy ? null : _next,
                )
              else ...[
                AppButton(
                  label: 'Créer une tâche',
                  variant: AppButtonVariant.secondary,
                  onPressed: _busy ? null : () => _saveSession(createTasks: true),
                ),
                const SizedBox(width: 8),
                AppButton(
                  label: 'Enregistrer la session',
                  variant: AppButtonVariant.primary,
                  loading: _busy,
                  onPressed: _busy ? null : () => _saveSession(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
