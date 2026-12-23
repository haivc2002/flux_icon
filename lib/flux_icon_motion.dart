part of 'flux_icon.dart';

/// Optional motion when an icon becomes the destination of a morph.
///
/// [start] and [durationFactor] are multiples of [FluxIcon.duration].
/// The transform receives the SVG subpath index and linear progress (0..1).
/// It should end at identity unless [holdEnd] is set. Coordinates use a 24x24 grid.
@immutable
class FluxIconMotion {
  const FluxIconMotion({
    required this.transform,
    this.jump = false,
    this.intermediate,
    this.intermediateFraction = .62,
    this.holdEnd = false,
    this.start = .5,
    this.durationFactor = 1,
  }) : assert(intermediateFraction >= 0 && intermediateFraction < 1),
       assert(start >= 0 && start <= 1),
       assert(durationFactor > 0 && durationFactor < double.infinity);

  final Matrix4 Function(int index, double progress) transform;

  /// Also jump when the source and destination have the same fill style.
  final bool jump;

  /// Optional pose to animate before morphing to the final icon.
  final FIconsData? intermediate;

  final double start;
  final double durationFactor;

  /// Fraction spent animating the intermediate pose before the final morph.
  final double intermediateFraction;

  /// Keep the last transform when the animation settles.
  final bool holdEnd;

  double get _motionEnd => intermediate == null ? 1.0 : intermediateFraction;

  double get _span => math.max(1.0, start + durationFactor);
}

/// A single clock keeps the morph and destination motion in sync.
class _Transition {
  _Transition(
    List<_Stroke> source,
    this.target,
    this.startFill, {
    required this.jump,
    required FIconsData from,
  }) {
    motion = target.motion;
    direct =
        motion is _RevealMotion &&
        motion?.intermediateFraction == 0 &&
        motion?.intermediate == from &&
        startFill == (target.filled ? 1 : 0);
    final entry = motion;
    morph = _FluxIconMorph(
      source,
      entry is _FrameMotion ? entry.frame(target, 0, true) : _read(pose),
    );
  }

  late final bool direct;
  late final FluxIconMotion? motion;
  double get offset => direct ? 1 : 0;
  double timeAt(double progress) => offset + progress * (span - offset);

  Path? reveal(double time) {
    final effect = motion;
    if (effect is! _RevealMotion) return null;
    final phase = (time - effect.start) / effect.durationFactor;
    final end = effect._motionEnd;
    if (phase <= end || phase >= effect.revealEnd) return null;
    return effect.mask(_ease((phase - end) / (effect.revealEnd - end)));
  }

  late final List<_Stroke> rest = motion?.holdEnd == true
      ? [
          for (final stroke in _read(target))
            stroke.transformed(motion!.transform(stroke.index, 1), true),
        ]
      : _read(target);
  final bool jump;
  final double startFill;
  late final _FluxIconMorph morph;
  final FIconsData target;

  late final pose = motion?.intermediate ?? target;
  late final finish = _FluxIconMorph(_read(pose), _read(target));

  static const _jumpSpan = 1.6;

  double get span => math.max(jump ? _jumpSpan : 1.0, motion?._span ?? 1.0);

  double fill(double t) {
    final end = target.filled ? 1.0 : 0.0;
    return startFill + (end - startFill) * t.clamp(0.0, 1.0);
  }

  List<_Stroke> sample(double time, double t, {bool capture = false}) {
    final motion = this.motion;
    final phase = motion == null
        ? 0.0
        : (time - motion.start) / motion.durationFactor;
    final end = motion?._motionEnd ?? 1.0;
    if (phase >= 1 && (end < 1 || motion?.holdEnd == true)) return rest;
    if (end < 1 && phase > end) {
      if (motion is _RevealMotion) {
        if (phase < motion.revealEnd) {
          return phase < (motion.revealEnd + end) / 2 ? _read(pose) : rest;
        }
        final recoil = (phase - motion.revealEnd) / (1 - motion.revealEnd);
        final matrix = motion.transform(0, recoil);
        return [for (final stroke in rest) stroke.transformed(matrix, capture)];
      }
      return finish.sample(
        Curves.easeInOut.transform((phase - end) / (1 - end)),
      );
    }
    final morphEnd = motion is _FrameMotion ? motion.start : 1.0;
    final strokes = time < morphEnd
        ? morph.sample(morphEnd == 1 ? t : _ease(time / morphEnd))
        : motion is _FrameMotion
        ? motion.frame(target, phase.clamp(0.0, 1.0), capture)
        : _read(pose);
    final bounce = jump && time > 0 && time < _jumpSpan
        ? _fillJump(time / _jumpSpan, target.filled ? 1.0 : .8)
        : null;
    final moving = motion is! _FrameMotion && phase > 0 && phase < end;
    if (bounce == null && !moving) return strokes;

    return strokes
        .map((stroke) {
          if (stroke.width == 0) return stroke;
          var matrix = bounce;
          if (moving && stroke.index >= 0) {
            final local = motion!.transform(stroke.index, phase / end);
            matrix = bounce == null ? local : (bounce.clone()..multiply(local));
          }
          return matrix == null ? stroke : stroke.transformed(matrix, capture);
        })
        .toList(growable: false);
  }
}

