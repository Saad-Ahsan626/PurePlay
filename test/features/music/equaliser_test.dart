import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pureplay/features/music/data/datasources/equaliser_data_source.dart';
import 'package:pureplay/features/music/data/datasources/music_player_data_source.dart';
import 'package:pureplay/features/music/data/repositories/equaliser_repository_impl.dart';
import 'package:pureplay/features/music/domain/entities/equaliser.dart';

class _Player extends Fake implements MusicPlayerDataSource {
  final sessions = StreamController<int?>.broadcast();

  @override
  Stream<int?> get audioSessions => sessions.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late List<MethodCall> calls;
  late bool hasEqualiser;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('pureplay_equaliser');
    addTearDown(() => folder.delete(recursive: true));
    calls = [];
    hasEqualiser = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('pureplay/phone'), (
          call,
        ) async {
          if (!hasEqualiser) throw PlatformException(code: 'phone');
          if (call.method != 'getEqualiser') {
            calls.add(call);
            return null;
          }
          return {
            'minGain': -5.0,
            'maxGain': 5.0,
            'frequencies': [60.0, 910.0, 14000.0],
          };
        });
  });

  test('presets fit the bands and limits of the phone', () async {
    final flat = await EqualiserDataSource(() async => folder).read();
    expect(flat.isOn, isFalse);
    expect(flat.preset, EqualiserPreset.flat);

    final bass = flat.withPreset(EqualiserPreset.bass);
    expect([for (final band in bass.bands) band.gain], [5, 0, 0]);
    expect(bass.preset, EqualiserPreset.bass);
    expect(bass.withGain(1, 2).preset, isNull);
    // Halfway between two points, as the ear hears it.
    expect(EqualiserPreset.bass.gainAt(117.5), closeTo(5, 0.01));
  });

  test('is heard on each new sound, and remembered', () async {
    final source = EqualiserDataSource(() async => folder);
    final player = _Player();
    source.follow(player);
    player.sessions.add(11);
    await pumpEventQueue();
    // Off, so no equaliser is made.
    expect(calls.map((call) => call.method), everyElement('removeEqualiser'));

    final now = await source.read();
    await source.set(now.withGain(0, 3).turned(on: true));
    expect(calls.last.method, 'setEqualiser');
    expect(calls.last.arguments, {
      'sessionId': 11,
      'gains': [3.0, 0.0, 0.0],
    });
    player.sessions.add(12);
    await pumpEventQueue();
    expect((calls.last.arguments as Map)['sessionId'], 12);

    // It is written a moment after the last change.
    final file = File('${folder.path}/equaliser.json');
    for (var i = 0; i < 100 && !file.existsSync(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    final again = await EqualiserDataSource(() async => folder).read();
    expect(again.isOn, isTrue);
    expect(again.bands.first.gain, 3);
    source.dispose();
  });

  test('a phone without one gives a message, and music goes on', () async {
    hasEqualiser = false;
    final source = EqualiserDataSource(() async => folder);
    final player = _Player();
    source.follow(player);
    player.sessions.add(11);
    await pumpEventQueue();
    final result = await EqualiserRepositoryImpl(source).getEqualiser();
    expect(
      result.getLeft().toNullable()?.message,
      'This phone has no equaliser that PurePlay can use',
    );
  });
}
