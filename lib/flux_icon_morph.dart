part of 'flux_icon.dart';

const _steps = 128;
const _precision = 32.0;
final _cache = Expando<List<_Stroke>>();

// Measure on a larger grid so small SVG curves keep their curvature when
// Flutter flattens them to calculate arc lengths.
List<_Stroke> _read(FIconsData icon) => _cache[icon] ??= _measure(icon);

List<_Stroke> _measure(FIconsData icon) {
  final path = parseSvgPathData(icon.data);
  final scaled = path.transform(
    Matrix4.diagonal3Values(_precision, _precision, 1).storage,
  );
  final shrink = Matrix4.diagonal3Values(1 / _precision, 1 / _precision, 1);
  return [
    for (final (i, metric) in scaled.computeMetrics().indexed)
      if (metric.length > 0)
        _Stroke(
          List.generate(
            _steps + 1,
            (j) =>
                metric
                    .getTangentForOffset(metric.length * j / _steps)!
                    .position /
                _precision,
          ),
          icon.width,
          metric.extractPath(0, metric.length).transform(shrink.storage),
          i,
        ),
  ];
}

class _Stroke {
  const _Stroke(this.points, this.width, [this.original, this.index = -1]);
  final List<Offset> points;
  final double width;
  final Path? original;
  // Carry the destination SVG index through contour matching and splitting.
  final int index;

  _Stroke transformed(Matrix4 matrix, bool capture) {
    if (capture) {
      // Retarget from the visible pose if tapped again mid-swing.
      return _Stroke(
        [for (final p in points) MatrixUtils.transformPoint(matrix, p)],
        width,
        path.transform(matrix.storage),
        index,
      );
    }
    return _Stroke(points, width, path.transform(matrix.storage), index);
  }

  bool get closed => (points.first - points.last).distanceSquared < .01;

  Path get path {
    if (original != null) return original!;
    if (!closed || (points.first - points[_steps ~/ 2]).distanceSquared < .01) {
      final result = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < _steps; i++) {
        final p = points[i];
        final end = (p + points[i + 1]) * .5;
        result.quadraticBezierTo(p.dx, p.dy, end.dx, end.dy);
      }
      return result..lineTo(points.last.dx, points.last.dy);
    }
    // Join through midpoints so every segment shares its tangent with the next.
    final start = (points[_steps - 1] + points.first) * .5;
    final result = Path()..moveTo(start.dx, start.dy);
    for (var i = 0; i < _steps; i++) {
      final p = points[i];
      final end = (p + points[(i + 1) % _steps]) * .5;
      result.quadraticBezierTo(p.dx, p.dy, end.dx, end.dy);
    }
    return result..close();
  }

  double get area {
    var sum = 0.0;
    for (var i = 0; i < _steps; i++) {
      final p = points[i], q = points[i + 1];
      sum += p.dx * q.dy - q.dx * p.dy;
    }
    final first = points.first, last = points.last;
    return (sum + last.dx * first.dy - first.dx * last.dy).abs() * .5;
  }

  // Fractional arc-length index, wrapping around the seam of a loop.
  Offset at(double index) {
    final base = index.floor();
    return Offset.lerp(
      points[base % _steps],
      points[(base + 1) % _steps],
      index - base,
    )!;
  }

  _Stroke get collapsed {
    final center =
        points.fold(Offset.zero, (a, b) => a + b) / points.length.toDouble();
    return _Stroke(List.filled(points.length, center), 0);
  }

  // Choose the direction and seam that minimize travel between contours.
  _Stroke alignedTo(_Stroke other) {
    final loop = closed;
    var best = double.infinity;
    int start = 0, step = 1;
    for (final direction in [1, -1]) {
      for (var shift = 0; shift < (loop ? _steps : 1); shift++) {
        final base = loop ? shift : (direction == 1 ? 0 : _steps);
        var cost = 0.0;
        for (var i = 0; i <= _steps; i += 4) {
          final j = base + direction * i;
          cost +=
              (points[loop ? j % _steps : j] - other.points[i]).distanceSquared;
          if (cost >= best) break;
        }
        if (cost < best) {
          best = cost;
          start = base;
          step = direction;
        }
      }
    }
    return _Stroke(
      List.generate(points.length, (i) {
        final j = start + step * i;
        return points[loop ? j % _steps : j];
      }),
      width,
      null,
      index,
    );
  }
}

