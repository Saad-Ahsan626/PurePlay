import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../notifiers/player_message_notifier.dart';

/// Shows short player messages over whichever screen is open. They sit below
/// the app bar, so they never cover the player controls.
class PlayerMessages extends ConsumerWidget {
  const PlayerMessages({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(playerMessageProvider);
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
