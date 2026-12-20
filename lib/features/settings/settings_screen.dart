import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/result/result.dart';
import '../../core/windows/ui_state.dart';
import '../../data/providers.dart';
import '../../data/demo_actions.dart';
import '../../design/design.dart';
import '../../shared/shared.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _section = 0;
  String? _error;
  bool _saving = false;

  static const _sections = [
    'Général',
    'Affichage',
    'Accessibilité',
    'Notifications',
    'Données',
    'À propos',
  ];

  Future<void> _update(UiState Function(UiState) transform) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final result = await Result.guard(() async {
      final repo = ref.read(uiStateRepositoryProvider);
      final current = await repo.get();
      await repo.save(transform(current));
    }, fallback: 'Enregistrement des préférences impossible.');

    if (!mounted) return;
    setState(() => _saving = false);
    result.when(
      success: (_) {},
      failure: (msg, _) => setState(() => _error = msg),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiAsync = ref.watch(uiStateProvider);

    return uiAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(24),
        child: AppSkeletonText(lines: 4),
      ),
      error: (e, _) => Center(
        child: InlineBanner(
          isError: true,
          message: 'Préférences indisponibles : $e',
          actions: [
            AppButton(
              label: AppStrings.retry,
              variant: AppButtonVariant.secondary,
              onPressed: () => ref.invalidate(uiStateProvider),
            ),
          ],
        ),
      ),
      data: (ui) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 200,
              color: AppColors.chromeSurface,
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  for (var i = 0; i < _sections.length; i++)
                    AppPressable(
                      onTap: () => setState(() => _section = i),
                      hoverColor: AppColors.ink100,
                      child: Container(
                        height: AppSizes.listRow,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        color: i == _section
                            ? AppColors.selectionBackground
                            : null,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _sections[i],
                          style: AppText.ui.copyWith(
                            fontWeight:
                                i == _section ? FontWeight.w600 : null,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: InlineBanner(isError: true, message: _error!),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: _buildSection(ui),
                      ),
                    ),
                  ),
                  if (_saving)
                    const LinearProgressIndicator(
                      minHeight: 2,
                      color: AppColors.ink950,
                      backgroundColor: AppColors.ink100,
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSection(UiState ui) {
    switch (_section) {
      case 0:
        return _GeneralSection();
      case 1:
        return _DisplaySection(ui: ui, onUpdate: _update);
      case 2:
        return _A11ySection(ui: ui, onUpdate: _update);
      case 3:
        return _NotificationsSection();
      case 4:
        return _DataSection(
          onReloadDemo: () async {
            final result = await Result.guard(() async {
              await reloadDemoData(ref);
            }, fallback: 'Rechargement démo impossible.');
            if (!mounted) return;
            result.when(
              success: (_) {
                AppToast.show(context,
                    message: 'Données de démonstration rechargées');
                setState(() => _error = null);
              },
              failure: (msg, _) => setState(() => _error = msg),
            );
          },
        );
      default:
        return const _AboutSection();
    }
  }
}

class _GeneralSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Général', style: AppText.title),
        const SizedBox(height: 8),
        Text(
          'Langue : français (interface).',
          style: AppText.ui.copyWith(color: AppColors.ink600),
        ),
        const SizedBox(height: 12),
        Text(
          'Fuseau : système local.',
          style: AppText.ui.copyWith(color: AppColors.ink600),
        ),
      ],
    );
  }
}

class _DisplaySection extends StatelessWidget {
  const _DisplaySection({required this.ui, required this.onUpdate});

