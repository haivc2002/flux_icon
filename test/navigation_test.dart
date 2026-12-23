import 'package:flutter_test/flutter_test.dart';
import 'package:flux_icon/flux_icon.dart';

void main() {
  const icons = [
    FIcons.arrow_left,
    FIcons.arrow_right,
    FIcons.arrow_up,
    FIcons.arrow_down,
    FIcons.chevron_left,
    FIcons.chevron_right,
    FIcons.chevron_up,
    FIcons.chevron_down,
    FIcons.menu,
    FIcons.close,
    FIcons.close_circle,
    FIcons.close_circle_fill,
    FIcons.check,
    FIcons.check_circle,
    FIcons.check_circle_fill,
    FIcons.minus,
    FIcons.add,
    FIcons.sort,
    FIcons.list,
    FIcons.expand,
    FIcons.collapse,
    FIcons.undo,
    FIcons.redo,
    FIcons.drag_handle,
    FIcons.attachment,
    FIcons.pin,
    FIcons.reply,
    FIcons.forward,
    FIcons.thumb_up,
    FIcons.thumb_down,
    FIcons.emoji,
    FIcons.translate,
    FIcons.history,
    FIcons.archive,
    FIcons.music,
    FIcons.headphone,
    FIcons.pause,
    FIcons.play_arrow,
    FIcons.play_arrow_fill,
    FIcons.pause_fill,
    FIcons.stop_fill,
    FIcons.archive_fill,
    FIcons.headphone_fill,
    FIcons.music_fill,
    FIcons.stop,
  ];

  testWidgets('navigation icons morph forward and backward', (tester) async {
    for (final icon in [...icons, ...icons.reversed]) {
      final hasMotion = const [
        FIcons.check,
        FIcons.check_circle,
        FIcons.check_circle_fill,
        FIcons.close,
        FIcons.close_circle,
        FIcons.close_circle_fill,
        FIcons.music,
        FIcons.music_fill,
        FIcons.expand,
        FIcons.collapse,
      ].contains(icon);
      expect(icon.motion, hasMotion ? isNotNull : isNull);
      await tester.pumpWidget(FluxIcon(icon));
      await tester.pump(const Duration(milliseconds: 210));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
