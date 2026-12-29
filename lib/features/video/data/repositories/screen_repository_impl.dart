import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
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

  @override
  ResultStream<bool> watchSmallWindow() =>
      _source.watchSmallWindow().map(Right.new);

  @override
  ResultFuture<Unit> setSmallWindow({
    required int width,
    required int height,
    required bool whenLeaving,
  }) => guardMedia(() async {
    await _source.setSmallWindow(
      width: width,
      height: height,
      whenLeaving: whenLeaving,
    );
    return unit;
  }, message: _message);

  @override
  ResultFuture<Unit> openSmallWindow() async {
    final result = await guardMedia(
      _source.openSmallWindow,
      message: _noWindow,
    );
    return result.flatMap(
      (isOpen) =>
          isOpen ? const Right(unit) : const Left(MediaFailure(_noWindow)),
    );
  }

  static const _noWindow = 'This phone does not allow a small window';
  static const _message = 'The phone did not allow that';
}
