import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/messages/message_notifier.dart';
import '../../../../core/utils/typedefs.dart';

/// A list that is read once and saved after every change.
abstract class SavedListNotifier<T> extends AsyncNotifier<List<T>> {
  ResultFuture<List<T>> read();

  ResultFuture<Unit> save(List<T> list);

  @override
  Future<List<T>> build() async {
    final result = await read();
    return result.fold((failure) => throw failure, (list) => list);
  }

  /// Says so when it fails. A list that could not be read is never saved over.
  Future<bool> change(List<T> Function(List<T> now) edit) async {
    try {
      await future;
    } on Failure catch (failure) {
      _show(failure);
      return false;
    }
    if (!ref.mounted) return false;
    // Not the awaited list: another change may have come first.
    final before = state.requireValue;
    final after = edit(before);
    if (identical(before, after)) return true;
    state = AsyncData(after);
    final result = await save(after);
    return result.fold((failure) {
      if (ref.mounted) _show(failure);
      return false;
    }, (_) => true);
  }

  void _show(Failure failure) =>
      ref.read(messageProvider.notifier).show(failure.message);
}
