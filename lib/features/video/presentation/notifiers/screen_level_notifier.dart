import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di/video_player_providers.dart';
import '../../domain/repositories/screen_repository.dart';
import '../../domain/usecases/get_screen_level.dart';
import '../../domain/usecases/set_screen_level.dart';
import 'video_view_notifier.dart';

/// Brightness or volume while a finger is swiping. Null when none is.
final screenLevelProvider =
    NotifierProvider.autoDispose<ScreenLevelNotifier, double?>(
      ScreenLevelNotifier.new,
    );

class ScreenLevelNotifier extends Notifier<double?> {
  ScreenLevel? _level;

  @override
  double? build() => null;

  Future<void> start(ScreenLevel level) async {
    _level = level;
    state = null;
    final result = await ref
        .read(getScreenLevelProvider)
        .call(GetScreenLevelParams(level: level));
    if (!ref.mounted || _level != level) return;
    result.match(_fail, (now) => state = now);
  }

  /// [by] is a part of the whole range, so 1 goes from nothing to full.
  Future<void> change(double by) async {
    final level = _level;
    final now = state;
    if (level == null || now == null) return;
    final next = (now + by).clamp(0.0, 1.0);
    state = next;
    ref
        .read(videoViewProvider.notifier)
        .show(
          VideoHint(
            switch (level) {
              ScreenLevel.brightness => VideoHintKind.brightness,
              ScreenLevel.volume => VideoHintKind.volume,
            },
            text: '${(next * 100).round()}%',
            level: next,
          ),
        );
    final result = await ref
        .read(setScreenLevelProvider)
        .call(SetScreenLevelParams(level: level, value: next));
    if (ref.mounted) result.match(_fail, (_) {});
  }

  void stop() {
    _level = null;
    state = null;
  }

  void _fail(Object failure) {
    stop();
    ref.read(videoViewProvider.notifier).say('The phone did not allow that');
  }
}
