import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/result/result.dart';
import '../../../data/providers.dart';
import '../../../design/design.dart';
import '../../../domain/entities/entities.dart';
import '../../../domain/enums/enums.dart';
import '../../../shared/shared.dart';

const _uuid = Uuid();

class FiveWhysScreen extends ConsumerStatefulWidget {
  const FiveWhysScreen({super.key});

  @override
  ConsumerState<FiveWhysScreen> createState() => _FiveWhysScreenState();
}

class _FiveWhysScreenState extends ConsumerState<FiveWhysScreen> {
  final String _sessionId = _uuid.v4();
  final _problemCtrl = TextEditingController();
  final List<TextEditingController> _whyCtrls =
      List.generate(5, (_) => TextEditingController());
  int _visibleLevels = 1;
  String? _rootCause;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _problemCtrl.dispose();
    for (final c in _whyCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _onWhyChanged(int index, String value) {
    if (value.trim().isNotEmpty &&
        index == _visibleLevels - 1 &&
        _visibleLevels < 5) {
      setState(() => _visibleLevels++);
    }
    if (index == _visibleLevels - 1 || index == 4) {
      setState(() => _rootCause = value.trim());
    }
  }

  void _markRoot(int index) {
    setState(() {
      _rootCause = _whyCtrls[index].text.trim();
      _visibleLevels = index + 1;
    });
  }

  Future<void> _save({bool createTasks = false}) async {
    final problem = _problemCtrl.text.trim();
    if (problem.isEmpty) {
      setState(() => _error = 'Indiquez le problème ou le blocage.');
      return;
    }
    final whys = _whyCtrls
        .take(_visibleLevels)
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (whys.isEmpty) {
      setState(() => _error = 'Ajoutez au moins un niveau de pourquoi.');
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });

    final result = await Result.guard(() async {
      final clock = ref.read(clockProvider);
      final project = await ref.read(projectRepositoryProvider).getCurrent();
      if (project == null) throw StateError('Aucun projet actif.');
      final session = FiveWhysSession(
        id: _sessionId,
        problem: problem,
        whys: whys,
        rootCause: _rootCause ?? whys.last,
      );
      // Persist as journal + optional tasks (no dedicated repo table in memory yet)
      String? taskId;
      if (createTasks) {
        final project =
            await ref.read(projectRepositoryProvider).getCurrent();
        if (project != null) {
          taskId = _uuid.v4();
          await ref.read(taskRepositoryProvider).save(Task(
                id: taskId,
                stageId: project.currentStageId,
                title: 'Agir sur : ${session.rootCause}',
                status: TaskStatus.todo,
                origin: TaskOrigin.suggested,
                note: 'Issu des 5 pourquoi : $problem',
              ));
        }
      }
      await ref.read(workshopRepositoryProvider).save(WorkshopSession(
        id: session.id,
        projectId: project.id,
        kind: WorkshopKind.fiveWhys,
        title: session.problem,
        summary: session.rootCause ?? '',
        content: {
          'problem': session.problem,
          for (var i = 0; i < session.whys.length; i++) 'why${i + 1}': session.whys[i],
          'rootCause': session.rootCause ?? '',
        },
        createdAt: clock.now(),
        linkedTaskId: taskId,
      ));
      await ref.read(journalRepositoryProvider).add(JournalEntry(
            id: _uuid.v4(),
            kind: JournalKind.workshop,
            title: 'Session 5 pourquoi',
            summary:
                '${session.problem} → ${session.rootCause ?? ''}',
            linkedEntityType: 'five_whys',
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
          child: Text('5 pourquoi', style: AppText.title),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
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
                  AppTextArea(
                    controller: _problemCtrl,
                    label: 'Quel blocage voulez-vous comprendre ?',
                    hint: 'Une phrase',
                    minLines: 2,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 24),
                  for (var i = 0; i < _visibleLevels; i++) ...[
                    Text(
                      i == 0
                          ? 'Pourquoi cela arrive-t-il ?'
                          : 'Pourquoi : ${_whyCtrls[i - 1].text.trim().isEmpty ? '…' : _whyCtrls[i - 1].text.trim()} ?',
                      style: AppText.uiStrong,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      decoration: i == _visibleLevels - 1 &&
                              _rootCause != null &&
                              _rootCause == _whyCtrls[i].text.trim()
                          ? BoxDecoration(
                              border: Border.all(
                                  color: AppColors.ink950, width: 2),
                              borderRadius:
                                  BorderRadius.circular(AppRadius.sm),
                            )
                          : null,
                      padding: const EdgeInsets.all(4),
                      child: AppTextField(
                        controller: _whyCtrls[i],
                        hint: 'Réponse niveau ${i + 1}',
                        onChanged: (v) => _onWhyChanged(i, v),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: AppButton(
                        label: 'C\'est la cause racine',
                        variant: AppButtonVariant.discrete,
                        size: AppButtonSize.small,
                        onPressed: () => _markRoot(i),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_visibleLevels < 5)
                    AppButton(
                      label: 'Un pourquoi de plus',
                      variant: AppButtonVariant.secondary,
                      onPressed: () =>
                          setState(() => _visibleLevels++),
                    ),
                  if (_rootCause != null && _rootCause!.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: AppColors.ink950, width: 2),
                        borderRadius:
                            BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Cause racine', style: AppText.heading),
                          const SizedBox(height: 4),
                          Text(_rootCause!, style: AppText.body),
                        ],
                      ),
                    ),
                  ],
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
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AppButton(
                label: 'Créer les tâches',
                variant: AppButtonVariant.secondary,
                onPressed: _busy ? null : () => _save(createTasks: true),
              ),
              const SizedBox(width: 8),
              AppButton(
                label: 'Enregistrer la session',
                variant: AppButtonVariant.primary,
                loading: _busy,
                onPressed: _busy ? null : () => _save(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Entry page for workshops space.
class WorkshopsHubScreen extends StatelessWidget {
  const WorkshopsHubScreen({super.key, required this.onOpen});

  final void Function(String id, String label) onOpen;

  @override
  Widget build(BuildContext context) {
    final cards = [
      ('bmc', 'Business Model Canvas', AppIcons.briefcase),
      ('pitches', 'Pitchs', AppIcons.message),
      ('dt', 'Design thinking', AppIcons.idea),
      ('5w', '5 pourquoi', AppIcons.flag),
    ];
    return GridView.count(
      padding: const EdgeInsets.all(24),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.2,
      children: [
        for (final c in cards)
          AppCard(
            onTap: () => onOpen(c.$1, c.$2),
            child: Row(
              children: [
                AppIcon(c.$3, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(c.$2, style: AppText.uiStrong),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
