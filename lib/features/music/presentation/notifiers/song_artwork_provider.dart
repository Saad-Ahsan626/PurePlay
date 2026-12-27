import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/utils/cache_for.dart';
import '../../di/music_providers.dart';
import '../../domain/usecases/get_song_artwork.dart';

final songArtworkProvider = FutureProvider.autoDispose
    .family<Option<Uint8List>, GetSongArtworkParams>((ref, params) async {
      final getArtwork = ref.watch(getSongArtworkProvider);
      // Skip rows that only fly past during a fast scroll.
      await Future<void>.delayed(const Duration(milliseconds: 60));
      if (!ref.mounted) return const None();
      ref.cacheFor(const Duration(minutes: 2));
      final result = await getArtwork(params);
      return result.fold((failure) => throw failure, (artwork) => artwork);
    });
