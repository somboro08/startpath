import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';
import '../feedback/empty_state.dart';

class AppListView<T> extends StatelessWidget {
  const AppListView({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.selectedId,
    this.idOf,
    this.onSelect,
    this.emptyTitle = 'Liste vide',
    this.emptyMessage = 'Aucun élément à afficher.',
  });

  final List<T> items;
  final Widget Function(BuildContext context, T item, bool selected) itemBuilder;
  final String? selectedId;
  final String Function(T item)? idOf;
  final ValueChanged<T>? onSelect;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyState(title: emptyTitle, message: emptyMessage);
    }
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final id = idOf?.call(item);
        final selected = id != null && id == selectedId;
        return AppPressable(
          onTap: onSelect != null ? () => onSelect!(item) : null,
          hoverColor: AppColors.ink50,
          child: Container(
            height: AppSizes.listRow,
            decoration: BoxDecoration(
              color: selected ? AppColors.selectionBackground : null,
              border: selected
                  ? const Border(
                      left: BorderSide(
                        color: AppColors.selectionMarker,
                        width: 3,
                      ),
                    )
                  : null,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            child: itemBuilder(context, item, selected),
          ),
        );
      },
    );
  }
}
