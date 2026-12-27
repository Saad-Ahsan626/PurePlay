import 'package:flutter/material.dart';

import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/media_section.dart';

class VideosSection extends StatelessWidget {
  const VideosSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const MediaSection(
      title: 'Videos',
      child: EmptyView(message: 'Your videos will appear here'),
    );
  }
}
