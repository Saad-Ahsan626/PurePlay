import 'dart:typed_data';

import '../../../../core/utils/media_channel.dart';
import '../models/song_model.dart';

class MusicLocalDataSource {
  Future<List<SongModel>> getSongs() async {
    final rows = await mediaChannel.invokeListMethod<Map<Object?, Object?>>(
      'getSongs',
    );
    return [for (final row in rows ?? const []) SongModel.fromMap(row)];
  }

  Future<Uint8List?> getVideoFrame(int videoId, int size) =>
      mediaChannel.invokeMethod<Uint8List>('getVideoThumbnail', {
        'id': videoId,
        'size': size,
      });

  Future<Uint8List?> getArtwork(int songId, int albumId, int size) =>
      mediaChannel.invokeMethod<Uint8List>('getSongArtwork', {
        'id': songId,
        'albumId': albumId,
        'size': size,
      });
}
