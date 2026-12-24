import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flux_icon/flux_icon.dart';
import 'package:path_drawing/path_drawing.dart';

void main() {
  const icons = [
    FIcons.folder,
    FIcons.folder_fill,
    FIcons.wallet,
    FIcons.wallet_fill,
    FIcons.pie_chart,
    FIcons.pie_chart_fill,
    FIcons.bookmark,
    FIcons.bookmark_fill,
    FIcons.category,
    FIcons.category_fill,
    FIcons.home,
    FIcons.home_fill,
    FIcons.chat,
    FIcons.chat_fill,
    FIcons.document,
    FIcons.document_fill,
    FIcons.document_add,
    FIcons.document_add_fill,
    FIcons.document_remove,
    FIcons.document_remove_fill,
    FIcons.document_close,
    FIcons.document_close_fill,
    FIcons.document_download,
    FIcons.document_download_fill,
    FIcons.document_upload,
    FIcons.document_upload_fill,
    FIcons.send,
    FIcons.send_fill,
    FIcons.key,
    FIcons.key_fill,
    FIcons.swap,
    FIcons.swap_fill,
    FIcons.work,
    FIcons.work_fill,
    FIcons.scan,
    FIcons.scan_fill,
    FIcons.activity,
    FIcons.activity_fill,
    FIcons.calendar,
    FIcons.calendar_fill,
    FIcons.message,
    FIcons.message_fill,
    FIcons.video,
    FIcons.video_fill,
    FIcons.plus,
    FIcons.plus_fill,
    FIcons.chart,
    FIcons.chart_fill,
    FIcons.game,
    FIcons.game_fill,
    FIcons.bag,
    FIcons.bag_fill,
    FIcons.bag_handle,
    FIcons.bag_handle_fill,
    FIcons.ticket_star,
    FIcons.ticket_star_fill,
    FIcons.more_circle,
    FIcons.more_circle_fill,
    FIcons.more_square,
    FIcons.more_square_fill,
    FIcons.discount,
    FIcons.discount_fill,
    FIcons.cart,
    FIcons.cart_fill,
    FIcons.info_circle,
    FIcons.info_circle_fill,
    FIcons.info_square,
    FIcons.info_square_fill,
    FIcons.danger,
    FIcons.danger_fill,
    FIcons.close_square,
    FIcons.close_square_fill,
    FIcons.tick_square,
    FIcons.tick_square_fill,
    FIcons.discovery,
    FIcons.discovery_fill,
    FIcons.location,
    FIcons.location_fill,
    FIcons.paper,
    FIcons.paper_fill,
    FIcons.setting,
    FIcons.setting_fill,
    FIcons.time_square,
    FIcons.time_square_fill,
    FIcons.time_circle,
    FIcons.time_circle_fill,
    FIcons.volume_up,
    FIcons.volume_up_fill,
    FIcons.volume_down,
    FIcons.volume_down_fill,
    FIcons.volume_off,
    FIcons.volume_off_fill,
    FIcons.star,
    FIcons.star_fill,
    FIcons.ticket,
    FIcons.ticket_fill,
    FIcons.camera,
    FIcons.camera_fill,
    FIcons.person_add,
    FIcons.person_add_fill,
    FIcons.people,
    FIcons.people_fill,
    FIcons.group,
    FIcons.group_fill,
    FIcons.login,
    FIcons.login_fill,
    FIcons.logout,
    FIcons.logout_fill,
    FIcons.download,
    FIcons.download_fill,
    FIcons.upload,
    FIcons.upload_fill,
    FIcons.microphone,
    FIcons.microphone_fill,
    FIcons.microphone_alt,
    FIcons.microphone_alt_fill,
    FIcons.delete,
    FIcons.delete_fill,
    FIcons.edit,
    FIcons.edit_fill,
    FIcons.edit_square,
    FIcons.edit_square_fill,
    FIcons.play,
    FIcons.play_fill,
    FIcons.shield_done,
    FIcons.shield_done_fill,
    FIcons.shield_fail,
    FIcons.shield_fail_fill,
    FIcons.eye,
    FIcons.eye_fill,
    FIcons.filter,
    FIcons.filter_fill,
    FIcons.funnel,
    FIcons.funnel_fill,
    FIcons.image,
    FIcons.image_fill,
    FIcons.image_stack,
    FIcons.image_stack_fill,
    FIcons.call,
    FIcons.call_fill,
    FIcons.call_ringing,
    FIcons.call_ringing_fill,
    FIcons.call_missed,
    FIcons.call_missed_fill,
    FIcons.call_silent,
    FIcons.call_silent_fill,
    FIcons.lock,
    FIcons.lock_fill,
    FIcons.unlock,
    FIcons.unlock_fill,
    FIcons.car,
    FIcons.car_fill,
    FIcons.dark,
    FIcons.dark_fill,
    FIcons.light,
    FIcons.light_fill,
    FIcons.language,
    FIcons.language_fill,
    FIcons.earth,
    FIcons.earth_fill,
    FIcons.battery,
    FIcons.battery_fill,
    FIcons.bank,
    FIcons.bank_fill,
    FIcons.credit_card,
    FIcons.credit_card_fill,
    FIcons.cloud,
    FIcons.cloud_fill,
    FIcons.copy,
    FIcons.copy_fill,
    FIcons.share,
    FIcons.share_fill,
  ];

  test('wallet clasp stays attached to the right edge', () {
    for (final wallet in [FIcons.wallet, FIcons.wallet_fill]) {
      final transform = wallet.motion!.transform;
      final edge = Offset(wallet.filled ? 22 : 21.639, 12);
      for (var i = 0; i <= 50; i++) {
        final clasp = transform(wallet.filled ? 1 : 0, i / 50);
        final body = transform(wallet.filled ? 0 : 2, i / 50);
        expect(
          MatrixUtils.transformPoint(clasp, edge).dx,
          closeTo(MatrixUtils.transformPoint(body, edge).dx, .001),
        );
      }
    }
  });

  const oneWay = {
    FIcons.message,
    FIcons.message_fill,
    FIcons.chart,
    FIcons.chart_fill,
  };

  test('flap starts at the seam and bars grow only upwards', () {
    for (final icon in oneWay) {
      final message = icon == FIcons.message || icon == FIcons.message_fill;
      final border = icon.filled ? 0 : (message ? 1 : 3);
      final previous = <int, double>{};
      final dynamic motion = icon.motion!;
      for (var i = 0; i <= 100; i++) {
        final List<dynamic> strokes = motion.frame(icon, i / 100, false);
        for (final stroke in strokes) {
          final int index = stroke.index;
          if (index == border) continue;
          final Rect bounds = stroke.path.getBounds();
          final extent = message ? bounds.bottom - 3 : bounds.height;
          if (i == 0) expect(extent, closeTo(0, .001));
          expect(extent, greaterThanOrEqualTo((previous[index] ?? 0) - .001));
          previous[index] = extent;
        }
      }
      expect(previous, hasLength(message ? 1 : 3));
      expect(previous.values, everyElement(greaterThan(3)));
    }
  });

  test('scan moves only the beam across the frame', () {
    for (final icon in [FIcons.scan, FIcons.scan_fill]) {
      final transform = icon.motion!.transform;
      final beam = icon.filled ? 3 : 0;
      expect(transform(beam, .27).entry(1, 3), lessThan(-7));
      expect(transform(beam, .71).entry(1, 3), greaterThan(6));
      for (var i = 0; i < 'M'.allMatches(icon.data).length; i++) {
        if (i == beam) continue;
        expect(transform(i, .27), Matrix4.identity());
        expect(transform(i, .71), Matrix4.identity());
      }
    }
  });

  test('locks compress on closing and stretch on opening', () {
    for (final icon in [
      FIcons.lock,
      FIcons.lock_fill,
      FIcons.unlock,
      FIcons.unlock_fill,
    ]) {
      final motion = icon.motion!;
      final peak = motion.transform(0, .25);
      final opening = icon == FIcons.unlock || icon == FIcons.unlock_fill;
      expect(peak.entry(1, 1), opening ? greaterThan(1) : lessThan(1));
      expect(
        MatrixUtils.transformPoint(peak, const Offset(12, 22)).dy,
        closeTo(22, .001),
      );
      expect(motion.transform(0, 1), Matrix4.identity());
    }
  });

  test('discovery needle stays centered throughout the turn', () {
    for (final icon in [FIcons.discovery, FIcons.discovery_fill]) {
      final paths = parseSvgPathData(icon.data)
          .computeMetrics()
          .map((metric) => metric.extractPath(0, metric.length))
          .toList();
      final needle = icon.filled ? 1 : 0;
      final center = paths[1 - needle].getBounds().center;
      expect((center - const Offset(12, 12)).distance, lessThan(.01));
      for (var frame = 0; frame <= 20; frame++) {
        final rotation = icon.motion!.transform(needle, frame / 20);
        final bounds = paths[needle].transform(rotation.storage).getBounds();
        expect((bounds.center - center).distance, lessThan(.05));
      }
    }
  });

  testWidgets('standalone icons transition to and from sky icons', (
    tester,
  ) async {
    for (final icon in [
      FIcons.wifi,
      FIcons.light,
      FIcons.auto,
      FIcons.bluetooth,
      FIcons.fingerprint,
      FIcons.face_id,
      FIcons.qr_code,
      FIcons.refresh,
      FIcons.link,
      FIcons.dark,
      FIcons.wifi,
    ]) {
      await tester.pumpWidget(FluxIcon(icon));
      await tester.pump(const Duration(milliseconds: 420));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('catalog pairs render and morph in both directions', (
    tester,
  ) async {
    Widget grid(int parity) => Wrap(
      children: [
        for (var i = parity; i < icons.length; i += 2)
          FluxIcon(icons[i], size: 48),
      ],
    );
    for (var i = 0; i < icons.length; i++) {
      expect(icons[i].filled, i.isOdd);
      final icon = icons[i];
      if (icon == FIcons.eye || icon == FIcons.eye_fill) {
        final blink = icon.motion!.transform;
        expect(blink(0, .34).entry(1, 1), lessThan(.1));
        expect(blink(0, .73).entry(1, 1), greaterThan(1));
        expect(blink(0, 1), Matrix4.identity());
      } else {
        final effect = icon.motion!;
        final transform = effect.transform;
        final count = 'M'.allMatches(icon.data).length;
        var moved = false;
        for (var index = 0; index < count; index++) {
          expect(transform(index, 0), Matrix4.identity(), reason: '$icon');
          for (var frame = 1; frame < 20; frame++) {
            final matrix = transform(index, frame / 20);
            expect(
              matrix.storage.every((v) => v.isFinite),
              isTrue,
              reason: '$icon',
            );
            moved |= matrix != Matrix4.identity();
          }
          if (icon == FIcons.discovery || icon == FIcons.discovery_fill) {
            expect(effect.holdEnd, isTrue);
            final needle = index == (icon.filled ? 1 : 0);
            const point = Offset(18, 12);
            final last = MatrixUtils.transformPoint(transform(index, 1), point);
            final before = MatrixUtils.transformPoint(
              transform(index, .999),
              point,
            );
            expect(last.dx, closeTo(needle ? 6 : 18, .001));
            expect((last - before).distance, lessThan(.001));
          } else if (effect.holdEnd) {
            final right = MatrixUtils.transformPoint(
              transform(index, 1),
              const Offset(18, 12),
            );
            expect(right.dx, closeTo(12, .001));
            expect(right.dy, closeTo(18, .001));
          } else {
            expect(transform(index, 1), Matrix4.identity(), reason: '$icon');
          }
        }
        if (effect.intermediateFraction == 0) {
          expect(effect.intermediate, isNotNull);
        } else if (!const {
          ...oneWay,
          FIcons.earth,
          FIcons.earth_fill,
          FIcons.dark,
          FIcons.dark_fill,
          FIcons.time_circle,
          FIcons.time_circle_fill,
          FIcons.time_square,
          FIcons.time_square_fill,
          FIcons.edit,
          FIcons.edit_fill,
        }.contains(icon)) {
          expect(moved, isTrue, reason: '$icon');
        }
      }
    }
    await tester.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: grid(0)),
    );
    for (final parity in [1, 0]) {
      await tester.pumpWidget(
        Directionality(textDirection: TextDirection.ltr, child: grid(parity)),
      );
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
    }
  });
}
