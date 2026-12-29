import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../data/repositories/saved_lists_repository_impl.dart';
import '../domain/repositories/saved_lists_repository.dart';
import '../domain/usecases/get_favourites.dart';
import '../domain/usecases/get_playlists.dart';
import '../domain/usecases/get_song_plays.dart';
import '../domain/usecases/save_favourites.dart';
import '../domain/usecases/save_playlists.dart';
import '../domain/usecases/save_song_plays.dart';

final savedListsRepositoryProvider = Provider<SavedListsRepository>(
  (ref) => SavedListsRepositoryImpl(getApplicationSupportDirectory),
);

final getFavouritesProvider = Provider(
  (ref) => GetFavourites(ref.watch(savedListsRepositoryProvider)),
);

final saveFavouritesProvider = Provider(
  (ref) => SaveFavourites(ref.watch(savedListsRepositoryProvider)),
);

final getPlaylistsProvider = Provider(
  (ref) => GetPlaylists(ref.watch(savedListsRepositoryProvider)),
);

final savePlaylistsProvider = Provider(
  (ref) => SavePlaylists(ref.watch(savedListsRepositoryProvider)),
);

final getSongPlaysProvider = Provider(
  (ref) => GetSongPlays(ref.watch(savedListsRepositoryProvider)),
);

final saveSongPlaysProvider = Provider(
  (ref) => SaveSongPlays(ref.watch(savedListsRepositoryProvider)),
);
