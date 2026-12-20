import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';
import '../../core/l10n/app_strings.dart';
import '../buttons/app_button.dart';

/// Brief confirmation dialog — not for multi-field forms (those use windows).
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required String title,
  required Widget content,
  String? primaryLabel,
  String? secondaryLabel,
  VoidCallback? onPrimary,
  bool barrierDismissible = true,
  double width = 480,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: 'dismiss',
    barrierColor: AppColors.ink950.withValues(alpha: 0.35),
    transitionDuration: AppDurations.dialogEnter,
    pageBuilder: (ctx, anim, secondary) {
      return Center(
        child: _AppDialogFrame(
          title: title,
          width: width,
          primaryLabel: primaryLabel,
          secondaryLabel: secondaryLabel ?? AppStrings.cancel,
          onPrimary: onPrimary,
          child: content,
        ),
      );
    },
    transitionBuilder: (ctx, anim, secondary, child) {
      final curved = CurvedAnimation(parent: anim, curve: AppCurves.enter);
      if (animationsDisabled(ctx)) {
        return FadeTransition(opacity: curved, child: child);
      }
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.02),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

class _AppDialogFrame extends StatelessWidget {
  const _AppDialogFrame({
    required this.title,
    required this.child,
    required this.width,
    this.primaryLabel,
    this.secondaryLabel,
    this.onPrimary,
  });

  final String title;
  final Widget child;
  final double width;
  final String? primaryLabel;
  final String? secondaryLabel;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
      },
      child: Actions(
        actions: {
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              Navigator.of(context).pop();
              return null;
            },
          ),
        },
        child: Material(
          color: AppColors.paper,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            side: const BorderSide(color: AppColors.ink200, width: 1),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width, minWidth: 320),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Text(title, style: AppText.title),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: child,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppColors.ink200, width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (secondaryLabel != null)
                        AppButton(
                          label: secondaryLabel!,
                          variant: AppButtonVariant.secondary,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      if (primaryLabel != null) ...[
                        const SizedBox(width: 8),
                        AppButton(
                          label: primaryLabel!,
                          variant: AppButtonVariant.dark,
                          onPressed: () {
                            onPrimary?.call();
                            Navigator.of(context).pop(true);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
