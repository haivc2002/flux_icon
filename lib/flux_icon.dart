/// Animated outline and filled Flutter icons with custom SVG path support.
library;

import 'dart:math' as math;
import 'dart:ui' show ClipOp, PathOperation;

import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

part 'flux_icon_data.dart';
part 'flux_icons_additional.dart';
part 'f_icons.dart';
part 'flux_icon_morph.dart';
part 'flux_icon_motion.dart';
part 'flux_icon_frames.dart';

/// Displays a Flux icon using the surrounding [IconTheme].
class FluxIcon extends StatefulWidget {
  /// Creates an icon, for example `const FluxIcon(FIcons.eye)`.
  const FluxIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth,
    this.duration = const Duration(milliseconds: 420),
    this.curve = const Cubic(.42, 0, .28, 1.28),
    this.semanticLabel,
  }) : assert(size == null || size >= 0),
       assert(strokeWidth == null || strokeWidth > 0);

  /// The vector to display.
  final FIconsData icon;

  /// Width and height in logical pixels. Defaults to the icon theme size.
  final double? size;

  /// Stroke color. Defaults to the icon theme color.
  final Color? color;

  /// Stroke thickness on the 24-unit design grid.
  final double? strokeWidth;

  /// Morph duration. An optional destination motion can extend past it.
  final Duration duration;

  /// Easing applied to the morph.
  final Curve curve;

  /// Accessible label for standalone icons.
  final String? semanticLabel;

  @override
  State<FluxIcon> createState() => _FluxIconState();
}

class _FluxIconState extends State<FluxIcon>
    with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(vsync: this);
  _Transition? _transition;
  FIconsData? _from;

  @override
  void didUpdateWidget(FluxIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    final a = oldWidget.icon;
    final b = widget.icon;
    if (a == b) return;
    final previous = _progress.isAnimating ? _transition : null;
    final time = previous?.timeAt(_progress.value) ?? 0.0;
    final t = oldWidget.curve.transform(time.clamp(0.0, 1.0));
    final source =
        previous?.sample(time, t, capture: true) ??
        _transition?.rest ??
        _read(a);
    final back = previous != null && b == _from && time < 1;
    final fill = previous?.fill(t) ?? (a.filled ? 1.0 : 0.0);
    final transition = _Transition(
      source,
      b,
      fill,
      from: a,
      jump:
          (a.filled != b.filled && b._jumpOnFillChange) ||
          b.motion?.jump == true,
    );
    _transition = transition;
    _from = a;
    _progress.duration =
        widget.duration *
        (back && !transition.jump ? time : 1) *
        (transition.span - transition.offset);
    _progress.forward(from: 0);
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color;
    final size = widget.size;
    final semanticLabel = widget.semanticLabel;
    final theme = IconTheme.of(context);
    final base = color ?? theme.color ?? const Color(0xff000000);
    final opacity = theme.opacity ?? 1;
    final extent = size ?? theme.size ?? 24;
    final graphic = CustomPaint(
      size: Size.square(extent),
      painter: _FluxPainter(
        widget.icon,
        _progress,
        _transition,
        widget.curve,
        opacity == 1 ? base : base.withValues(alpha: base.a * opacity),
        widget.strokeWidth,
      ),
    );
    return semanticLabel == null
        ? graphic
        : Semantics(label: semanticLabel, child: graphic);
  }
}

class _FluxPainter extends CustomPainter {
  _FluxPainter(
    this.icon,
    this.progress,
    this.transition,
    this.curve,
    this.color,
    this.strokeWidth,
  ) : super(repaint: progress);

  final AnimationController progress;
  final _Transition? transition;
  final Curve curve;

  final FIconsData icon;
  final Color color;
  final double? strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (side <= 0) return;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 24);
    final active = progress.isAnimating ? transition : null;
    final time = active?.timeAt(progress.value) ?? 0.0;
    final t = curve.transform(time.clamp(0.0, 1.0));
    final mask = active?.reveal(time);
    if (active != null && mask != null) {
      final outside = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(const Rect.fromLTRB(-8, -8, 32, 32))
        ..addPath(mask, Offset.zero);
      final fill = icon.filled ? 1.0 : 0.0;
      canvas.save();
      canvas.clipPath(outside, doAntiAlias: false);
      _draw(canvas, paint, _read(active.pose), fill);
      canvas.restore();
      canvas.clipPath(mask, doAntiAlias: false);
      _draw(canvas, paint, active.rest, fill);
    } else {
      final strokes =
          active?.sample(time, t) ?? transition?.rest ?? _read(icon);
      final fill = active?.fill(t) ?? (icon.filled ? 1.0 : 0.0);
      _draw(canvas, paint, strokes, fill);
    }
    canvas.restore();
  }

  void _draw(Canvas canvas, Paint paint, List<_Stroke> strokes, double fill) {
    final shape = fill > 0 ? (Path()..fillType = PathFillType.evenOdd) : null;
    final overlayIndex = icon._overlayContour;
    Path? overlay;
    if (fill > 0) paint.color = color.withValues(alpha: color.a * (1 - fill));
    for (final stroke in strokes) {
      if (stroke.width <= 0) continue;
      final path = stroke.path;
      if (stroke.index == overlayIndex) {
        overlay = path;
      } else {
        shape?.addPath(path, Offset.zero);
      }
      if (fill < 1) {
        paint.strokeWidth = strokeWidth ?? stroke.width;
        canvas.drawPath(path, paint);
      }
    }
    if (shape != null) {
      paint.style = PaintingStyle.fill;
      paint.color = color.withValues(alpha: color.a * fill);
      if (overlay != null && icon._overlayGap > 0) {
        final bounds = overlay.getBounds();
        final gap = Rect.fromLTRB(
          bounds.left,
          bounds.top - icon._overlayGap * fill,
          bounds.right,
          bounds.top,
        );
        canvas.save();
        canvas.clipRect(gap, clipOp: ClipOp.difference);
        canvas.drawPath(shape, paint);
        canvas.restore();
      } else {
        canvas.drawPath(shape, paint);
      }
      if (overlay != null) canvas.drawPath(overlay, paint);
    }
  }

  @override
  bool shouldRepaint(_FluxPainter old) =>
      icon != old.icon ||
      curve != old.curve ||
      color != old.color ||
      strokeWidth != old.strokeWidth;
}
