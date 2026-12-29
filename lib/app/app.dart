import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/messages/messages.dart';
import 'library_screen.dart';
import 'lists/saved_media.dart';

class PurePlayApp extends ConsumerWidget {
  const PurePlayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(savedListsSyncProvider, (_, _) {}); // Keeps it running.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.graphite,
      ),
      child: MaterialApp(
        title: 'PurePlay',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        builder: (_, child) => Messages(child: child!),
        home: const LibraryScreen(),
      ),
    );
  }
}
