import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/result/result.dart';
import '../../design/design.dart';
import '../../shared/buttons/app_button.dart';
import '../../shared/inputs/app_checkbox.dart';
import '../../shared/inputs/app_select.dart';
import '../../shared/inputs/app_text_field.dart';
import '../../shared/feedback/inline_banner.dart';
import 'onboarding_controller.dart';
import 'onboarding_state.dart';

const _stepTitles = [
  'Bienvenue',
  'L\'idée',
  'L\'équipe',
  'Le temps de chacun',
  'Feuille de route',
  'Pacte d\'équipe',
];

/// Assistant window: vertical step list left, content right, fixed footer.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  String? _error;
  bool _busy = false;
  final _nameCtrl = TextEditingController();
  final _problemCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  final _memberNameCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _problemCtrl.dispose();
    _targetCtrl.dispose();
    _memberNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final ctrl = ref.read(onboardingDraftProvider.notifier);
    final draft = ref.read(onboardingDraftProvider);

    // Sync idea fields
    if (draft.step == 1) {
      ctrl.updateIdea(
        name: _nameCtrl.text,
        problem: _problemCtrl.text,
        target: _targetCtrl.text,
      );
    }

    final err = ctrl.validate();
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    setState(() => _error = null);

    if (draft.step == 3) {
      // Generate roadmap when entering step 4
      setState(() => _busy = true);
      final result = await ctrl.generateRoadmap();
      setState(() => _busy = false);
      if (!mounted) return;
      result.when(
        success: (_) => ctrl.goTo(4),
        failure: (msg, _) => setState(() => _error = msg),
      );
      return;
    }

    if (draft.step == 5) {
      setState(() => _busy = true);
      final result = await ctrl.createProject();
      setState(() => _busy = false);
      if (!mounted) return;
      result.when(
        success: (_) {
          ctrl.reset();
          context.go('/shell');
        },
        failure: (msg, _) => setState(() => _error = msg),
      );
      return;
    }

    ctrl.next();
  }

  void _back() {
    setState(() => _error = null);
    ref.read(onboardingDraftProvider.notifier).back();
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(onboardingDraftProvider);
    final step = draft.step;

    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
      },
      child: Actions(
        actions: {
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              if (step > 0) {
                _back();
              } else {
                context.go('/dev');
              }
              return null;
            },
          ),
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (!_busy) _continue();
              return null;
            },
          ),
        },
        child: Scaffold(
          backgroundColor: AppColors.paper,
          body: Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Left step indicator
                    Container(
                      width: 200,
                      color: AppColors.chromeSurface,
                      padding: const EdgeInsets.symmetric(
                          vertical: 24, horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppStrings.appName, style: AppText.uiStrong),
                          const SizedBox(height: 24),
                          for (var i = 0; i < _stepTitles.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Text(
                                '${i + 1}. ${_stepTitles[i]}',
                                style: AppText.ui.copyWith(
                                  fontWeight: i == step
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  color: i == step
                                      ? AppColors.ink950
                                      : (i < step
                                          ? AppColors.ink600
                                          : AppColors.ink400),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Content
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(_stepTitles[step], style: AppText.title),
                                const SizedBox(height: 8),
                                if (_error != null) ...[
                                  InlineBanner(
                                    isError: true,
                                    message: _error!,
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                _buildStep(draft, step),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Footer
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: const BoxDecoration(
                  color: AppColors.chromeSurface,
                  border: Border(
                    top: BorderSide(color: AppColors.ink200, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    AppButton(
                      label: AppStrings.cancel,
                      variant: AppButtonVariant.discrete,
                      onPressed: () => context.go('/dev'),
                    ),
                    const Spacer(),
                    if (step > 0)
                      AppButton(
                        label: AppStrings.back,
                        variant: AppButtonVariant.secondary,
                        onPressed: _busy ? null : _back,
                      ),
                    const SizedBox(width: 8),
                    AppButton(
                      label: step == 5
                          ? AppStrings.createProject
                          : (step == 0
                              ? 'Commencer'
                              : AppStrings.continueLabel),
                      variant: step == 5
                          ? AppButtonVariant.primary
                          : AppButtonVariant.dark,
                      loading: _busy,
                      onPressed: _busy ? null : _continue,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(OnboardingDraft draft, int step) {
    switch (step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.appTagline, style: AppText.body),
            const SizedBox(height: 16),
            Text(
              'En 15 à 20 minutes, votre équipe aura une feuille de route et un pacte.',
              style: AppText.ui.copyWith(color: AppColors.ink500),
            ),
          ],
        );
      case 1:
        return Column(
          children: [
            AppTextField(
              controller: _nameCtrl,
              label: 'Nom du projet',
              hint: 'Ex. AgriLink',
            ),
            const SizedBox(height: 12),
            AppTextArea(
              controller: _problemCtrl,
              label: 'Quel problème résolvez-vous ?',
              hint: 'Une phrase claire',
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _targetCtrl,
              label: 'Pour qui ?',
              hint: 'Public cible',
            ),
            const SizedBox(height: 12),
            AppSelect<String>(
              label: 'Où en êtes-vous ?',
              value: draft.currentLevel,
              items: const [
                'juste une idée',
                'problème exploré',
                'prototype',
                'premiers utilisateurs',
                'premiers revenus',
              ],
              onChanged: (v) {
                if (v != null) {
                  ref
                      .read(onboardingDraftProvider.notifier)
                      .updateIdea(level: v);
                }
              },
            ),
          ],
        );
      case 2:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Ajoutez les membres par nom. L\'invitation est simulée.',
              style: AppText.ui.copyWith(color: AppColors.ink500),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _memberNameCtrl,
                    hint: 'Nom du membre',
                    onSubmitted: (_) => _addMember(),
                  ),
                ),
                const SizedBox(width: 8),
                AppButton(
                  label: 'Ajouter',
                  variant: AppButtonVariant.secondary,
                  onPressed: _addMember,
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < draft.members.length; i++)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(draft.members[i].name, style: AppText.ui),
                subtitle: Text(
                  draft.members[i].role.isEmpty
                      ? 'membre'
                      : draft.members[i].role,
                  style: AppText.caption,
                ),
                trailing: IconButton(
                  icon: const AppIcon(AppIcons.trash, size: 16),
                  onPressed: () {
                    final list = [...draft.members]..removeAt(i);
                    ref
                        .read(onboardingDraftProvider.notifier)
                        .setMembers(list);
                  },
                ),
              ),
          ],
        );
      case 3:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Soyez réalistes : mieux vaut 3 heures tenues que 10 promises.',
              style: AppText.ui.copyWith(color: AppColors.ink500),
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < draft.members.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(draft.members[i].name, style: AppText.ui),
                    ),
                    SizedBox(
                      width: 100,
                      child: AppTextField(
                        hint: 'h/sem',
                        controller: TextEditingController(
                          text: '${draft.members[i].weeklyHours}',
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (v) {
                          final h = int.tryParse(v) ?? 5;
                          ref
                              .read(onboardingDraftProvider.notifier)
                              .updateMemberHours(i, h);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              'Total : ${draft.members.fold<int>(0, (s, m) => s + m.weeklyHours)} h / semaine',
              style: AppText.uiStrong,
            ),
          ],
        );
      case 4:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Brouillon généré — à valider. Vous pouvez le réordonner plus tard.',
              style: AppText.caption.copyWith(color: AppColors.ink500),
            ),
            const SizedBox(height: 12),
            if (draft.stages.isEmpty)
              Text('Génération…', style: AppText.ui)
            else
              for (var i = 0; i < draft.stages.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.ink200),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${i + 1}. ${draft.stages[i].name}',
                            style: AppText.uiStrong),
                        if (draft.stages[i].objective.isNotEmpty)
                          Text(draft.stages[i].objective,
                              style: AppText.caption),
                      ],
                    ),
                  ),
                ),
          ],
        );
      case 5:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextArea(
              label: 'Rôles et parts',
              hint: 'Qui fait quoi, répartition éventuelle',
              minLines: 2,
              maxLines: 4,
              onChanged: (v) => ref
                  .read(onboardingDraftProvider.notifier)
                  .updatePact(roles: v),
            ),
            const SizedBox(height: 12),
            AppSelect<String>(
              label: 'Comment on décide',
              value: draft.decisionRules,
              items: const [
                'consensus',
                'majorité',
                'la coordination décide',
              ],
              onChanged: (v) {
                if (v != null) {
                  ref
                      .read(onboardingDraftProvider.notifier)
                      .updatePact(decisions: v);
                }
              },
            ),
            const SizedBox(height: 12),
            AppTextArea(
              label: 'Si quelqu\'un part',
              hint: 'Règles de départ (suggestion libre)',
              minLines: 2,
              maxLines: 3,
              onChanged: (v) => ref
                  .read(onboardingDraftProvider.notifier)
                  .updatePact(departure: v),
            ),
            const SizedBox(height: 12),
            AppCheckbox(
              value: draft.pactReviewed,
              label:
                  'Nous avons relu ce pacte (sans valeur juridique — à faire valider si besoin)',
              onChanged: (v) => ref
                  .read(onboardingDraftProvider.notifier)
                  .updatePact(reviewed: v ?? false),
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  void _addMember() {
    final name = _memberNameCtrl.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Indiquez un nom.');
      return;
    }
    final draft = ref.read(onboardingDraftProvider);
    ref.read(onboardingDraftProvider.notifier).setMembers([
      ...draft.members,
      OnboardingMember(name: name),
    ]);
    _memberNameCtrl.clear();
    setState(() => _error = null);
  }
}
