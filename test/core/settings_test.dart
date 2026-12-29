import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/core/settings/data/repositories/settings_repository_impl.dart';
import 'package:pureplay/core/settings/domain/entities/app_settings.dart';
import 'package:pureplay/core/storage/json_file.dart';

void main() {
  test('settings are kept', () async {
    final folder = await Directory.systemTemp.createTemp('pureplay_settings');
    addTearDown(() => folder.delete(recursive: true));
    final repository = SettingsRepositoryImpl(
      JsonFile(() async => folder, 'settings.json'),
    );
    AppSettings orThrow(AppSettings? settings) => settings!;

    final first = orThrow((await repository.getSettings()).toNullable());
    expect(first.hiddenFolders, isEmpty);
    expect(first.keepsVideo, isTrue);

    await repository.saveSettings(
      const AppSettings(hiddenFolders: {'WhatsApp Audio'}, keepsVideo: false),
    );
    final next = orThrow((await repository.getSettings()).toNullable());
    expect(next.hiddenFolders, {'WhatsApp Audio'});
    expect(next.keepsVideo, isFalse);
  });
}
