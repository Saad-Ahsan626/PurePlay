import 'package:fpdart/fpdart.dart';

import '../../../../core/error/guard.dart';
import '../../../../core/utils/typedefs.dart';
import '../../domain/repositories/screen_repository.dart';
import '../datasources/screen_data_source.dart';

class ScreenRepositoryImpl implements ScreenRepository {
  const ScreenRepositoryImpl(this._source);

  final ScreenDataSource _source;

  @override
  ResultFuture<double> getLevel(ScreenLevel level) =>
      guardMedia(() => _source.getLevel(level), message: _message);

  @override
  ResultFuture<Unit> setLevel(ScreenLevel level, double value) =>
      guardMedia(() async {
        await _source.setLevel(level, value);
        return unit;
      }, message: _message);

  @override
  ResultFuture<Unit> resetBrightness() => guardMedia(() async {
    await _source.resetBrightness();
    return unit;
  }, message: _message);

  static const _message = 'The phone did not allow that';
}
