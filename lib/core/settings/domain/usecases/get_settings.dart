import '../../../usecase/usecase.dart';
import '../../../utils/typedefs.dart';
import '../entities/app_settings.dart';
import '../repositories/settings_repository.dart';

class GetSettings extends UseCaseWithoutParams<AppSettings> {
  const GetSettings(this._repository);

  final SettingsRepository _repository;

  @override
  ResultFuture<AppSettings> call() => _repository.getSettings();
}
