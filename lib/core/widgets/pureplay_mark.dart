import 'dart:ui' show VertexMode, Vertices;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The folded P. Its shape matches the launcher icon and the splash screen.
class PurePlayMark extends StatelessWidget {
  const PurePlayMark({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(
        height * _MarkPainter.bounds.width / _MarkPainter.bounds.height,
        height,
      ),
      painter: const _MarkPainter(),
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  static const bounds = Rect.fromLTRB(21, 10.2, 86.8, 105);

  static const _tip = Offset(75.72, 50.96);

  static final _fold = _buildFold();

  static Vertices _buildFold() {
    const end = Offset(32, 75.73);
    final along = end - _tip;
    final side = Offset(-along.dy, along.dx) / along.distance * 7;
    // Plain yellow at the tip, then fading to amber at the stem.
    final solid = _tip + along * 0.17;
    return Vertices(
      VertexMode.triangleStrip,
      [
        for (final point in [_tip, solid, end]) ...[point - side, point + side],
      ],
      colors: const [
        AppColors.leaderYellow,
        AppColors.leaderYellow,
        AppColors.leaderYellow,
        AppColors.leaderYellow,
        AppColors.leaderAmber,
        AppColors.leaderAmber,
      ],
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas
      ..scale(size.height / bounds.height)
      ..translate(-bounds.left, -bounds.top)
      // The fold passes behind the stem, so it is drawn first. Its colours are
      // set per corner, because some graphics chips can't run gradient shaders.
      ..drawVertices(_fold, BlendMode.dst, Paint())
      ..drawPath(
        Path()
          ..moveTo(28, 98)
          ..lineTo(28, 27.16)
          ..arcToPoint(
            const Offset(42.93, 18.46),
            radius: const Radius.circular(10),
          )
          ..lineTo(75.72, 37.04)
          ..arcToPoint(_tip, radius: const Radius.circular(8)),
        stroke..color = AppColors.leaderYellow,
      );
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => false;
}
