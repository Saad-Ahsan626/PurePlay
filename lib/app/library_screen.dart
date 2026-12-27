import 'package:flutter/material.dart';

import '../core/theme/app_spacing.dart';
import '../core/widgets/pureplay_mark.dart';
import '../features/music/presentation/widgets/songs_section.dart';
import '../features/video/presentation/widgets/videos_section.dart';

/// Songs and videos on one screen. Only `app` may combine features.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Row(
              children: [
                const ExcludeSemantics(child: PurePlayMark(height: 32)),
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Text(
                    'PurePlay',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SongsSection(),
            const SizedBox(height: AppSpacing.xxl),
            const VideosSection(),
          ],
        ),
      ),
    );
  }
}
