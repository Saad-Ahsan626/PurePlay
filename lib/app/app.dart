import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../features/music/presentation/widgets/player_messages.dart';
import 'library_screen.dart';

class PurePlayApp extends StatelessWidget {
  const PurePlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: AppColors.graphite,
      ),
      child: MaterialApp(
        title: 'PurePlay',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        builder: (_, child) => PlayerMessages(child: child!),
        home: const LibraryScreen(),
      ),
    );
  }
}
