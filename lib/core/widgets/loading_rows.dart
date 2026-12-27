import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Still placeholders in the shape of a list while files are being read.
class LoadingRows extends StatelessWidget {
  const LoadingRows({super.key});

  @override
  Widget build(BuildContext context) {
    Widget block(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.raised,
        borderRadius: BorderRadius.circular(AppRadius.thumbnail),
      ),
    );
    return Semantics(
      label: 'Loading',
      child: Column(
        children: [
          for (var i = 0; i < 3; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                children: [
                  block(48, 48),
                  const SizedBox(width: AppSpacing.md),
                  block(160, 16),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