// Overlapping pulses keep the feet anchored during compression and let the
// silhouette stretch on takeoff before settling into the landing.
Matrix4 _fillJump(double time, double strength) {
  double pulse(double start, double end) {
    if (time <= start || time >= end) return 0;
    final value = math.sin(math.pi * (time - start) / (end - start));
    return value * value;
  }

  // Leave most of the timeline for a soft descent. The two curves meet
  // with zero velocity at the apex and ease to rest at the baseline.
  const apex = .30;
  final rise = ((time - .10) / (apex - .10)).clamp(0.0, 1.0);
  final fall = ((time - apex) / (1 - apex)).clamp(0.0, 1.0);
  final remaining = 1 - fall;
  final height = time < apex
      ? rise * rise * (3 - 2 * rise)
      : remaining * remaining * remaining * (1 + 3 * fall);
  final lift = 3.2 * strength * height;
  final compress = strength * (.12 * pulse(0, .20) + .04 * pulse(.56, 1));
  final stretch = strength * pulse(.10, .46);
  final scaleY = 1 + .20 * stretch - compress;
  final scaleX = 1 - .14 * stretch + .42 * compress;
  return Matrix4.identity()
    ..translateByDouble(12, 12 + 9 * compress - lift, 0, 1)
    ..scaleByDouble(scaleX, scaleY, 1, 1)
    ..translateByDouble(-12, -12, 0, 1);
}

// Match acceleration on both sides of each reversal. At rest both
// velocity and acceleration are zero, including the end of the last swing.
double _motionValue(double t, List<(double, double)> keys) {
  double acceleration(int i) {
    if (i == 0 || i == keys.length - 1) return 0;
    final (time, value) = keys[i];
    final before = keys[i - 1];
    final after = keys[i + 1];
    final left = time - before.$1;
    final right = after.$1 - time;
    final a = (before.$2 - value) / (left * left);
    final b = (after.$2 - value) / (right * right);
    if (a * b <= 0) return 0;
    return math.pi * math.pi * a * b / (a + b);
  }

  for (var i = 1; i < keys.length; i++) {
    final (end, to) = keys[i];
    if (t > end) continue;
    final (start, from) = keys[i - 1];
    final duration = end - start;
    final u = (t - start) / duration;
    final v = 1 - u;
    // Quintic Hermite interpolation with zero velocity at the turning points.
    final mix = u * u * u * (10 - 15 * u + 6 * u * u);
    final bend = duration * u * v;
    return from +
        (to - from) * mix +
        .5 * bend * bend * (v * acceleration(i - 1) + u * acceleration(i));
  }
  return keys.last.$2;
}

// A delayed accent with a small follow-through, in 24-unit SVG coordinates.
Matrix4 _accent(
  double t, {
  double delay = 0,
  double x = 12,
  double y = 12,
  double dx = 0,
  double dy = 0,
  double angle = 0,
  double grow = 0,
  double stretchX = 0,
  double stretchY = 0,
  bool shake = false,
}) {
  if (t <= delay || t >= 1) return Matrix4.identity();
  final phase = (t - delay) / (1 - delay);
  final amount = shake
      ? _motionValue(phase, const [
          (0.0, 0.0),
          (.16, 1.0),
          (.34, -.82),
          (.53, .55),
          (.74, -.23),
          (1.0, 0.0),
        ])
      : _motionValue(phase, const [
          (0.0, 0.0),
          (.15, -.17),
          (.41, 1.0),
          (.72, -.13),
          (1.0, 0.0),
        ]);
  if (amount == 0) return Matrix4.identity();
  return Matrix4.identity()
    ..translateByDouble(x + dx * amount, y + dy * amount, 0, 1)
    ..rotateZ(angle * amount)
    ..scaleByDouble(
      1 + (grow + stretchX) * amount,
      1 + (grow + stretchY) * amount,
      1,
      1,
    )
    ..translateByDouble(-x, -y, 0, 1);
}
