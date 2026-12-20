import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/design.dart';

class MenuBarItem {
  const MenuBarItem({
    required this.label,
    required this.items,
    this.accelerator,
  });

  final String label;
  final List<MenuEntry> items;
  /// Letter used with Alt (e.g. 'F' for Fichier).
  final String? accelerator;
}

class MenuEntry {
  const MenuEntry({
    required this.label,
    this.shortcut,
    this.onPressed,
    this.enabled = true,
    this.checked,
    this.divider = false,
  });

  final String label;
  final String? shortcut;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool? checked;
  final bool divider;

  static const MenuEntry separator = MenuEntry(label: '', divider: true);
}

/// Simple menu bar 28 px with PopupMenus (keyboard accelerators via shortcuts layer).
class AppMenuBar extends StatelessWidget {
  const AppMenuBar({super.key, required this.menus});

  final List<MenuBarItem> menus;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppSizes.menuBar,
      color: AppColors.chromeSurface,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          for (final menu in menus)
            PopupMenuButton<int>(
              tooltip: menu.label,
              padding: EdgeInsets.zero,
              offset: const Offset(0, AppSizes.menuBar),
              itemBuilder: (context) {
                final entries = <PopupMenuEntry<int>>[];
                for (var i = 0; i < menu.items.length; i++) {
                  final e = menu.items[i];
                  if (e.divider) {
                    entries.add(const PopupMenuDivider(height: 1));
                    continue;
                  }
                  entries.add(
                    PopupMenuItem<int>(
                      value: i,
                      enabled: e.enabled,
                      height: 28,
                      child: Row(
                        children: [
                          if (e.checked != null)
                            SizedBox(
                              width: 18,
                              child: e.checked!
                                  ? const AppIcon(AppIcons.check, size: 12)
                                  : null,
                            ),
                          Expanded(
                            child: Text(e.label, style: AppText.chrome),
                          ),
                          if (e.shortcut != null)
                            Text(
                              e.shortcut!,
                              style: AppText.caption
                                  .copyWith(color: AppColors.ink400),
                            ),
                        ],
                      ),
                    ),
                  );
                }
                return entries;
              },
              onSelected: (i) {
                final e = menu.items[i];
                if (!e.divider) e.onPressed?.call();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Text(menu.label, style: AppText.chrome),
              ),
            ),
        ],
      ),
    );
  }
}
