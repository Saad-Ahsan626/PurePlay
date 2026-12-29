import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/video.dart';

/// Places where `app` adds what other features offer for a video, such as
/// favourites. Empty until `app` fills them, so video doesn't know about them.
typedef VideoExtra = Widget Function(Video video);

/// At the end of a row.
final videoMenuProvider = Provider<VideoExtra?>((_) => null);

/// Beside the name in the player.
final videoButtonsProvider = Provider<VideoExtra?>((_) => null);
