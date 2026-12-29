import 'package:fpdart/fpdart.dart';
import 'package:pureplay/core/error/failures.dart';
import 'package:pureplay/core/settings/domain/entities/app_settings.dart';
import 'package:pureplay/core/settings/domain/repositories/settings_repository.dart';
import 'package:pureplay/core/utils/typedefs.dart';
import 'package:pureplay/features/music/domain/entities/equaliser.dart';
import 'package:pureplay/features/music/domain/entities/lyrics.dart';
import 'package:pureplay/features/music/domain/repositories/equaliser_repository.dart';
import 'package:pureplay/features/music/domain/repositories/lyrics_repository.dart';

class FakeSettings implements SettingsRepository {
  FakeSettings([this.saved = const AppSettings()]);

  AppSettings saved;

  @override
  ResultFuture<AppSettings> getSettings() async => Right(saved);

  @override
  ResultFuture<Unit> saveSettings(AppSettings settings) async {
    saved = settings;
    return const Right(unit);
  }
}

class FakeEqualiser implements EqualiserRepository {
  Equaliser? now = Equaliser(
    isOn: false,
    minGain: -15,
    maxGain: 15,
    bands: [
      for (final hertz in const <double>[60, 230, 910, 3600, 14000])
        EqualiserBand(frequency: hertz, gain: 0),
    ],
  );

  @override
  ResultFuture<Equaliser> getEqualiser() async => switch (now) {
    final now? => Right(now),
    null => const Left(MediaFailure('This phone has no equaliser')),
  };

  @override
  ResultFuture<Unit> setEqualiser(Equaliser equaliser) async {
    now = equaliser;
    return const Right(unit);
  }
}

class FakeLyrics implements LyricsRepository {
  final files = <int, Lyrics>{};
  Either<Failure, bool> picked = const Right(true);
  Lyrics? inPickedFile;
  String? folder;

  @override
  ResultFuture<Option<Lyrics>> getLyrics({
    required int songId,
    required String title,
  }) async => Right(Option.fromNullable(files[songId]));

  @override
  ResultFuture<bool> pickLyrics({required int songId}) async {
    if (inPickedFile case final lyrics?) files[songId] = lyrics;
    return picked;
  }

  @override
  ResultFuture<Option<String>> getFolder() async =>
      Right(Option.fromNullable(folder));

  @override
  ResultFuture<bool> pickFolder() async {
    folder = 'Lyrics';
    return picked;
  }
}
