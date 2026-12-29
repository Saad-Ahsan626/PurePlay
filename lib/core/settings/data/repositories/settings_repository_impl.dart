import 'package:fpdart/fpdart.dart';

import '../../../error/failures.dart';
import '../../../storage/json_file.dart';
import '../../../utils/typedefs.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._file);

  final JsonFile _file;
  Future<void> _lastWrite = Future.value();

  @override
  ResultFuture<AppSettings> getSettings() async {
    try {
      final saved = await _file.read() as Map<String, Object?>?;
      if (saved == null) return const Right(AppSettings());
      return Right(
        AppSettings(
          hiddenFolders: {
            for (final name in saved['hiddenFolders']! as List<Object?>)
              name! as String,
          },
          keepsVideo: saved['keepsVideo']! as bool,
        ),
      );
    } on Object {
      return const Left(StorageFailure('Your settings could not be read'));
    }
  }

  @override
  ResultFuture<Unit> saveSettings(AppSettings settings) async {
    // One after another, so an older save never lands last.
    final write = _lastWrite.then(
      (_) => _file.write({
        'hiddenFolders': settings.hiddenFolders.toList(),
        'keepsVideo': settings.keepsVideo,
      }),
    );
    _lastWrite = write.catchError((Object _) {});
    try {
      await write;
      return const Right(unit);
    } on Exception {
      return const Left(StorageFailure('Your settings could not be saved'));
    }
  }
}
