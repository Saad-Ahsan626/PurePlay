import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/core/error/guard.dart';
import 'package:pureplay/core/utils/formatters.dart';

void main() {
  test('durations', () {
    expect(formatDuration(const Duration(seconds: 5)), '0:05');
    expect(formatDuration(const Duration(minutes: 3, seconds: 56)), '3:56');
    expect(
      formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
  });

  test('sizes', () {
    expect(formatSize(500), '1 KB');
    expect(formatSize(48 * 1024 * 1024), '48 MB');
    expect(formatSize(1536 * 1024 * 1024), '1.5 GB');
  });

  group('guardMedia', () {
    Future<Failure?> failureOf(Exception error) async {
      final result = await guardMedia<int>(
        () async => throw error,
        message: 'Could not read',
      );
      return result.getLeft().toNullable();
    }

    test('returns the value', () async {
      final result = await guardMedia(() async => 1, message: '');
      expect(result.toNullable(), 1);
    });

    test('a refused permission becomes a PermissionFailure', () async {
      expect(
        await failureOf(PlatformException(code: 'permission')),
        isA<PermissionFailure>(),
      );
    });

    test('other errors become a MediaFailure', () async {
      final failure = await failureOf(PlatformException(code: 'media'));
      expect(failure, isA<MediaFailure>());
      expect(failure!.message, 'Could not read');
    });
  });
}
