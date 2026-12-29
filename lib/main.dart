import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/lists/media_extras.dart';
import 'app/lists/play_recorder.dart';
import 'features/music/di/player_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Schibsted Grotesk'], license);
  });
  // No automatic retry: a refused permission should show its message at once.
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: mediaExtras,
  );
  // Not left to a screen, because a headphone button can start the app without
  // opening one.
  unawaited(container.read(startPlayerProvider).call());
  // Counts plays, also when music was started without opening the app.
  container.listen(playRecorderProvider, (_, _) {});
  _whenOpened(
    () => runApp(
      UncontrolledProviderScope(
        container: container,
        child: const PurePlayApp(),
      ),
    ),
  );
}

/// Waits until there is a screen to show. Reading the library also needs one.
void _whenOpened(void Function() open) {
  bool isOpen(AppLifecycleState? state) =>
      state != null && state != AppLifecycleState.detached;

  if (isOpen(WidgetsBinding.instance.lifecycleState)) return open();
  late final AppLifecycleListener listener;
  listener = AppLifecycleListener(
    onStateChange: (state) {
      if (!isOpen(state)) return;
      listener.dispose();
      open();
    },
  );
}
