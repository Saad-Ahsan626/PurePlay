import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../messages/message_notifier.dart';
import '../../di/settings_providers.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/usecases/save_settings.dart';

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final result = await ref.watch(getSettingsProvider).call();
    // A damaged file only means starting with the usual settings.
    return result.fold((_) => const AppSettings(), (settings) => settings);
  }

  Future<void> hideFolder(String name, {required bool isHidden}) => _change(
    (now) => now.copyWith(
      hiddenFolders: isHidden
          ? {...now.hiddenFolders, name}
          : ({...now.hiddenFolders}..remove(name)),
    ),
  );

  Future<void> keepVideo({required bool keepsVideo}) =>
      _change((now) => now.copyWith(keepsVideo: keepsVideo));

  Future<void> _change(AppSettings Function(AppSettings now) edit) async {
    await future;
    if (!ref.mounted) return;
    final next = edit(state.requireValue);
    state = AsyncData(next);
    final result = await ref
        .read(saveSettingsProvider)
        .call(SaveSettingsParams(settings: next));
    if (!ref.mounted) return;
    result.match(
      (failure) => ref.read(messageProvider.notifier).show(failure.message),
      (_) {},
    );
  }
}

/// Leaves out what is in a hidden folder.
extension WithoutHiddenFolders on Ref {
  AsyncValue<List<T>> withoutHidden<T>(
    AsyncValue<List<T>> files,
    String Function(T) folderOf,
  ) {
    final settings = watch(settingsProvider).value;
    // Waits, so hidden files don't flash by when the app opens.
    if (settings == null) return const AsyncLoading();
    final hidden = settings.hiddenFolders;
    if (hidden.isEmpty) return files;
    return files.whenData(
      (items) => [
        for (final item in items)
          if (!hidden.contains(folderOf(item))) item,
      ],
    );
  }
}
