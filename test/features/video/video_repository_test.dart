import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/core/utils/media_channel.dart';
import 'package:pureplay/features/video/data/datasources/video_local_data_source.dart';
import 'package:pureplay/features/video/data/repositories/video_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final repository = VideoRepositoryImpl(VideoLocalDataSource());
  tearDown(() => messenger.setMockMethodCallHandler(mediaChannel, null));

  test('turns rows from Android into videos', () async {
    messenger.setMockMethodCallHandler(
      mediaChannel,
      (_) async => [
        {'id': 1, 'name': 'Hill trip.mp4', 'durationMs': null},
      ],
    );
    final videos = (await repository.getVideos()).toNullable()!;
    expect(videos.single.name, 'Hill trip.mp4');
    expect(videos.single.duration, Duration.zero);
  });

  test('turns an Android error into a failure', () async {
    messenger.setMockMethodCallHandler(
      mediaChannel,
      (_) async => throw PlatformException(code: 'media'),
    );
    final result = await repository.getVideos();
    expect(result.getLeft().toNullable(), isA<MediaFailure>());
  });
}
