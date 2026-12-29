import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/typedefs.dart';

/// Brightness and volume, both from 0 to 1, and the small window.
abstract interface class ScreenRepository {
  ResultFuture<double> getLevel(ScreenLevel level);

  ResultFuture<Unit> setLevel(ScreenLevel level, double value);

  /// Gives brightness back to the phone.
  ResultFuture<Unit> resetBrightness();

  /// Whether the app is shown in a small window over other apps.
  ResultStream<bool> watchSmallWindow();

  /// Gives that window the shape of the video. With [whenLeaving] it opens by
  /// itself when the app is left while the video plays.
  ResultFuture<Unit> setSmallWindow({
    required int width,
    required int height,
    required bool whenLeaving,
  });

  ResultFuture<Unit> openSmallWindow();
}

enum ScreenLevel { brightness, volume }
