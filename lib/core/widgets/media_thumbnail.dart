import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Artwork or a video frame, with a quiet icon until there is one.
class MediaThumbnail extends StatelessWidget {
  const MediaThumbnail({
    super.key,
    required this.bytes,
    required this.width,
    required this.height,
    required this.icon,
    this.radius = AppRadius.thumbnail,
  });

  final Uint8List? bytes;
  final double width;
  final double height;
  final IconData icon;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final placeholder = Icon(
      icon,
      size: width > 100 ? 64 : 24,
      color: AppColors.softGrey,
    );
    final image = bytes;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          width: width,
          height: height,
          color: AppColors.raised,
          child: image == null
              ? placeholder
              : Image.memory(
                  image,
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      ),
    );
  }
}
