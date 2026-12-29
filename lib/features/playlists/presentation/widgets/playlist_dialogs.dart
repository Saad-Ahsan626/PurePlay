import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Returns the name that was typed, or null when it was cancelled.
Future<String?> askPlaylistName(
  BuildContext context, {
  required bool Function(String name) isTaken,
  String? current,
}) => showDialog<String>(
  context: context,
  builder: (_) => _NameDialog(isTaken: isTaken, current: current),
);

Future<bool> confirmDelete(BuildContext context, String name) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete $name?'),
        content: const Text('The songs stay on your phone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    ) ??
    false;

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.isTaken, required this.current});

  final bool Function(String name) isTaken;
  final String? current;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.current)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.current?.length ?? 0,
    );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool _isTaken(String name) =>
      name.toLowerCase() != widget.current?.toLowerCase() &&
      widget.isTaken(name);

  void _save() {
    final name = _name.text.trim();
    if (name.isNotEmpty && !_isTaken(name)) Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.current == null;
    return ValueListenableBuilder(
      valueListenable: _name,
      builder: (context, value, _) {
        final name = value.text.trim();
        final isTaken = _isTaken(name);
        return AlertDialog(
          scrollable: true,
          title: Text(isNew ? 'New playlist' : 'Rename playlist'),
          content: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: TextField(
              controller: _name,
              autofocus: true,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                hintText: 'Name',
                fillColor: AppColors.track,
                counterText: '',
                errorText: isTaken
                    ? 'You already have a playlist with this name'
                    : null,
                errorMaxLines: 3,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: name.isEmpty || isTaken ? null : _save,
              child: Text(isNew ? 'Create' : 'Save'),
            ),
          ],
        );
      },
    );
  }
}
