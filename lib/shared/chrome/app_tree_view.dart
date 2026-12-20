import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';

class TreeNode {
  TreeNode({
    required this.id,
    required this.label,
    this.icon,
    this.children = const [],
    this.badge,
    this.isCurrent = false,
  });

  final String id;
  final String label;
  final IconData? icon;
  final List<TreeNode> children;
  final String? badge;
  final bool isCurrent;
}

class AppTreeView extends StatefulWidget {
  const AppTreeView({
    super.key,
    required this.nodes,
    this.selectedId,
    this.onSelect,
    this.onContextMenu,
    this.initiallyExpanded = const {},
  });

  final List<TreeNode> nodes;
  final String? selectedId;
  final ValueChanged<TreeNode>? onSelect;
  final void Function(TreeNode node, Offset globalPosition)? onContextMenu;
  final Set<String> initiallyExpanded;

  @override
  State<AppTreeView> createState() => _AppTreeViewState();
}

class _AppTreeViewState extends State<AppTreeView> {
  late Set<String> _expanded;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _expanded = {...widget.initiallyExpanded};
    // Expand path to current stage by default
    for (final n in widget.nodes) {
      _autoExpandCurrent(n);
    }
  }

  void _autoExpandCurrent(TreeNode node) {
    for (final c in node.children) {
      if (c.isCurrent || c.children.any((x) => x.isCurrent)) {
        _expanded.add(node.id);
      }
      _autoExpandCurrent(c);
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focus,
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 4),
        children: [
          for (final node in widget.nodes) _buildNode(node, depth: 0),
        ],
      ),
    );
  }

  Widget _buildNode(TreeNode node, {required int depth}) {
    final hasChildren = node.children.isNotEmpty;
    final expanded = _expanded.contains(node.id);
    final selected = widget.selectedId == node.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppPressable(
          onTap: () {
            if (hasChildren) {
              setState(() {
                if (expanded) {
                  _expanded.remove(node.id);
                } else {
                  _expanded.add(node.id);
                }
              });
            }
            widget.onSelect?.call(node);
          },
          onSecondaryTap: () {
            // Context menu position approximated
            widget.onContextMenu?.call(node, Offset.zero);
          },
          hoverColor: AppColors.ink100,
          child: Container(
            height: AppSizes.listRow,
            padding: EdgeInsets.only(left: 8.0 + depth * 12, right: 8),
            decoration: BoxDecoration(
              color: selected ? AppColors.selectionBackground : null,
              border: node.isCurrent
                  ? const Border(
                      left: BorderSide(
                        color: AppColors.selectionMarker,
                        width: 3,
                      ),
                    )
                  : null,
            ),
            child: Row(
              children: [
                if (hasChildren)
                  AppRotateChevron(
                    expanded: expanded,
                    child: const AppIcon(AppIcons.chevronRight, size: 12),
                  )
                else
                  const SizedBox(width: 12),
                const SizedBox(width: 4),
                if (node.icon != null) ...[
                  AppIcon(node.icon!, size: 14),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: Text(
                    node.label,
                    style: AppText.ui.copyWith(
                      fontWeight:
                          selected || node.isCurrent ? FontWeight.w600 : null,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (node.badge != null)
                  Text(
                    node.badge!,
                    style: AppText.caption.copyWith(color: AppColors.ink500),
                  ),
              ],
            ),
          ),
        ),
        AppExpand(
          expanded: expanded && hasChildren,
          duration: AppDurations.treeExpand,
          child: Column(
            children: [
              for (final child in node.children)
                _buildNode(child, depth: depth + 1),
            ],
          ),
        ),
      ],
    );
  }
}
