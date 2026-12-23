import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flux_icon/flux_icon.dart';

void main() {
  for (final icon in [FIcons.eye_slash, FIcons.eye_slash_fill]) {
    testWidgets('open eye before slash, filled=${icon.filled}', (tester) async {
      final motion = icon.motion!;
      final eye = icon.filled ? FIcons.eye_fill : FIcons.eye;
      expect(motion.intermediate, eye);
      final peak = motion.transform(0, .38);
      expect(peak.entry(0, 0), lessThan(1));
      expect(peak.entry(1, 1), greaterThan(1));
      expect(motion.transform(0, 1), Matrix4.identity());
      await tester.pumpWidget(FluxIcon(eye));
      await tester.pumpWidget(FluxIcon(icon));
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
