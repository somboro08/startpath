import 'package:flutter/material.dart';

import '../../design/design.dart';
import '../buttons/app_icon_button.dart';

/// Lightweight rich editor: headings, bold, lists, link.
/// Outputs markdown. Toolbar appears on selection.
class RichTextEditor extends StatefulWidget {
  const RichTextEditor({
    super.key,
    this.controller,
    this.hint,
    this.minLines = 6,
    this.onChanged,
  });

  final TextEditingController? controller;
  final String? hint;
  final int minLines;
  final ValueChanged<String>? onChanged;

  @override
  State<RichTextEditor> createState() => _RichTextEditorState();
}

class _RichTextEditorState extends State<RichTextEditor> {
  late TextEditingController _controller;
  bool _owns = false;
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      _controller = TextEditingController();
      _owns = true;
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    if (_owns) _controller.dispose();
    super.dispose();
  }

  void _wrap(String left, [String right = '']) {
    final r = right.isEmpty ? left : right;
    final sel = _controller.selection;
    final text = _controller.text;
    if (!sel.isValid) return;
    final start = sel.start;
    final end = sel.end;
    final selected = text.substring(start, end);
    final next = text.replaceRange(start, end, '$left$selected$r');
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(
        offset: start + left.length + selected.length + r.length,
      ),
    );
    widget.onChanged?.call(_controller.text);
  }

  void _prefixLine(String prefix) {
    final sel = _controller.selection;
    final text = _controller.text;
    if (!sel.isValid) return;
    final lineStart = text.lastIndexOf('\n', sel.start - 1) + 1;
    final next = text.replaceRange(lineStart, lineStart, prefix);
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: sel.start + prefix.length),
    );
    widget.onChanged?.call(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          decoration: const BoxDecoration(
            color: AppColors.ink50,
            border: Border(
              bottom: BorderSide(color: AppColors.ink200, width: 1),
            ),
          ),
          child: Row(
            children: [
              AppIconButton(
                icon: AppIcons.edit,
                tooltip: 'Gras',
                onPressed: () => _wrap('**', '**'),
                size: 28,
              ),
              AppIconButton(
                icon: AppIcons.flag,
                tooltip: 'Titre',
                onPressed: () => _prefixLine('## '),
                size: 28,
              ),
              AppIconButton(
                icon: AppIcons.add,
                tooltip: 'Liste',
                onPressed: () => _prefixLine('- '),
                size: 28,
              ),
              AppIconButton(
                icon: AppIcons.link,
                tooltip: 'Lien',
                onPressed: () => _wrap('[', '](url)'),
                size: 28,
              ),
            ],
          ),
        ),
        Container(
          constraints: BoxConstraints(minHeight: widget.minLines * 22.0),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.paper,
            border: Border.all(color: AppColors.ink200),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(AppRadius.sm),
              bottomRight: Radius.circular(AppRadius.sm),
            ),
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            maxLines: null,
            minLines: widget.minLines,
            style: AppText.body,
            cursorColor: AppColors.ink950,
            onChanged: widget.onChanged,
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: widget.hint,
              hintStyle: AppText.body.copyWith(color: AppColors.ink400),
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }
}
