import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/media_access/domain/entities/library_access.dart';
import '../../../../core/media_access/presentation/notifiers/media_access_notifier.dart';

/// Android 14 and newer let people share only some videos. Say so, and let
/// them choose again.
class LimitedAccessNote extends ConsumerWidget {
  const LimitedAccessNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limited = ref.watch(
      mediaAccessProvider.select(
        (state) => state.value?.video == MediaAccess.limited,
      ),
    );
    if (!limited) return const SizedBox.shrink();
    return Row(
      children: [
        Expanded(
          child: Text(
            'Showing only the videos you selected',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        TextButton(
          onPressed: () =>
              ref.read(mediaAccessProvider.notifier).request({MediaKind.video}),
          child: const Text('Change'),
        ),
      ],
    );
  }
}
