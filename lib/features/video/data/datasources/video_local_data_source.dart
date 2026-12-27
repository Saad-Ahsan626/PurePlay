import 'dart:typed_data';

import '../../../../core/utils/media_channel.dart';
import '../models/video_model.dart';

class VideoLocalDataSource {
  Future<List<VideoModel>> getVideos() async {
    final rows = await mediaChannel.invokeListMethod<Map<Object?, Object?>>(
      'getVideos',
    );
    return [for (final row in rows ?? const []) VideoModel.fromMap(row)];
  }

  Future<Uint8List?> getThumbnail(int videoId, int size) =>
      mediaChannel.invokeMethod<Uint8List>('getVideoThumbnail', {
        'id': videoId,
        'size': size,
      });
}
