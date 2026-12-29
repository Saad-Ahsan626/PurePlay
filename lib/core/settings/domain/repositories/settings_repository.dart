import 'package:fpdart/fpdart.dart';

import '../../../utils/typedefs.dart';
import '../entities/app_settings.dart';

abstract interface class SettingsRepository {
  ResultFuture<AppSettings> getSettings();

  ResultFuture<Unit> saveSettings(AppSettings settings);
}
