import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/jira_repository.dart'
    show JiraUserSummary, jiraRepositoryProvider;
import '../../domain/wbs_row.dart';

/// Project-wide assignee picker with debounced search-as-you-type.
///
/// Used by the inline WBS cell and the issue detail panel. The widget
/// emits the writeBackId (Cloud accountId / DC username) plus the human
/// displayName so callers can dirty-flag both representations.
class AssigneeAutocomplete extends ConsumerStatefulWidget {
  final WbsRow row;
  final bool dimmed;
  final bool dirty;
  final void Function(String? writeBackId, String? displayName) onPicked;

  /// Render style. `cell` is the borderless inline-table look; `field`
  /// adds an OutlineInputBorder + label for the detail panel.
  final AssigneePickerStyle style;

  const AssigneeAutocomplete({
    super.key,
    required this.row,
    required this.onPicked,
    this.dimmed = false,
    this.dirty = false,
    this.style = AssigneePickerStyle.cell,
  });

  @override
  ConsumerState<AssigneeAutocomplete> createState() =>
      _AssigneeAutocompleteState();
}

enum AssigneePickerStyle { cell, field }

class _AssigneeAutocompleteState extends ConsumerState<AssigneeAutocomplete> {
  late TextEditingController _ctrl;
  late FocusNode _focus;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
        text: widget.row.assigneeDisplay ?? widget.row.assigneeName ?? '');
    _focus = FocusNode();
    // When the cell first gets focus and the query is empty, poke the
    // controller value so RawAutocomplete fires `optionsBuilder` and
    // shows the project-wide assignable list immediately.
    _focus.addListener(() {
      if (_focus.hasFocus && _ctrl.text.isEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !_focus.hasFocus) return;
          _ctrl.value = const TextEditingValue(text: ' ');
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _ctrl.value = TextEditingValue.empty;
          });
        });
      }
    });
  }

  @override
  void didUpdateWidget(covariant AssigneeAutocomplete old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus) {
      final next =
          widget.row.assigneeDisplay ?? widget.row.assigneeName ?? '';
      if (_ctrl.text != next) _ctrl.text = next;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RawAutocomplete<JiraUserSummary>(
      textEditingController: _ctrl,
      focusNode: _focus,
      displayStringForOption: (u) => u.displayName,
      optionsBuilder: (TextEditingValue val) async {
        final repo = ref.read(jiraRepositoryProvider);
        return repo.searchUsers(val.text.trim());
      },
      fieldViewBuilder: (ctx, controller, focusNode, _) {
        final isField = widget.style == AssigneePickerStyle.field;
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: isField
              ? const InputDecoration(
                  labelText: 'Assignee',
                  border: OutlineInputBorder(),
                  hintText: 'Search by name or email…',
                )
              : const InputDecoration(
                  hintText: '–',
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
          style: TextStyle(
            fontSize: isField ? 14 : 13,
            decoration: widget.dimmed ? TextDecoration.lineThrough : null,
            color: widget.dimmed ? Colors.grey : null,
            fontWeight: widget.dirty ? FontWeight.w600 : null,
          ),
          onSubmitted: (v) {
            if (v.trim().isEmpty) {
              widget.onPicked(null, null);
            }
            focusNode.nextFocus();
          },
        );
      },
      onSelected: (u) {
        widget.onPicked(u.writeBackId, u.displayName);
        _focus.unfocus();
      },
      optionsViewBuilder: (ctx, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 4,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220, maxWidth: 280),
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final u in options)
                    ListTile(
                      dense: true,
                      title: Text(u.displayName),
                      subtitle: u.email != null
                          ? Text(u.email!,
                              style: const TextStyle(fontSize: 11))
                          : null,
                      onTap: () => onSelected(u),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
