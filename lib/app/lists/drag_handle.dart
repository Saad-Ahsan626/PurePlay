import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Drag this to move the row at [index].
class DragHandle extends StatelessWidget {
  const DragHandle({super.key, required this.index});

  final int index;

  /// How a row looks while it is being moved.
  static Widget lift(Widget row, int _, Animation<double> _) =>
      Material(color: AppColors.raised, child: row);

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: const SizedBox.square(
      dimension: 48,
      child: Icon(
        Icons.drag_handle,
        color: AppColors.softGrey,
        semanticLabel: 'Drag to move',
      ),
    ),
  );
}

/// Flutter counts the new place before the row is taken out.
int placeAfterRemoval(int from, int to) => to > from ? to - 1 : to;
