import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../storage/json_file.dart';
import '../data/repositories/settings_repository_impl.dart';
import '../domain/repositories/settings_repository.dart';
import '../domain/usecases/get_settings.dart';
import '../domain/usecases/save_settings.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(
    const JsonFile(getApplicationSupportDirectory, 'settings.json'),
  ),
);

final getSettingsProvider = Provider(
  (ref) => GetSettings(ref.watch(settingsRepositoryProvider)),
);

final saveSettingsProvider = Provider(
  (ref) => SaveSettings(ref.watch(settingsRepositoryProvider)),
);