  final UiState ui;
  final Future<void> Function(UiState Function(UiState)) onUpdate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Affichage', style: AppText.title),
        const SizedBox(height: 16),
        Text('Zoom de l\'interface', style: AppText.uiStrong),
        const SizedBox(height: 8),
        Row(
          children: [
            AppButton(
              label: '−',
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.small,
              onPressed: () => onUpdate(
                (s) => s.copyWith(zoom: (s.zoom - 0.1).clamp(0.8, 1.5)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text('${(ui.zoom * 100).round()} %', style: AppText.ui),
            ),
            AppButton(
              label: '+',
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.small,
              onPressed: () => onUpdate(
                (s) => s.copyWith(zoom: (s.zoom + 0.1).clamp(0.8, 1.5)),
              ),
            ),
            const SizedBox(width: 12),
            AppButton(
              label: '100 %',
              variant: AppButtonVariant.discrete,
              size: AppButtonSize.small,
              onPressed: () => onUpdate((s) => s.copyWith(zoom: 1.0)),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text('Densité', style: AppText.uiStrong),
        const SizedBox(height: 8),
        Row(
          children: [
            AppChip(
              label: 'Confortable',
              selected: ui.density == UiDensity.comfortable,
              onTap: () => onUpdate(
                (s) => s.copyWith(density: UiDensity.comfortable),
              ),
            ),
            const SizedBox(width: 8),
            AppChip(
              label: 'Compacte',
              selected: ui.density == UiDensity.compact,
              onTap: () =>
                  onUpdate((s) => s.copyWith(density: UiDensity.compact)),
            ),
          ],
        ),
        const SizedBox(height: 20),
        AppSwitch(
          label: 'Volet de navigation visible',
          value: ui.navPaneVisible,
          onChanged: (v) => onUpdate((s) => s.copyWith(navPaneVisible: v)),
        ),
        const SizedBox(height: 8),
        AppSwitch(
          label: 'Barre d\'état visible',
          value: ui.statusBarVisible,
          onChanged: (v) => onUpdate((s) => s.copyWith(statusBarVisible: v)),
        ),
      ],
    );
  }
}

class _A11ySection extends StatelessWidget {
  const _A11ySection({required this.ui, required this.onUpdate});

  final UiState ui;
  final Future<void> Function(UiState Function(UiState)) onUpdate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Accessibilité', style: AppText.title),
        const SizedBox(height: 16),
        AppSwitch(
          label: 'Réduire les animations',
          value: ui.reduceAnimations,
          onChanged: (v) =>
              onUpdate((s) => s.copyWith(reduceAnimations: v)),
        ),
        const SizedBox(height: 8),
        Text(
          'Lorsque cette option est active, les transitions sont instantanées '
          'et les effets de mouvement sont désactivés.',
          style: AppText.caption.copyWith(color: AppColors.ink500),
        ),
        const SizedBox(height: 20),
        Text('Clavier', style: AppText.uiStrong),
        const SizedBox(height: 8),
        Text(
          '• Échap : fermer dialogue / annuler\n'
          '• Ctrl+Entrée : valider un formulaire\n'
          '• Ctrl+K : palette de commandes\n'
          '• Ctrl+B : afficher / masquer le volet de navigation',
          style: AppText.ui.copyWith(color: AppColors.ink600, height: 1.5),
        ),
        const SizedBox(height: 20),
        Text('Contraste', style: AppText.uiStrong),
        const SizedBox(height: 8),
        Text(
          'L\'interface utilise une échelle d\'encre monochrome et un seul '
          'bleu d\'action. Les états d\'erreur utilisent le rouge danger uniquement pour le texte d\'erreur.',
          style: AppText.ui.copyWith(color: AppColors.ink600),
        ),
      ],
    );
  }
}

class _NotificationsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Notifications', style: AppText.title),
        const SizedBox(height: 8),
        Text(
          'Les notifications système arriveront avec la synchronisation multi-appareils. '
          'Pour l\'instant, les retours passent par des toasts dans l\'application.',
          style: AppText.ui.copyWith(color: AppColors.ink600),
        ),
      ],
    );
  }
}

class _DataSection extends StatelessWidget {
  const _DataSection({required this.onReloadDemo});

  final VoidCallback onReloadDemo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Données', style: AppText.title),
        const SizedBox(height: 16),
        Text(
          'Les données sont stockées localement (mémoire en développement, SQLite en production).',
          style: AppText.ui.copyWith(color: AppColors.ink600),
        ),
        const SizedBox(height: 16),
        AppButton(
          label: 'Recharger les données de démonstration',
          variant: AppButtonVariant.dark,
          onPressed: onReloadDemo,
        ),
        const SizedBox(height: 8),
        Text(
          'Remplace le projet courant par AgriLink (démo).',
          style: AppText.caption.copyWith(color: AppColors.ink500),
        ),
      ],
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('À propos', style: AppText.title),
        const SizedBox(height: 12),
        Text(AppStrings.appName, style: AppText.heading),
        const SizedBox(height: 4),
        Text(AppStrings.appTagline,
            style: AppText.ui.copyWith(color: AppColors.ink600)),
        const SizedBox(height: 16),
        Text('Version 0.1.0-dev', style: AppText.caption),
        const SizedBox(height: 8),
        Text(
          'Flutter · Riverpod · go_router · Drift (prévu)\n'
          'Design system plat, style Windows.',
          style: AppText.caption.copyWith(color: AppColors.ink500),
        ),
      ],
    );
  }
}
