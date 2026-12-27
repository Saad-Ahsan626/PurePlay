import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/song.dart';
import '../notifiers/player_notifier.dart';
import '../screens/now_playing_screen.dart';

/// Plays [song] and then the rest of [songs]. Tapping the song that is already
/// playing opens the player instead of starting it again.
void playFromList(
  BuildContext context,
  WidgetRef ref,
  List<Song> songs,
  Song song,
) {
  if (ref.read(playerProvider).current?.id == song.id) {
    NowPlayingScreen.open(context);
    return;
  }
  ref
      .read(playerProvider.notifier)
      .play(songs, startIndex: songs.indexOf(song));
}
