import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';
import '../buttons/app_icon_button.dart';

class DocumentTabData {
  const DocumentTabData({
    required this.id,
    required this.label,
    this.dirty = false,
  });

  final String id;
  final String label;
  final bool dirty;
}

class DocumentTabs extends StatelessWidget {
  const DocumentTabs({
    super.key,
    required this.tabs,
    required this.activeId,
    required this.onSelect,
    required this.onClose,
    this.onReorder,
  });

  final List<DocumentTabData> tabs;
  final String? activeId;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onClose;
  final void Function(int oldIndex, int newIndex)? onReorder;

  @override
  Widget build(BuildContext context) {
    if (tabs.isEmpty) return const SizedBox(height: AppSizes.documentTab);

    return Container(
      height: AppSizes.documentTab,
      decoration: const BoxDecoration(
        color: AppColors.chromeSurface,
        border: Border(bottom: BorderSide(color: AppColors.ink200, width: 1)),
      ),
      child: ReorderableListView.builder(
        scrollDirection: Axis.horizontal,
        buildDefaultDragHandles: false,
        onReorder: (oldIndex, newIndex) {
          onReorder?.call(oldIndex, newIndex > oldIndex ? newIndex - 1 : newIndex);
        },
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final active = tab.id == activeId;
          return ReorderableDragStartListener(
            key: ValueKey(tab.id),
            index: index,
            child: _TabChip(
              tab: tab,
              active: active,
              onSelect: () => onSelect(tab.id),
              onClose: () => onClose(tab.id),
            ),
          );
        },
      ),
    );
  }
}

class _TabChip extends StatefulWidget {
  const _TabChip({
    required this.tab,
    required this.active,
    required this.onSelect,
    required this.onClose,
  });

  final DocumentTabData tab;
  final bool active;
  final VoidCallback onSelect;
  final VoidCallback onClose;

  @override
  State<_TabChip> createState() => _TabChipState();
}

class _TabChipState extends State<_TabChip> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onSelect,
        child: AnimatedContainer(
          duration: effectiveDuration(context, AppDurations.tabAppear),
          margin: const EdgeInsets.only(right: 2, top: 4),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: widget.active ? AppColors.paper : Colors.transparent,
            border: Border(
              top: BorderSide(
                color: widget.active ? AppColors.ink200 : Colors.transparent,
              ),
              left: BorderSide(
                color: widget.active ? AppColors.ink200 : Colors.transparent,
              ),
              right: BorderSide(
                color: widget.active ? AppColors.ink200 : Colors.transparent,
              ),
            ),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.sm),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.tab.dirty)
                Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.only(right: 6),
                  decoration: const BoxDecoration(
                    color: AppColors.ink600,
                    shape: BoxShape.circle,
                  ),
                ),
              Text(
                widget.tab.label,
                style: AppText.ui.copyWith(
                  fontWeight: widget.active ? FontWeight.w600 : null,
                ),
              ),
              if (_hover || widget.active) ...[
                const SizedBox(width: 4),
                AppIconButton(
                  icon: AppIcons.close,
                  tooltip: 'Fermer',
                  onPressed: widget.onClose,
                  size: 20,
                  iconSize: 12,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
