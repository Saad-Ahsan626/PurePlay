import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/media_access/domain/entities/library_access.dart';
import '../../core/media_access/presentation/widgets/media_async_view.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/formatters.dart';
import '../../features/music/presentation/widgets/mini_player.dart';
import 'saved_media.dart';

/// The frame of one saved list, with a note about files that are gone.
class SavedListScaffold<T> extends StatelessWidget {
  const SavedListScaffold({
    super.key,
    required this.title,
    required this.kind,
    required this.found,
    required this.empty,
    required this.onScanAgain,
    required this.sliver,
    this.onRemoveMissing,
    this.actions,
  });

  final String title;
  final MediaKind kind;
  final AsyncValue<Found<T>> found;
  final Widget empty;
  final VoidCallback onScanAgain;
  final Widget Function(List<T> items) sliver;
  final void Function(Set<int> ids)? onRemoveMissing;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final now = found.value;
    final missing = now?.missing ?? const {};
    final remove = onRemoveMissing;
    const side = EdgeInsets.symmetric(horizontal: AppSpacing.lg);
    return Scaffold(
      bottomNavigationBar: const MiniPlayer(),
      appBar: AppBar(title: Text(title), actions: actions),
      body: Scrollbar(
        child: CustomScrollView(
          slivers: [
            if (missing.isNotEmpty && remove != null)
              SliverPadding(
                padding: side,
                sliver: SliverToBoxAdapter(
                  child: _MissingNote(
                    count: missing.length,
                    kind: kind,
                    onRemove: () => remove(missing),
                  ),
                ),
              ),
            SliverPadding(
              padding: side,
              sliver: now != null && now.items.isNotEmpty
                  ? sliver(now.items)
                  : SliverToBoxAdapter(
                      child: MediaAsyncView(
                        value: found.whenData((found) => found.items),
                        kind: kind,
                        empty: missing.isEmpty
                            ? empty
                            : const SizedBox.shrink(),
                        onScanAgain: onScanAgain,
                        builder: (_) => const SizedBox.shrink(),
                      ),
                    ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xl)),
          ],
        ),
      ),
    );
  }
}

class _MissingNote extends StatelessWidget {
  const _MissingNote({
    required this.count,
    required this.kind,
    required this.onRemove,
  });

  final int count;
  final MediaKind kind;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final files = kind == MediaKind.audio
        ? formatCount(count, 'song', 'songs')
        : formatCount(count, 'video', 'videos');
    return Row(
      children: [
        Expanded(
          child: Text(
            "$files can't be found on this phone",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        TextButton(
          onPressed: onRemove,
          child: const Text('Remove', semanticsLabel: 'Remove from this list'),
        ),
      ],
    );
  }
}