// Rejoin contiguous arcs even when the same SVG also has open lines.
List<_Stroke> _contours(List<_Stroke> input) {
  final strokes = input.where((s) => s.width > 0).toList();
  final result = <_Stroke>[];
  for (var i = 0; i < strokes.length; i++) {
    final first = strokes[i];
    var last = i;
    while ((first.points.first - strokes[last].points.last).distanceSquared >=
            .01 &&
        last + 1 < strokes.length) {
      final next = strokes[last + 1];
      if (next.width != first.width ||
          next.closed ||
          (strokes[last].points.last - next.points.first).distanceSquared >=
              .01) {
        break;
      }
      last++;
    }
    if (last == i ||
        (first.points.first - strokes[last].points.last).distanceSquared >=
            .01) {
      result.add(first);
      continue;
    }
    final path = Path()
      ..addPolygon([
        ...first.points,
        for (var j = i + 1; j <= last; j++) ...strokes[j].points.skip(1),
      ], true);
    final metric = path.computeMetrics().first;
    result.add(
      _Stroke(
        List.generate(
          _steps + 1,
          (j) =>
              metric.getTangentForOffset(metric.length * j / _steps)!.position,
        ),
        first.width,
        null,
        first.index,
      ),
    );
    i = last;
  }
  return result;
}

// An interrupted outline should open along its own perimeter. Interpolating
// the endpoints in a straight line cuts across the curve and moves its corners.
class _Arc {
  _Arc(this.stroke, this.start, this.end, this.reversed);
  final _Stroke stroke;
  final double start;
  final double end;
  final bool reversed;
  double left = 0, right = 0;

  static _Arc? project(_Stroke loop, _Stroke stroke) {
    if (stroke.closed) return null;
    int nearest(Offset p) {
      var best = double.infinity;
      var index = 0;
      for (var i = 0; i < _steps; i++) {
        final distance = (p - loop.points[i]).distanceSquared;
        if (distance < best) {
          best = distance;
          index = i;
        }
      }
      return index;
    }

    final a = nearest(stroke.points.first);
    final b = nearest(stroke.points.last);
    if (a == b) return null;
    for (final reverse in [false, true]) {
      final start = (reverse ? b : a).toDouble();
      final span = ((reverse ? a : b) - start) % _steps;
      var matches = true;
      for (var i = 0; i <= _steps; i += 8) {
        final delta =
            loop.at(start + span * i / _steps) -
            stroke.points[reverse ? _steps - i : i];
        if (delta.distanceSquared > .25) {
          matches = false;
          break;
        }
      }
      if (matches) return _Arc(stroke, start, start + span, reverse);
    }
    return null;
  }

  _Stroke sample(_Stroke loop, double t, double scale, _Stroke target) {
    final points = List.generate(_steps + 1, (i) {
      final fraction = i / _steps;
      final index = start + (end - start) * fraction;
      final shift = right * fraction - left * (1 - fraction);
      final source = stroke.points[reversed ? _steps - i : i];
      final p =
          loop.at(index + t * shift) + (source - loop.at(index)) * (1 - t);
      return _scaled(p, scale);
    });
    return _Stroke(points, target.width, null, target.index);
  }
}

Offset _scaled(Offset p, double scale) {
  const center = Offset(12, 12);
  return scale == 1 ? p : center + (p - center) * scale;
}

class _FluxIconMorph {
  final _tracks = <(_Stroke, _Stroke, List<Offset>?)>[];
  final _arcs = <(_Stroke, _Arc, bool)>[];

