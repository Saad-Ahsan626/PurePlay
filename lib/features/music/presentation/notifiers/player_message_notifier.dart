import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final playerMessageProvider = NotifierProvider<PlayerMessageNotifier, String?>(
  PlayerMessageNotifier.new,
);

/// A short message that goes away by itself.
class PlayerMessageNotifier extends Notifier<String?> {
  static const _visibleFor = Duration(seconds: 4);

  Timer? _timer;

  @override
  String? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void show(String text) {
    _timer?.cancel();
    _timer = Timer(_visibleFor, () => state = null);
    state = text;
  }
}
