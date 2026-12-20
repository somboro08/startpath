import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../../design/motion/motion.dart';
import '../feedback/empty_state.dart';
import '../feedback/app_progress_bar.dart';

class AppDataColumn {
  const AppDataColumn({
    required this.id,
    required this.label,
    this.width,
    this.flex,
  });

  final String id;
  final String label;
  final double? width;
  final int? flex;
}

class AppDataRow {
  const AppDataRow({
    required this.id,
    required this.cells,
    this.onTap,
  });

  final String id;
  final Map<String, Widget> cells;
  final VoidCallback? onTap;
}

class AppDataTable extends StatelessWidget {
  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.loading = false,
    this.emptyTitle = 'Aucun élément',
    this.emptyMessage = 'Ajoutez le premier élément.',
    this.sortColumnId,
    this.sortAscending = true,
    this.onSort,
  });

  final List<AppDataColumn> columns;
  final List<AppDataRow> rows;
  final bool loading;
  final String emptyTitle;
  final String emptyMessage;
  final String? sortColumnId;
  final bool sortAscending;
  final void Function(String columnId)? onSort;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: AppProgressBar(value: 0.4),
      );
    }
    if (rows.isEmpty) {
      return EmptyState(title: emptyTitle, message: emptyMessage);
    }

    return Column(
      children: [
        // Header
        Container(
          height: AppSizes.listRow,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.ink100, width: 1),
            ),
          ),
          child: Row(
            children: [
              for (final col in columns)
                _cell(
                  col,
                  Text(
                    col.label,
                    style: AppText.caption.copyWith(color: AppColors.ink500),
                  ),
                  onTap: onSort != null ? () => onSort!(col.id) : null,
                ),
            ],
          ),
        ),
        // Rows
        for (final row in rows)
          AppPressable(
            onTap: row.onTap,
            hoverColor: AppColors.ink50,
            child: Container(
              height: AppSizes.listRow,
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppColors.ink100, width: 1),
                ),
              ),
              child: Row(
                children: [
                  for (final col in columns)
                    _cell(
                      col,
                      row.cells[col.id] ?? const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _cell(AppDataColumn col, Widget child, {VoidCallback? onTap}) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Align(alignment: Alignment.centerLeft, child: child),
    );
    final wrapped = onTap != null
        ? GestureDetector(onTap: onTap, child: content)
        : content;

    if (col.width != null) {
      return SizedBox(width: col.width, child: wrapped);
    }
    return Expanded(flex: col.flex ?? 1, child: wrapped);
  }
}