  _FluxIconMorph(List<_Stroke> source, List<_Stroke> target) {
    final from = _contours(source);
    final to = _contours(target);
    _matchArcs(from, to, false);
    _matchArcs(to, from, true);

    // Match nested silhouettes from outside in, independent of SVG order.
    final left = from.where((s) => s.closed).toList()..sort(_byArea);
    final right = to.where((s) => s.closed).toList()..sort(_byArea);
    for (var i = 0; i < left.length && i < right.length; i++) {
      _pair(left[i], right[i]);
      from.remove(left[i]);
      to.remove(right[i]);
    }
    _matchSplitOutlines(from, to, false);
    _matchSplitOutlines(to, from, true);
    final hasOutline = _tracks.isNotEmpty || _arcs.isNotEmpty;
    // Prefer strokes that occupy the same space, including reversed paths.
    final pairs = [
      for (final a in from)
        for (final b in to)
          if (!hasOutline || a.closed == b.closed) (a, b, _distance(a, b)),
    ]..sort((a, b) => a.$3.compareTo(b.$3));
    for (final (a, b, _) in pairs) {
      if (!from.contains(a) || !to.contains(b)) continue;
      _pair(a, b);
      from.remove(a);
      to.remove(b);
    }
    for (final a in from) {
      _tracks.add((a, a.collapsed, null));
    }
    for (final b in to) {
      _tracks.add((b.collapsed, b, null));
    }
  }

  static int _byArea(_Stroke a, _Stroke b) => b.area.compareTo(a.area);

  static double _distance(_Stroke a, _Stroke b) {
    if (a.closed != b.closed) {
      // Match a silhouette to a comparably sized arc before small interior details.
      final left = a.path.getBounds();
      final right = b.path.getBounds();
      final dw = left.width - right.width;
      final dh = left.height - right.height;
      return dw * dw + dh * dh + (left.center - right.center).distanceSquared;
    }
    double forward = 0, backward = 0;
    for (var i = 0; i <= _steps; i += 16) {
      forward += (a.points[i] - b.points[i]).distanceSquared;
      backward += (a.points[i] - b.points[_steps - i]).distanceSquared;
    }
    return forward < backward ? forward : backward;
  }

  void _pair(_Stroke a, _Stroke b) {
    if (a.closed && !b.closed) {
      a = a.alignedTo(b);
    } else {
      b = b.alignedTo(a);
    }
    _tracks.add((a, b, _smoothMidpoint(a, b)));
  }

  // Two arcs facing each other can form the next outline together. Find
  // the closest seam on that outline, then send one arc around each side.
  void _matchSplitOutlines(
    List<_Stroke> loops,
    List<_Stroke> pieces,
    bool closing,
  ) {
    for (final loop in loops.where((s) => s.closed).toList()) {
      final curved = pieces.where((s) => !s.closed && s.area > 1).toList()
        ..sort(_byArea);
      if (curved.length < 2) return;
      final a = curved.first;
      final b = curved[1];
      final start = a.points.first, end = a.points.last;
      final reverse =
          (start - b.points.first).distance < (start - b.points.last).distance;
      final other = reverse ? b.points.reversed.toList() : b.points;
      final gap = (start - other.last).distance + (end - other.first).distance;
      if (gap > (start - end).distance ||
          (a.points[_steps ~/ 2] - other[_steps ~/ 2]).distance <
              (start - end).distance * .4) {
        continue;
      }
      var best = double.infinity;
      var seam = 0, step = 1;
      for (final direction in [1, -1]) {
        for (var shift = 0; shift < _steps; shift++) {
          var cost = 0.0;
          for (var i = 0; i <= _steps; i += 8) {
            final j = shift + direction * (i ~/ 2);
            cost +=
                (a.points[i] - loop.points[j % _steps]).distanceSquared +
                (other[i] - loop.points[(j + _steps ~/ 2) % _steps])
                    .distanceSquared;
          }
          if (cost < best) {
            best = cost;
            seam = shift;
            step = direction;
          }
        }
      }
      for (final (i, piece) in [a, b].indexed) {
        final half = _Stroke(
          List.generate(
            _steps + 1,
            (j) => loop.at(seam + step * (j + i * _steps) / 2),
          ),
          loop.width,
          null,
          loop.index,
        );
        if (closing) {
          _pair(piece, half);
        } else {
          _pair(half, piece);
        }
        pieces.remove(piece);
      }
      loops.remove(loop);
    }
  }

