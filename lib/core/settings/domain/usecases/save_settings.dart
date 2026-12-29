import 'package:fpdart/fpdart.dart';

import '../../../usecase/usecase.dart';
import '../../../utils/typedefs.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class SaveSettings extends UseCaseWithParams<Unit, SaveSettingsParams> {
  const SaveSettings(this._repository);

  final SettingsRepository _repository;

  @override
  ResultFuture<Unit> call(SaveSettingsParams params) =>
      _repository.saveSettings(params.settings);
}

class SaveSettingsParams {
  const SaveSettingsParams({required this.settings});

  final AppSettings settings;
}
