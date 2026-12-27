import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

extension CacheFor on Ref {
  /// Keeps an autoDispose provider for a while after its last use, so
  /// scrolling back doesn't load the same image again.
  void cacheFor(Duration duration) {
    final link = keepAlive();
    Timer? timer;
    onCancel(() => timer = Timer(duration, link.close));
    onResume(() => timer?.cancel());
    onDispose(() => timer?.cancel());
  }
}
