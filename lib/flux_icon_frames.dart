part of 'flux_icon.dart';

double _ease(double t) => t * t * (3 - 2 * t);

Matrix4 _still(int index, double t) => Matrix4.identity();

Matrix4 _rotateAroundCenter(double angle) => Matrix4.identity()
  ..translateByDouble(12, 12, 0, 1)
  ..rotateZ(angle)
  ..translateByDouble(-12, -12, 0, 1);

/// For poses that cannot be expressed as one matrix per SVG contour.
class _FrameMotion extends FluxIconMotion {
  const _FrameMotion(
    this.frame, {
    required super.durationFactor,
    super.start = 1,
  }) : super(transform: _still);

  final List<_Stroke> Function(FIconsData, double, bool) frame;
}

_Stroke _withPath(_Stroke stroke, Path path, bool capture) {
  // Only resample when this frame is used as the source of another morph.
  if (!capture) return _Stroke(stroke.points, stroke.width, path, stroke.index);
  final metric = path.computeMetrics().first;
  return _Stroke(
    List.generate(
      _steps + 1,
      (i) => metric.getTangentForOffset(metric.length * i / _steps)!.position,
    ),
    stroke.width,
    path,
    stroke.index,
  );
}

List<_Stroke> _clockFrame(FIconsData icon, double t, bool capture) {
  final strokes = _read(icon);
  if (t >= 1) return strokes;
  final progress = _ease(t);
  final square = icon is _IconTimeSquare && !icon.filled;
  final pivot = square ? const Offset(12, 12) : const Offset(11.66, 12.72);
  final hour =
      pivot +
      Offset.fromDirection(
        math.pi + progress * 7 * math.pi / 6,
        square ? 3.95 : 4.47,
      );
  final minute =
      pivot +
      Offset.fromDirection(
        -math.pi / 2 + progress * 2 * math.pi,
        square ? 4.37 : (icon.filled ? 5.05 : 4.87),
      );
  // Union the two cutouts so overlapping hands don't cancel under even-odd fill.
  Path hand(Offset tip) {
    final length = (tip - pivot).distance;
    final shape = Path()
      ..addRRect(
        RRect.fromLTRBR(
          -.75,
          -.75,
          length + .75,
          .75,
          const Radius.circular(.75),
        ),
      );
    final matrix = Matrix4.identity()
      ..translateByDouble(pivot.dx, pivot.dy, 0, 1)
      ..rotateZ((tip - pivot).direction);
    return shape.transform(matrix.storage);
  }

  final path = icon.filled
      ? Path.combine(PathOperation.union, hand(hour), hand(minute))
      : (Path()..addPolygon([hour, pivot, minute], false));
  return [strokes.first, _withPath(strokes[1], path, capture)];
}

List<_Stroke> _writeFrame(FIconsData icon, double t, bool capture) {
  final strokes = _read(icon);
  if (t >= 1) return strokes;
  final line = icon.filled ? 1 : 0;
  final tip = icon.filled
      ? const Offset(4.24, 20.888)
      : const Offset(3.864, 20.443);
  final bounds = strokes[line].path.getBounds();
  final ink = _ease((t / .63).clamp(0.0, 1.0));
  final settle = _ease(((t - .63) / .37).clamp(0.0, 1.0));
  final penX = bounds.right - bounds.width * ink;
  final pen = Offset.lerp(Offset(penX, bounds.center.dy), tip, settle)!;
  final size = .76 + .24 * settle;
  final pencil = Matrix4.identity()
    ..translateByDouble(pen.dx, pen.dy - 1.8 * math.sin(math.pi * settle), 0, 1)
    ..rotateZ(-1.25 * (1 - settle) + .48 * ink * (1 - settle))
    ..scaleByDouble(size, size, 1, 1)
    ..translateByDouble(-tip.dx, -tip.dy, 0, 1);
  final mark = Matrix4.identity()
    ..translateByDouble(bounds.right, 0, 0, 1)
    ..scaleByDouble(ink, 1, 1, 1)
    ..translateByDouble(-bounds.right, 0, 0, 1);
  return [
    for (final stroke in strokes)
      if (stroke.index != line)
        stroke.transformed(pencil, capture)
      else if (ink > 0)
        stroke.transformed(mark, capture),
  ];
}

// Preserve the original outlines while revealing a detail joined to a filled SVG.
class _RevealMotion extends FluxIconMotion {
  const _RevealMotion({
    required super.transform,
    required super.intermediate,
    required super.start,
    required super.durationFactor,
    super.intermediateFraction,
    this.shackle = false,
    this.reverse = false,
  });

  final bool shackle;
  final bool reverse;

  // Leave time for the body to recoil once the shackle clicks into place.
  double get revealEnd => shackle ? .42 : 1;

  Path mask(double t) {
    if (shackle) {
      final edge = 4 + 7 * (reverse ? 1 - t : t);
      return Path()..addRect(
        Rect.fromLTRB(-12, reverse ? edge : -12, 36, reverse ? 36 : edge),
      );
    }
    // Advance perpendicular to the diagonal slash from upper right to lower left.
    final edge = 24 - 48 * t;
    return Path()..addPolygon([
      Offset(edge - 36, -36),
      const Offset(72, -36),
      const Offset(72, 36),
      Offset(edge + 36, 36),
    ], true);
  }
}

Matrix4 _lockBounce(int index, double t) => _shackleBounce(t, false);
Matrix4 _unlockBounce(int index, double t) => _shackleBounce(t, true);

Matrix4 _shackleBounce(double t, bool opening) {
  if (t <= 0 || t >= 1) return Matrix4.identity();
  final impulse = _motionValue(t, const [
    (0.0, 0.0),
    (.25, 1.0),
    (.56, -.48),
    (.81, .13),
    (1.0, 0.0),
  ]);
  final stretch = impulse * (opening ? .09 : -.125);
  return Matrix4.identity()
    ..translateByDouble(12, 22, 0, 1)
    ..scaleByDouble(1 - .65 * stretch, 1 + stretch, 1, 1)
    ..translateByDouble(-12, -22, 0, 1);
}
