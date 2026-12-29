import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/song.dart';

/// Places where `app` adds what other features offer for a song, such as
/// playlists. Empty until `app` fills them, so music doesn't know about them.
typedef SongExtra = Widget Function(Song song);

/// At the end of a row.
final songMenuProvider = Provider<SongExtra?>((_) => null);

/// Beside the title in the player.
final songButtonsProvider = Provider<SongExtra?>((_) => null);
