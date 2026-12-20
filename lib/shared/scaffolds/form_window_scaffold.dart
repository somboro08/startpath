import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/result/result.dart';
import '../../design/design.dart';
import '../../shared/buttons/app_button.dart';
import '../../shared/structure/app_dialog.dart';

/// Standard form window layout: scrollable body + fixed footer
/// (Cancel + primary blue Validate). Handles Esc and dirty confirmation.
class FormWindowScaffold extends StatefulWidget {
  const FormWindowScaffold({
    super.key,
    required this.title,
    required this.child,
    required this.onSubmit,
    this.onCancel,
    this.submitLabel,
    this.cancelLabel,
    this.isDirty = false,
    this.submitting = false,
    this.leadingAction,
    this.width = 560,
  });

  final String title;
  final Widget child;
  final Future<Result<void>> Function() onSubmit;
  final VoidCallback? onCancel;
  final String? submitLabel;
  final String? cancelLabel;
  final bool isDirty;
  final bool submitting;
  final Widget? leadingAction;
  final double width;

  @override
  State<FormWindowScaffold> createState() => _FormWindowScaffoldState();
}

class _FormWindowScaffoldState extends State<FormWindowScaffold> {
  String? _error;

  Future<void> _submit() async {
    setState(() => _error = null);
    final result = await widget.onSubmit();
    if (!mounted) return;
    result.when(
      success: (_) {
        Navigator.of(context).maybePop(true);
      },
      failure: (msg, _) {
        setState(() => _error = msg);
      },
    );
  }

  Future<void> _cancel() async {
    if (widget.isDirty) {
      final choice = await showAppDialog<String>(
        context: context,
        title: 'Fermer sans enregistrer ?',
        content: const Text(
          'Des modifications non enregistrées seront perdues.',
          style: TextStyle(fontSize: 13, height: 18 / 13),
        ),
        primaryLabel: 'Enregistrer',
        secondaryLabel: 'Ne pas enregistrer',
        onPrimary: () {},
      );
      if (choice == true) {
        await _submit();
        return;
      }
      // secondary pops with null — treat as discard
    }
    widget.onCancel?.call();
    if (mounted) Navigator.of(context).maybePop(false);
  }

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: const {
        SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
        SingleActivator(LogicalKeyboardKey.enter, control: true):
            ActivateIntent(),
      },
      child: Actions(
        actions: {
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              _cancel();
              return null;
            },
          ),
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              if (!widget.submitting) _submit();
              return null;
            },
          ),
        },
        child: Material(
          color: AppColors.paper,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: widget.width,
                minWidth: 420,
                maxHeight: MediaQuery.sizeOf(context).height * 0.9,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Title bar
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Text(widget.title, style: AppText.title),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        _error!,
                        style: AppText.caption
                            .copyWith(color: AppColors.danger600),
                      ),
                    ),
                  // Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      child: widget.child,
                    ),
                  ),
                  // Footer
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: const BoxDecoration(
                      color: AppColors.chromeSurface,
                      border: Border(
                        top: BorderSide(color: AppColors.ink200, width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        if (widget.leadingAction != null) widget.leadingAction!,
                        const Spacer(),
                        AppButton(
                          label: widget.cancelLabel ?? AppStrings.cancel,
                          variant: AppButtonVariant.secondary,
                          onPressed: widget.submitting ? null : _cancel,
                        ),
                        const SizedBox(width: 8),
                        AppButton(
                          label: widget.submitLabel ?? AppStrings.validate,
                          variant: AppButtonVariant.primary,
                          loading: widget.submitting,
                          onPressed: widget.submitting ? null : _submit,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Document window scaffold with optional status line.
class DocumentWindowScaffold extends StatelessWidget {
  const DocumentWindowScaffold({
    super.key,
    required this.title,
    required this.child,
    this.commandBar,
    this.statusLeft,
    this.statusRight,
  });

  final String title;
  final Widget child;
  final Widget? commandBar;
  final Widget? statusLeft;
  final Widget? statusRight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.centerLeft,
            decoration: const BoxDecoration(
              color: AppColors.chromeSurface,
              border:
                  Border(bottom: BorderSide(color: AppColors.ink200, width: 1)),
            ),
            child: Text(title, style: AppText.uiStrong),
          ),
          if (commandBar != null) commandBar!,
          Expanded(child: child),
          Container(
            height: AppSizes.statusBar,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: const BoxDecoration(
              color: AppColors.statusSurface,
              border:
                  Border(top: BorderSide(color: AppColors.ink200, width: 1)),
            ),
            child: Row(
              children: [
                if (statusLeft != null)
                  DefaultTextStyle(
                    style: AppText.chrome.copyWith(color: AppColors.ink600),
                    child: statusLeft!,
                  ),
                const Spacer(),
                if (statusRight != null)
                  DefaultTextStyle(
                    style: AppText.chrome.copyWith(color: AppColors.ink600),
                    child: statusRight!,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
