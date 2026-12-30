import 'dart:ui';

import 'package:flutter_portfolio/view/intro/components/background/code_snippets.dart';
import 'package:flutter_portfolio/view/intro/components/background/floating_words.dart';
import 'package:flutter_portfolio/view/intro/components/background/scene_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

/// The names in a scene's code, such as Scaffold or ChatHeader, in the order they are typed.
List<String> namesOf(int scene) => [
      for (final t in highlight(codeSnippets[scene]))
        if (t.kind == CodeKind.type) t.text
    ];

/// How many names there are in the whole loop.
final int nameCount = [for (var s = 0; s < sceneCount; s++) namesOf(s).length].reduce((a, b) => a + b);

/// When in its scene, 0 to 1, the last letter of [word] is typed.
double typedAt(int scene, String word) {
  final end = codeSnippets[scene].indexOf(word) + word.length;
  return typedAtLocal(end, codeSnippets[scene].length);
}

void main() {
  test('a word of the code starts to float the moment it is typed, and is gone when its time is up', () {
    final at = typedAt(1, 'ChatHeader');
    expect(floatingWordsAt(SceneTime(1 + at - 0.001)).map((w) => w.text), isNot(contains('ChatHeader')));

    final word = floatingWordsAt(SceneTime(1 + at + 0.5 / sceneSeconds)).singleWhere((w) => w.text == 'ChatHeader');
    expect(word.progress, closeTo(0.5 / floatSeconds, 1e-9));
    // The first scene has ten names, and five come before it in this one.
    expect(word.spot, wordSpot(15));
    expect(word.color, wordColor(15));
    expect(word.bold, wordIsBold(15));

    expect(floatingWordsAt(SceneTime(1 + at + (floatSeconds + 0.01) / sceneSeconds)).map((w) => w.text), isNot(contains('ChatHeader')));
  });

  test('every name in the code floats, in the scene it is typed in', () {
    for (var scene = 0; scene < sceneCount; scene++) {
      final seen = <String>{};
      for (var step = 0; step < 100; step++) {
        seen.addAll(floatingWordsAt(SceneTime(scene + step / 100)).map((w) => w.text));
      }
      expect(seen, namesOf(scene).toSet());
    }
    // Twice as many as the handful that zoom inside the code.
    expect(nameCount, greaterThanOrEqualTo(45));
  });

  test('floating words come in several colours, and one never follows another of its colour', () {
    final colors = [for (var i = 0; i < nameCount; i++) wordColor(i)];
    expect(colors.toSet().length, greaterThanOrEqualTo(4));
    for (var i = 1; i < colors.length; i++) {
      expect(colors[i], isNot(colors[i - 1]));
    }
    // Solid colours. How faint a word is drawn is decided where it is drawn.
    expect(colors.every((c) => c.a == 1), isTrue);
  });

  test('some floating words are bold, in every colour', () {
    final all = [for (var i = 0; i < nameCount; i++) i];
    expect(all.where(wordIsBold).length, inInclusiveRange(nameCount ~/ 4, nameCount ~/ 2));
    for (final color in all.map(wordColor).toSet()) {
      final ofColor = all.where((i) => wordColor(i) == color);
      expect(ofColor.any(wordIsBold), isTrue);
      expect(ofColor.any((i) => !wordIsBold(i)), isTrue);
    }
  });

  test('a floating word grows well past the size it zooms to in the code, then fades out', () {
    FloatingWord at(double progress) => FloatingWord(text: 'Avatar', spot: Offset.zero, progress: progress);
    expect(at(0).scale, 1);
    expect(at(0).opacity, 0);
    expect(at(0.15).opacity, 1);

    // It only starts to fade once it is much larger than a word gets in the code.
    expect(at(0.45).opacity, 1);
    expect(at(0.45).scale, greaterThan(wordZoomPeak + 0.5));
    expect(at(0.8).opacity, inExclusiveRange(0, 0.5));
    expect(at(1).opacity, 0);
    expect(at(1).scale, floatEndScale);

    // It never stops growing.
    for (var i = 1; i <= 100; i++) {
      expect(at(i / 100).scale, greaterThan(at((i - 1) / 100).scale));
    }
  });

  test('all floating is over before the scene ends, and nothing floats in the still frame', () {
    expect(typeEnd + floatSeconds / sceneSeconds, lessThan(1));
    // The frame shown, unmoving, to visitors who asked for reduced motion.
    expect(floatingWordsAt(const SceneTime(stillPosition)), isEmpty);
  });

  test('the words are spread over all areas of the page', () {
    final count = nameCount;
    final spots = [for (var i = 0; i < count; i++) wordSpot(i)];
    for (final spot in spots) {
      expect(spot.dx, inInclusiveRange(0, 1));
      expect(spot.dy, inInclusiveRange(0, 1));
    }
    // Every quarter of the page gets its share.
    for (final left in [true, false]) {
      for (final top in [true, false]) {
        expect(spots.where((s) => (s.dx < 0.5) == left && (s.dy < 0.5) == top).length, greaterThanOrEqualTo(count ~/ 6));
      }
    }
    // A word is on the page together with the few before it, so it never lands near one of them.
    for (var i = 1; i < count; i++) {
      expect((spots[i] - spots[i - 1]).distance, greaterThan(0.3));
      for (var j = i - 1; j >= 0 && j >= i - 7; j--) {
        expect((spots[i] - spots[j]).distance, greaterThan(0.25));
      }
    }
  });

  test('a floating word stays on the page however large it gets', () {
    // Page sizes with the size the words start at there.
    const pages = [(Size(1546, 1234), 18.0), (Size(1080, 800), 18.0), (Size(720, 900), 18.0), (Size(390, 844), 12.0), (Size(360, 640), 12.0)];
    for (final (page, fontSize) in pages) {
      var index = 0;
      for (var scene = 0; scene < sceneCount; scene++) {
        for (final text in namesOf(scene)) {
          final centre = wordCentre(page, FloatingWord(text: text, spot: wordSpot(index++), progress: 1), fontSize);
          // At its largest, in a font whose letters are 0.6 of its size wide, as code fonts are.
          final halfWidth = text.length * fontSize * 0.6 * floatEndScale / 2;
          final halfHeight = fontSize * 1.2 * floatEndScale / 2;
          expect(centre.dx - halfWidth, greaterThanOrEqualTo(0), reason: '$text at $page');
          expect(centre.dx + halfWidth, lessThanOrEqualTo(page.width), reason: '$text at $page');
          expect(centre.dy - halfHeight, greaterThanOrEqualTo(0), reason: '$text at $page');
          expect(centre.dy + halfHeight, lessThanOrEqualTo(page.height), reason: '$text at $page');
        }
      }
    }
  });

  test('a word that would pass behind the text of the page is much fainter', () {
    const page = Size(1546, 1234);
    const text = Rect.fromLTRB(205, 467, 775, 827); // where the headline, description and button are
    FloatingWord at(double x, double y) => FloatingWord(text: 'Greeting', spot: Offset(x, y), progress: 0.3);

    expect(text.contains(wordCentre(page, at(0.3, 0.5), 18)), isTrue);
    expect(wordStrength(page, at(0.3, 0.5), 18, text), quietStrength);
    expect(quietStrength, lessThan(0.5));

    expect(wordStrength(page, at(0.9, 0.1), 18, text), 1); // far from it
    expect(wordStrength(page, at(0.3, 0.5), 18, null), 1); // a page with no such area

    // Its centre is beside the text, but at its largest it would reach into it.
    final beside = at(0.56, 0.5);
    expect(text.contains(wordCentre(page, beside, 18)), isFalse);
    expect(wordStrength(page, beside, 18, text), quietStrength);
  });
}
