import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Schibsted Grotesk'], license);
  });
  runApp(
    // No automatic retry: a refused permission should show its message at once.
    ProviderScope(retry: (_, _) => null, child: const PurePlayApp()),
  );
}
