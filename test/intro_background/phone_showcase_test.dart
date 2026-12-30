import 'dart:ui' show PictureRecorder;

import 'package:flutter/material.dart';
import 'package:flutter_portfolio/view/intro/components/background/intro_scene.dart';
import 'package:flutter_portfolio/view/intro/components/background/mock_screens.dart';
import 'package:flutter_portfolio/view/intro/components/background/phone_showcase.dart';
import 'package:flutter_portfolio/view/intro/components/background/scene_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the phone fits its box or is left out', () {
    expect(phoneRectIn(const Size(60, 600)), isNull);
    expect(phoneRectIn(const Size(81, 600))!.width, 70);
    final big = phoneRectIn(const Size(440, 900))!;
    expect(big.width, 190);
    expect(big.height, closeTo(389.5, 1e-9));
    expect(big.center, const Offset(220, 450));
    expect(phoneRectIn(const Size(300, 300))!.width, closeTo(66, 1e-9)); // short window
    for (var w = 0.0; w <= 500; w += 1) {
      final r = phoneRectIn(Size(w, 700));
      expect(r == null || (r.width <= w && r.height <= 700 * 0.46), isTrue, reason: 'width $w');
    }
  });

  test('a floating card stays below the top of the page for as long as it can be seen', () {
    // On desktop and tablet widths the phone's box is as tall as the page. These are the free
    // space beside the text in common windows, wide and short laptop ones among them.
    const boxes = [Size(286, 610), Size(223, 530), Size(440, 830), Size(180, 530), Size(90, 580), Size(260, 700), Size(300, 300)];
    const drifts = [Offset(1.05, -1.15), Offset(-0.25, -1.2)]; // desktop, tablet
    for (final box in boxes) {
      final phone = phoneRectIn(box)!;
      for (final drift in drifts) {
        for (final order in [0, 1]) {
          for (var progress = 0.0; progress <= 1; progress += 0.01) {
            final pose = cardPose(FloatingCard(screen: 0, progress: progress, order: order), drift);
            if (pose.opacity < 0.05) continue;
            final top = phone.center.dy + pose.bounds.top * phone.width;
            expect(top, greaterThanOrEqualTo(0), reason: 'box $box, drift $drift, order $order, progress ${progress.toStringAsFixed(2)}');
          }
        }
      }
    }
  });

  test('a card ends up smaller than the screen it left', () {
    final end = cardPose(const FloatingCard(screen: 0, progress: 1, order: 0), const Offset(1.05, -1.15));
    expect(end.scale, closeTo(0.78, 0.005));
    expect(end.opacity, 0);
  });

  test('every drawn screen paints', () {
    final canvas = Canvas(PictureRecorder());
    for (var i = 0; i < sceneCount; i++) {
      paintMockScreen(canvas, i);
    }
  });

  testWidgets('paints through a whole loop without errors, and ignores taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(Directionality(
      textDirection: TextDirection.ltr,
      child: IntroScene(
        child: Stack(children: [
          Positioned.fill(child: GestureDetector(onTap: () => taps++, behavior: HitTestBehavior.opaque)),
          const Positioned.fill(child: PhoneShowcase()),
        ]),
      ),
    ));
    for (var i = 0; i < 62; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(tester.takeException(), isNull);
    await tester.tapAt(const Offset(400, 300));
    expect(taps, 1);
  });

  testWidgets('paints nothing without a scene', (tester) async {
    await tester.pumpWidget(const PhoneShowcase());
    expect(find.byType(CustomPaint), findsNothing);
  });
}
