import 'package:permission_handler/permission_handler.dart';

import '../../../utils/media_channel.dart';
import '../../domain/entities/library_access.dart';

class MediaAccessDataSource {
  static const _android13 = 33;

  Future<LibraryAccess> check() async {
    final audio = await _permissionFor(MediaKind.audio);
    final video = await _permissionFor(MediaKind.video);
    return LibraryAccess(
      audio: _toAccess(await audio.status),
      video: _toAccess(await video.status),
    );
  }

  Future<LibraryAccess> request(Set<MediaKind> kinds) async {
    // On Android 12 and older both kinds share one permission, so use a set.
    final permissions = {for (final kind in kinds) await _permissionFor(kind)};
    final answers = await permissions.toList().request();
    final now = await check();

    // Only the answer to a request can say that Android blocked the question.
    Future<MediaAccess> merge(MediaKind kind) async {
      final answer = answers[await _permissionFor(kind)];
      final access = now.of(kind);
      return answer != null && !access.canRead ? _toAccess(answer) : access;
    }

    return LibraryAccess(
      audio: await merge(MediaKind.audio),
      video: await merge(MediaKind.video),
    );
  }

  Future<bool> openSettings() => openAppSettings();

  Future<Permission> _permissionFor(MediaKind kind) async {
    final sdk = await mediaChannel.invokeMethod<int>('getSdkVersion') ?? 0;
    if (sdk < _android13) return Permission.storage;
    return switch (kind) {
      MediaKind.audio => Permission.audio,
      MediaKind.video => Permission.videos,
    };
  }

  MediaAccess _toAccess(PermissionStatus status) => switch (status) {
    PermissionStatus.granted ||
    PermissionStatus.provisional => MediaAccess.granted,
    PermissionStatus.limited => MediaAccess.limited,
    PermissionStatus.denied => MediaAccess.denied,
    PermissionStatus.permanentlyDenied ||
    PermissionStatus.restricted => MediaAccess.blocked,
  };
}
