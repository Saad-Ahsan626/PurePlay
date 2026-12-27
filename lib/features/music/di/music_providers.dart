import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/music_local_data_source.dart';
import '../data/repositories/music_repository_impl.dart';
import '../domain/repositories/music_repository.dart';
import '../domain/usecases/get_song_artwork.dart';
import '../domain/usecases/get_songs.dart';

final musicRepositoryProvider = Provider<MusicRepository>(
  (ref) => MusicRepositoryImpl(MusicLocalDataSource()),
);

final getSongsProvider = Provider(
  (ref) => GetSongs(ref.watch(musicRepositoryProvider)),
);

final getSongArtworkProvider = Provider(
  (ref) => GetSongArtwork(ref.watch(musicRepositoryProvider)),
);
