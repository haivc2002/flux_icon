import 'package:flutter_test/flutter_test.dart';
import 'package:flux_icon_example/main.dart' as demo;
import 'package:flux_icon_example/flux_icons.g.dart';

void main() {
  testWidgets('the custom order icon switches to a built-in and back', (
    tester,
  ) async {
    demo.main();
    await tester.pumpAndSettle();
    final order = FIcons.ext.order;
    for (final label in ['Custom order', 'Complete']) {
      final row = find.text(label);
      await tester.ensureVisible(row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(
        tester.widgetList<FluxIcon>(find.byType(FluxIcon)).last.icon,
        label == 'Complete' ? order : FIcons.check_circle_fill,
      );
    }
  });
}
