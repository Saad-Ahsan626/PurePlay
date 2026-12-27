import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/cache_for.dart';
import '../../di/video_providers.dart';
import '../../domain/usecases/get_video_thumbnail.dart';

final videoThumbnailProvider = FutureProvider.autoDispose
    .family<Option<Uint8List>, GetVideoThumbnailParams>((ref, params) async {
      final getThumbnail = ref.watch(getVideoThumbnailProvider);
      // Skip rows that only fly past during a fast scroll.
      await Future<void>.delayed(const Duration(milliseconds: 60));
      if (!ref.mounted) return const None();
      ref.cacheFor(const Duration(minutes: 2));
      final result = await getThumbnail(params);
      return result.fold((failure) => throw failure, (image) => image);
    });
