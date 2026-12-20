import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

/// Debug screen that presents every motion component with Replay + reduce toggle.
class MotionScreen extends StatefulWidget {
  const MotionScreen({super.key});

  @override
  State<MotionScreen> createState() => _MotionScreenState();
}

class _MotionScreenState extends State<MotionScreen> {
  bool _forceReduced = false;
  int _replayToken = 0;
  bool _expanded = false;
  double _progress = 0.0;
  int _countTarget = 42;

  void _replayAll() {
    setState(() {
      _replayToken++;
      _progress = 0;
      _countTarget = _countTarget == 42 ? 87 : 42;
    });
    // Kick progress bar after a frame
    Future<void>.delayed(const Duration(milliseconds: 50), () {
      if (mounted) setState(() => _progress = 0.72);
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() => _progress = 0.72);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: _forceReduced),
      child: Scaffold(
        backgroundColor: AppColors.contentSurface,
        body: Column(
          children: [
            // Toolbar
            Container(
              height: AppSizes.commandBar,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              decoration: const BoxDecoration(
                color: AppColors.chromeSurface,
                border: Border(
                  bottom: BorderSide(color: AppColors.ink200, width: 1),
                ),
              ),
              child: Row(
                children: [
                  Text('Motion system', style: AppText.uiStrong),
                  const Spacer(),
                  Text('Réduire les animations', style: AppText.chrome),
                  const SizedBox(width: AppSpace.sm),
                  Switch(
                    value: _forceReduced,
                    onChanged: (v) => setState(() => _forceReduced = v),
                  ),
                  const SizedBox(width: AppSpace.lg),
                  OutlinedButton(
                    onPressed: _replayAll,
                    child: const Text('Rejouer'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpace.xl),
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: AppSizes.maxReadingWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Animations discrètes, transform + opacity uniquement.',
                        style: AppText.body.copyWith(color: AppColors.ink500),
                      ),
                      const SizedBox(height: AppSpace.xxl),

                      _label('AppFadeIn'),
                      AppFadeIn(
                        key: ValueKey('fade_$_replayToken'),
                        child: _demoCard('Apparition en fondu'),
                      ),
                      const SizedBox(height: AppSpace.xl),

                      _label('AppSlideFade (up, 8 px)'),
                      AppSlideFade(
                        key: ValueKey('slide_$_replayToken'),
                        direction: AppSlideDirection.up,
                        distance: 8,
                        child: _demoCard('Glissement + fondu'),
                      ),
                      const SizedBox(height: AppSpace.xl),

                      _label('AppStagger (cascade, max 6)'),
                      AppStagger(
                        key: ValueKey('stagger_$_replayToken'),
                        children: [
                          for (var i = 1; i <= 5; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: _demoCard('Élément $i'),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.xl),

                      _label('AppExpand + chevron'),
                      Row(
                        children: [
                          AppPressable(
                            onTap: () =>
                                setState(() => _expanded = !_expanded),
                            hoverColor: AppColors.ink100,
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AppRotateChevron(
                                    expanded: _expanded,
                                    child: const AppIcon(
                                      AppIcons.chevronRight,
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _expanded ? 'Replier' : 'Déplier',
                                    style: AppText.ui,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      AppExpand(
                        expanded: _expanded,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: _demoCard(
                            'Contenu déplié avec hauteur animée (220 ms).',
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xl),

                      _label('AppCountUp'),
                      AppCountUp(
                        key: ValueKey('count_$_replayToken'),
                        value: _countTarget.toDouble(),
                        style: AppText.title,
                        suffix: ' %',
                      ),
                      const SizedBox(height: AppSpace.xl),

                      _label('AppPressable (survol + appui 98 %)'),
                      AppPressable(
                        onTap: () {},
                        hoverColor: AppColors.ink100,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.ink200),
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                          ),
                          child: Text('Cliquer / survoler', style: AppText.ui),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xl),

                      _label('AppSkeleton (balayage 1,4 s)'),
                      const AppSkeleton(width: 280, height: 14),
                      const SizedBox(height: 8),
                      const AppSkeleton(width: 200, height: 14),
                      const SizedBox(height: 8),
                      const AppSkeletonText(lines: 2),
                      const SizedBox(height: AppSpace.xl),

                      _label('Barre de progression (400 ms)'),
                      TweenAnimationBuilder<double>(
                        key: ValueKey('prog_$_replayToken'),
                        tween: Tween(begin: 0, end: _progress),
                        duration: effectiveDuration(
                          context,
                          AppDurations.progress,
                        ),
                        curve: AppCurves.move,
                        builder: (context, value, _) {
                          return ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppRadius.sm),
                            child: LinearProgressIndicator(
                              value: value,
                              minHeight: 4,
                              backgroundColor: AppColors.ink100,
                              color: AppColors.ink950,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpace.xxl),

                      Text(
                        'Avec « Réduire les animations » : uniquement des fondus courts, aucun déplacement.',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Text(text, style: AppText.heading),
    );
  }

  Widget _demoCard(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border.all(color: AppColors.ink200, width: 1),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(text, style: AppText.ui),
    );
  }
}
