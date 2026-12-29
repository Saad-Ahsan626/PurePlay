import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../error/failures.dart';
import '../../../widgets/loading_rows.dart';
import '../../../widgets/message_card.dart';
import '../../domain/entities/library_access.dart';
import 'access_card.dart';

/// Shows the right state for a list of files: loading, no access, error,
/// empty, or the files.
class MediaAsyncView<T> extends StatelessWidget {
  const MediaAsyncView({
    super.key,
    required this.value,
    required this.kind,
    this.emptyMessage = '',
    this.empty,
    required this.onScanAgain,
    required this.builder,
  });

  final AsyncValue<List<T>> value;
  final MediaKind kind;
  final String emptyMessage;

  /// Shown instead of [emptyMessage] when scanning again would not help.
  final Widget? empty;
  final VoidCallback onScanAgain;
  final Widget Function(List<T> items) builder;

  @override
  Widget build(BuildContext context) {
    Widget message(String text) => MessageCard(
      message: text,
      actionLabel: 'Scan again',
      onAction: onScanAgain,
    );
    return value.when(
      skipLoadingOnReload: true,
      loading: () => const LoadingRows(),
      error: (error, _) => switch (error) {
        PermissionFailure() => AccessCard(kinds: {kind}),
        Failure(message: final text) => message(text),
        _ => message('Something went wrong'),
      },
      data: (items) =>
          items.isEmpty ? empty ?? message(emptyMessage) : builder(items),
    );
  }
}
