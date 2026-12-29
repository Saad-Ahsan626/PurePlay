import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Rows that slide up from the bottom. It scrolls when they don't fit.
Future<void> showChoiceSheet(BuildContext context, WidgetBuilder builder) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: builder,
    );

class ChoiceSheet extends StatelessWidget {
  const ChoiceSheet({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    shrinkWrap: true,
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    children: children,
  );
}

class ChoiceHeading extends StatelessWidget {
  const ChoiceHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.md,
      AppSpacing.lg,
      AppSpacing.xs,
    ),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

/// Closes the sheet when it is tapped.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: isSelected,
    child: ListTile(
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
      leading: SizedBox(
        width: 24,
        child: isSelected ? const Icon(Icons.check) : Icon(icon),
      ),
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
    ),
  );
}
