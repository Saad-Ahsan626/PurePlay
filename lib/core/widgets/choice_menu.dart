import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// A small button that shows the current choice and opens the others.
class ChoiceMenu<T> extends StatelessWidget {
  const ChoiceMenu({
    super.key,
    required this.name,
    required this.selected,
    required this.choices,
    required this.labelOf,
    required this.onSelected,
  });

  /// What is being chosen, such as "Sort by".
  final String name;
  final T selected;
  final List<T> choices;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return PopupMenuButton<T>(
      tooltip: name,
      initialValue: selected,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final choice in choices)
          CheckedPopupMenuItem(
            value: choice,
            checked: choice == selected,
            child: Text(labelOf(choice)),
          ),
      ],
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                '$name: ${labelOf(selected)}',
                overflow: TextOverflow.ellipsis,
                style: text.bodyMedium,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            const Icon(Icons.expand_more, size: 20),
          ],
        ),
      ),
    );
  }
}
