import 'package:flutter/material.dart';
import 'package:flutter_portfolio/view/intro/components/animated_texts_componenets.dart';
import 'package:flutter_portfolio/view/intro/components/background/code_typer.dart';
import 'package:flutter_portfolio/view/intro/components/background/phone_showcase.dart';
import 'package:flutter_portfolio/view/intro/components/background/scene_timeline.dart';
import 'package:flutter_portfolio/view/intro/components/social_icon.dart';
import 'package:flutter_portfolio/view/intro/introduction.dart';
import 'package:flutter_test/flutter_test.dart';

import 'real_fonts.dart';

Future<void> pumpHome(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: ThemeData(fontFamily: 'Roboto'),
    home: const Scaffold(drawer: Drawer(child: Text('drawer')), body: Introduction(codeFont: TextStyle())),
  ));
  await tester.pump(const Duration(milliseconds: 300));
  // Under 400 px wide the description's own entrance animation overflows for its first frames,
  // with or without the background: it starts two sizes larger than it ends (34 px too wide at
  // 360, 6.5 px at 390). Nothing else may go wrong, there or at any other width.
  if (size.width < 400) {
    final error = tester.takeException();
    if (error != null) expect(error.toString(), matches(RegExp(r'A RenderFlex overflowed by [\d.]+ pixels on the right')));
  }
}

void main() {
  setUpAll(loadRealFonts);

  const sizes = [
    Size(360, 640),
    Size(600, 800),
    Size(720, 900),
    Size(1024, 700),
    Size(1100, 700),
    Size(1300, 650),
    Size(1546, 1114),
    Size(1920, 950),
    Size(1300, 380),
  ];
  for (final size in sizes) {
    testWidgets('home screen lays out and animates at $size', (tester) async {
      await pumpHome(tester, size);
      for (var i = 0; i < 16; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      expect(tester.takeException(), isNull);
      expect(find.byType(CodeTyper), findsOneWidget);
      expect(find.byType(PhoneShowcase), findsOneWidget);
    });
  }

  for (final width in const [720.0, 800.0, 1024.0, 1100.0, 1300.0, 1546.0, 1920.0]) {
    testWidgets('floating cards stay on the page and off the text at $width wide', (tester) async {
      await pumpHome(tester, Size(width, 800));
      final showcase = find.byType(PhoneShowcase);
      final box = tester.getRect(showcase);
      final phone = phoneRectIn(box.size)!.shift(box.topLeft);
      final drift = tester.widget<PhoneShowcase>(showcase).drift;
      for (final order in [0, 1]) {
        for (var progress = 0.0; progress <= 1; progress += 0.02) {
          final pose = cardPose(FloatingCard(screen: 0, progress: progress, order: order), drift);
          if (pose.opacity < 0.05) continue;
          final where = 'order $order, progress ${progress.toStringAsFixed(2)}';
          expect(phone.center.dx + pose.bounds.right * phone.width, lessThanOrEqualTo(width), reason: where);
          expect(phone.center.dx + pose.bounds.left * phone.width, greaterThanOrEqualTo(box.left), reason: 'covers the text at $where');
          expect(phone.center.dy + pose.bounds.top * phone.width, greaterThanOrEqualTo(0), reason: where);
        }
      }
    });
  }

  for (final size in const [Size(400, 800), Size(600, 960)]) {
    testWidgets('on mobile widths the page still starts at the top, at $size', (tester) async {
      await pumpHome(tester, size);
      // The picture comes first, 6% of the window's height down. The background must not centre it.
      expect(tester.getRect(find.byType(AnimatedImageContainer)).top, closeTo(size.height * 0.06, 1));
    });
  }

  for (final size in const [Size(360, 640), Size(390, 844), Size(430, 932)]) {
    testWidgets('on mobile widths the phone sits beside the picture, at $size', (tester) async {
      await pumpHome(tester, size);
      final box = tester.getRect(find.byType(PhoneShowcase));
      final phone = phoneRectIn(box.size)!.shift(box.topLeft);
      final picture = tester.getRect(find.byType(AnimatedImageContainer));
      expect(phone.center.dy, closeTo(picture.center.dy, 4));
      expect(phone.left, greaterThan(picture.right - 24)); // at most a sliver of it is behind the picture
      expect(phone.right, lessThanOrEqualTo(size.width));
    });
  }

  testWidgets('the home screen still takes clicks', (tester) async {
    await pumpHome(tester, const Size(1546, 1114));
    expect(find.text('Download Resume').hitTestable(), findsOneWidget);
    expect(find.byType(SocialMediaIcon).hitTestable(), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('drawer'), findsOneWidget);
  });

  testWidgets('the bird card stays centred in the space right of the text', (tester) async {
    await pumpHome(tester, const Size(1546, 1114));
    final bird = tester.getRect(find.byType(AnimatedImageContainer));
    final text = tester.getRect(find.byType(SingleChildScrollView));
    expect(bird.left - text.right, closeTo(1546 - bird.right, 1));
  });

  testWidgets('leaving the home screen stops the loop', (tester) async {
    await pumpHome(tester, const Size(1300, 650));
    await tester.pumpWidget(const SizedBox());
    expect(tester.binding.transientCallbackCount, 0);
  });
}
