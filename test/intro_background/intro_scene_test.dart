import 'package:flutter/material.dart';
import 'package:flutter_portfolio/view/intro/components/background/intro_scene.dart';
import 'package:flutter_portfolio/view/intro/components/background/scene_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('runs one scene every sceneSeconds', (tester) async {
    late Animation<double> loop;
    await tester.pumpWidget(IntroScene(child: Builder(builder: (context) {
      loop = IntroScene.maybeOf(context)!;
      return const SizedBox();
    })));
    await tester.pump(const Duration(seconds: 3));
    expect(SceneTime.fromLoop(loop.value).position, closeTo(0.5, 0.01));
  });

  testWidgets('reduced motion shows one still frame', (tester) async {
    late Animation<double> loop;
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: IntroScene(child: Builder(builder: (context) {
        loop = IntroScene.maybeOf(context)!;
        return const SizedBox();
      })),
    ));
    await tester.pump(const Duration(seconds: 3));
    expect(SceneTime.fromLoop(loop.value).position, closeTo(stillPosition, 1e-9));
    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('no scene above means null', (tester) async {
    Animation<double>? loop;
    await tester.pumpWidget(Builder(builder: (context) {
      loop = IntroScene.maybeOf(context);
      return const SizedBox();
    }));
    expect(loop, isNull);
  });
}
