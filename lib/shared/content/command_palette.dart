import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';
import '../../core/l10n/app_strings.dart';

class CommandItem {
  const CommandItem({
    required this.id,
    required this.label,
    this.subtitle,
    this.icon,
    this.shortcut,
  });

  final String id;
  final String label;
  final String? subtitle;
  final IconData? icon;
  final String? shortcut;
}

/// Ctrl/Cmd+K command palette.
Future<CommandItem?> showCommandPalette(
  BuildContext context, {
  required List<CommandItem> items,
}) {
  return showGeneralDialog<CommandItem>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'dismiss',
    barrierColor: AppColors.ink950.withValues(alpha: 0.35),
    transitionDuration: AppDurations.dialogEnter,
    pageBuilder: (ctx, a, s) => _CommandPaletteBody(items: items),
    transitionBuilder: (ctx, anim, _, child) {
      final c = CurvedAnimation(parent: anim, curve: AppCurves.enter);
      return FadeTransition(
        opacity: c,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.98, end: 1).animate(c),
          child: child,
        ),
      );
    },
  );
}

class _CommandPaletteBody extends StatefulWidget {
  const _CommandPaletteBody({required this.items});
  final List<CommandItem> items;

  @override
  State<_CommandPaletteBody> createState() => _CommandPaletteBodyState();
}

class _CommandPaletteBodyState extends State<_CommandPaletteBody> {
  final _controller = TextEditingController();
  int _index = 0;
  late List<CommandItem> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = widget.items;
    _controller.addListener(_filter);
  }

  void _filter() {
    final q = _controller.text.trim().toLowerCase();
    setState(() {
      _filtered = q.isEmpty
          ? widget.items
          : widget.items
              .where((e) =>
                  e.label.toLowerCase().contains(q) ||
                  (e.subtitle?.toLowerCase().contains(q) ?? false))
              .toList();
      _index = 0;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(CommandItem item) => Navigator.of(context).pop(item);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() => _index = (_index + 1).clamp(0, _filtered.length - 1));
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() => _index = (_index - 1).clamp(0, _filtered.length - 1));
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.enter && _filtered.isNotEmpty) {
      _select(_filtered[_index]);
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      Navigator.of(context).pop();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: AppColors.paper,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: const BorderSide(color: AppColors.ink200),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 400),
          child: Focus(
            autofocus: true,
            onKeyEvent: _onKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    style: AppText.ui,
                    cursorColor: AppColors.ink950,
                    decoration: InputDecoration(
                      hintText: AppStrings.search,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 8, right: 4),
                        child: AppIcon(AppIcons.search, size: 16),
                      ),
                      prefixIconConstraints:
                          const BoxConstraints(minWidth: 28, minHeight: 28),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        borderSide: const BorderSide(color: AppColors.ink200),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 8),
                      isDense: true,
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.ink200),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: _filtered.length,
                    itemBuilder: (context, i) {
                      final item = _filtered[i];
                      final selected = i == _index;
                      return AppPressable(
                        onTap: () => _select(item),
                        hoverColor: AppColors.ink100,
                        child: Container(
                          color: selected ? AppColors.ink100 : null,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          child: Row(
                            children: [
                              if (item.icon != null) ...[
                                AppIcon(item.icon!, size: 16),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.label, style: AppText.ui),
                                    if (item.subtitle != null)
                                      Text(
                                        item.subtitle!,
                                        style: AppText.caption
                                            .copyWith(color: AppColors.ink500),
                                      ),
                                  ],
                                ),
                              ),
                              if (item.shortcut != null)
                                Text(
                                  item.shortcut!,
                                  style: AppText.caption
                                      .copyWith(color: AppColors.ink400),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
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
