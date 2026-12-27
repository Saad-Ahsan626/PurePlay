import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../widgets/message_card.dart';
import '../../domain/entities/library_access.dart';
import '../notifiers/media_access_notifier.dart';

/// Explains why access is needed, then asks for it.
class AccessCard extends ConsumerWidget {
  const AccessCard({super.key, required this.kinds});

  final Set<MediaKind> kinds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blocked = ref.watch(
      mediaAccessProvider.select(
        (state) =>
            kinds.every((kind) => state.value?.of(kind) == MediaAccess.blocked),
      ),
    );
    final files = switch ((
      kinds.contains(MediaKind.audio),
      kinds.contains(MediaKind.video),
    )) {
      (true, false) => 'music',
      (false, true) => 'videos',
      _ => 'music and videos',
    };
    final access = ref.read(mediaAccessProvider.notifier);
    return MessageCard(
      message:
          'PurePlay needs access to your $files to play them. '
          'Nothing leaves your phone.',
      actionLabel: blocked ? 'Open settings' : 'Allow access',
      onAction: () => blocked ? access.openSettings() : access.request(kinds),
    );
  }
}
