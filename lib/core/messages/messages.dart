import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'message_notifier.dart';

/// Shows short messages over whichever screen is open. They sit below
/// the app bar, so they never cover the player controls.
class Messages extends ConsumerWidget {
  const Messages({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(messageProvider);
    return Stack(
      children: [
        child,
        if (message != null)
          Positioned(
            top: MediaQuery.paddingOf(context).top + kToolbarHeight,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            child: IgnorePointer(
              child: Semantics(
                liveRegion: true,
                child: Material(
                  color: AppColors.track,
                  borderRadius: BorderRadius.circular(AppRadius.thumbnail),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Text(
                      message,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
