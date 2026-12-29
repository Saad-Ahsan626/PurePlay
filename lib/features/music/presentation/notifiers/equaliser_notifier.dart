import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/messages/message_notifier.dart';
import '../../di/sound_providers.dart';
import '../../domain/entities/equaliser.dart';
import '../../domain/usecases/set_equaliser.dart';

final equaliserProvider =
    AsyncNotifierProvider.autoDispose<EqualiserNotifier, Equaliser>(
      EqualiserNotifier.new,
    );

class EqualiserNotifier extends AsyncNotifier<Equaliser> {
  @override
  Future<Equaliser> build() async {
    final result = await ref.watch(getEqualiserProvider).call();
    return result.fold((failure) => throw failure, (equaliser) => equaliser);
  }

  Future<void> turn({required bool on}) => _change((now) => now.turned(on: on));

  Future<void> setGain(int band, double gain) =>
      _change((now) => now.withGain(band, gain));

  Future<void> usePreset(EqualiserPreset preset) =>
      _change((now) => now.withPreset(preset));

  Future<void> _change(Equaliser Function(Equaliser) edit) async {
    final now = state.value;
    if (now == null) return;
    final next = edit(now);
    state = AsyncData(next);
    final result = await ref
        .read(setEqualiserProvider)
        .call(SetEqualiserParams(equaliser: next));
    if (!ref.mounted) return;
    result.match(
      (failure) => ref.read(messageProvider.notifier).show(failure.message),
      (_) {},
    );
  }
}
