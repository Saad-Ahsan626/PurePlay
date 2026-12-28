import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../utils/formatters.dart';

/// The signature seek bar: a flat strip of tape that fills with yellow and
/// ends in a slanted cut. Used for both songs and videos.
class TapeSeekBar extends StatefulWidget {
  const TapeSeekBar({
    super.key,
    required this.position,
    required this.duration,
    required this.onSeek,
    this.timeColor,
  });

  final Duration position;
  final Duration duration;
  final Future<void> Function(Duration position) onSeek;

  /// For times that sit on a picture and need more contrast.
  final Color? timeColor;

  @override
  State<TapeSeekBar> createState() => _TapeSeekBarState();
}

class _TapeSeekBarState extends State<TapeSeekBar> {
  static const _step = Duration(seconds: 10);

  /// Where the finger is, from 0 to 1, until the player has caught up.
  double? _dragged;

  bool get _enabled => widget.duration > Duration.zero;

  Duration get _shown =>
      _dragged == null ? widget.position : widget.duration * _dragged!;

  void _drag(double x, double width) {
    if (_enabled) setState(() => _dragged = (x / width).clamp(0, 1));
  }

  Future<void> _drop() async {
    final dropped = _dragged;
    if (dropped == null) return;
    await widget.onSeek(widget.duration * dropped);
    if (mounted && _dragged == dropped) setState(() => _dragged = null);
  }

  Duration _moved(Duration by) {
    final target = widget.position + by;
    if (target < Duration.zero) return Duration.zero;
    return target > widget.duration ? widget.duration : target;
  }

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: widget.timeColor,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final total = formatDuration(widget.duration);
    String label(Duration at) => '${formatDuration(at)} of $total';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          slider: true,
          label: 'Position',
          enabled: _enabled,
          value: label(_shown),
          increasedValue: label(_moved(_step)),
          decreasedValue: label(_moved(-_step)),
          onIncrease: _enabled ? () => widget.onSeek(_moved(_step)) : null,
          onDecrease: _enabled ? () => widget.onSeek(_moved(-_step)) : null,
          child: LayoutBuilder(
            builder: (_, box) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTapUp: (details) {
                _drag(details.localPosition.dx, box.maxWidth);
                _drop();
              },
              onHorizontalDragStart: (details) =>
                  _drag(details.localPosition.dx, box.maxWidth),
              onHorizontalDragUpdate: (details) =>
                  _drag(details.localPosition.dx, box.maxWidth),
              onHorizontalDragEnd: (_) => _drop(),
              onHorizontalDragCancel: () => setState(() => _dragged = null),
              child: CustomPaint(
                size: Size(box.maxWidth, 48),
                painter: _TapePainter(
                  _enabled
                      ? _shown.inMilliseconds / widget.duration.inMilliseconds
                      : 0,
                ),
              ),
            ),
          ),
        ),
        ExcludeSemantics(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(formatDuration(_shown), style: style),
              Text(total, style: style),
            ],
          ),
        ),
      ],
    );
  }
}

class _TapePainter extends CustomPainter {
  const _TapePainter(this.played);

  static const double _height = 8;
  static const double _cut = 6;
  static const double _gap = 3;

  final double played;

  @override
  void paint(Canvas canvas, Size size) {
    final top = (size.height - _height) / 2;
    final bottom = top + _height;
    // The top edge of the cut; it slants back to the bottom edge.
    final cut = played.clamp(0, 1) * (size.width + _cut);
    canvas
      ..clipRect(Rect.fromLTRB(0, top, size.width, bottom))
      ..drawPath(
        Path()..addPolygon([
          Offset(cut + (cut > 0 ? _gap : 0), top),
          Offset(size.width, top),
          Offset(size.width, bottom),
          Offset(cut - _cut + (cut > 0 ? _gap : 0), bottom),
        ], true),
        Paint()..color = AppColors.track,
      );
    if (cut <= 0) return;
    canvas.drawPath(
      Path()..addPolygon([
        Offset(0, top),
        Offset(cut, top),
        Offset(cut - _cut, bottom),
        Offset(0, bottom),
      ], true),
      Paint()..color = AppColors.leaderYellow,
    );
  }

  @override
  bool shouldRepaint(_TapePainter oldDelegate) => oldDelegate.played != played;
}
