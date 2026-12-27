import 'package:flutter/material.dart';

import '../../../../core/widgets/empty_view.dart';
import '../../../../core/widgets/media_section.dart';

class SongsSection extends StatelessWidget {
  const SongsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const MediaSection(
      title: 'Songs',
      child: EmptyView(message: 'Your songs will appear here'),
    );
  }
}
