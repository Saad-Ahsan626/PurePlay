import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';

/// Screen brightness and media volume, both from 0 to 1.
abstract interface class ScreenRepository {
  ResultFuture<double> getLevel(ScreenLevel level);

  ResultFuture<Unit> setLevel(ScreenLevel level, double value);

  /// Gives brightness back to the phone.
  ResultFuture<Unit> resetBrightness();
}

enum ScreenLevel { brightness, volume }