  void _matchArcs(List<_Stroke> loops, List<_Stroke> pieces, bool closing) {
    for (final loop in loops.where((s) => s.closed).toList()) {
      final arcs =
          pieces.map((s) => _Arc.project(loop, s)).whereType<_Arc>().toList()
            ..sort((a, b) => a.start.compareTo(b.start));
      if (arcs.isEmpty) continue;
      double covered = 0;
      var overlap = false;
      for (var i = 0; i < arcs.length; i++) {
        final arc = arcs[i];
        final next = arcs[(i + 1) % arcs.length];
        final gap = next.start + (i == arcs.length - 1 ? _steps : 0) - arc.end;
        if (gap < 0) overlap = true;
        arc.right = next.left = gap / 2;
        covered += arc.end - arc.start;
      }
      if (overlap || covered < _steps * .55) continue;
      loops.remove(loop);
      for (final arc in arcs) {
        pieces.remove(arc.stroke);
        _arcs.add((loop, arc, closing));
      }
    }
  }

  // Round local notches in the intermediate silhouette. The correction
  // and its derivative vanish at both endpoints.
  static List<Offset> _smoothMidpoint(_Stroke a, _Stroke b) {
    final mid = List.generate(_steps, (i) => (a.points[i] + b.points[i]) * .5);
    final loop = a.closed && b.closed;
    if (!loop) mid.add((a.points.last + b.points.last) * .5);
    final radius = loop ? _steps ~/ 7 : _steps ~/ 10;
    return List.generate(_steps + 1, (i) {
      var sum = Offset.zero;
      for (var j = 1 - radius; j < radius; j++) {
        // Reflect around the endpoints to keep tips fixed and straight lines straight.
        final k = i + j;
        final point = loop
            ? mid[k % _steps]
            : k < 0
            ? mid.first * 2 - mid[-k]
            : k > _steps
            ? mid.last * 2 - mid[2 * _steps - k]
            : mid[k];
        sum += point * (radius - j.abs()).toDouble();
      }
      return sum / (radius * radius).toDouble() - mid[i % mid.length];
    });
  }

  List<_Stroke> sample(double t) {
    final u = t.clamp(0.0, 1.0);
    final scale = 1 + (t - u) * .65;
    return [
      for (final (loop, arc, closing) in _arcs)
        arc.sample(
          loop,
          closing ? 1 - (1 - u) * (1 - u) : 1 - u * u,
          scale,
          closing ? loop : arc.stroke,
        ),
      for (final (a, b, guide) in _tracks) _interpolate(a, b, guide, u, scale),
    ];
  }

  _Stroke _interpolate(
    _Stroke a,
    _Stroke b,
    List<Offset>? guide,
    double u,
    double scale,
  ) {
    final phase = _arcs.isNotEmpty
        ? u
        : a.width == 0
        ? ((u - .28) / .72).clamp(0.0, 1.0)
        : b.width == 0
        ? (u / .72).clamp(0.0, 1.0)
        : u;
    final mix = a.width == 0 || b.width == 0
        ? phase * phase * (3 - 2 * phase)
        : phase;
    // A collapsed endpoint represents an absent line. Only animate its length.
    if (mix == 0 && a.width == 0) return a;
    if (mix == 1 && b.width == 0) return b;
    final soften = 16 * u * u * (1 - u) * (1 - u);

    final points = List.generate(_steps + 1, (i) {
      var p = Offset.lerp(a.points[i], b.points[i], mix)!;
      if (guide != null) p += guide[i] * soften;
      return _scaled(p, scale);
    });
    return _Stroke(points, b.width == 0 ? a.width : b.width, null, b.index);
  }
}
