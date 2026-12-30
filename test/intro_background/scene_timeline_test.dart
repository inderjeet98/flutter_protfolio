import 'package:flutter_portfolio/view/intro/components/background/scene_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loop value maps onto scenes and wraps', () {
    expect(SceneTime.fromLoop(0.5).position, closeTo(2.5, 1e-9));
    expect(SceneTime.fromLoop(1).position, 0);
  });

  test('typing runs from typeStart to typeEnd', () {
    const t = SceneTime(2.31);
    expect(t.scene, 2);
    expect(t.typed, closeTo(0.5, 1e-9));
    expect(t.isTyping, isTrue);
    expect(const SceneTime(2.02).typed, 0);
    expect(const SceneTime(2.7).typed, 1);
  });

  test('the phone swaps screens when the code is complete', () {
    expect(const SceneTime(2.31).screenInPhone, 1);
    expect(const SceneTime(2.31).arrival, 1);
    expect(const SceneTime(2.58).screenInPhone, 2);
    expect(const SceneTime(2.58).arrival, closeTo(0, 1e-9));
    expect(const SceneTime(2.66).arrival, closeTo(0.5, 1e-9));
    expect(const SceneTime(2.9).arrival, 1);
    expect(const SceneTime(0.1).screenInPhone, 4);
  });

  test('code fades out at the end of a scene', () {
    expect(const SceneTime(2.5).codeOpacity, 1);
    expect(const SceneTime(2.96).codeOpacity, closeTo(0.5, 1e-9));
  });

  test('the old screen floats away as a card', () {
    final cards = const SceneTime(2.58).floatingCards;
    expect(cards.map((c) => c.screen), [0, 1]);
    expect(cards.last.progress, closeTo(0, 1e-9));
    expect(cards.first.progress, closeTo(1 / 1.15, 1e-9));
    expect(const SceneTime(2.9).floatingCards.single.screen, 1);
    expect(const SceneTime(0.1).floatingCards.single.screen, 3); // wraps round the loop
  });

  test('never more than two cards, progress always in 0..1', () {
    for (var p = 0.0; p < sceneCount; p += 0.01) {
      final cards = SceneTime(p).floatingCards;
      expect(cards.length, lessThanOrEqualTo(2));
      for (final c in cards) {
        expect(c.progress, inInclusiveRange(0, 1));
      }
    }
  });

  test('a word is at its largest a moment after it is typed, then settles back', () {
    expect(zoomAmount(-0.5), 0);
    expect(zoomAmount(0), 0);
    expect(zoomAmount(wordZoomRise), closeTo(1, 1e-9));
    expect(zoomAmount(wordZoomSeconds), 0);
    expect(zoomAmount(30), 0);

    // Up all the way to the peak, down all the way after it.
    final amounts = [for (var i = 0; i <= 90; i++) zoomAmount(i * wordZoomSeconds / 90)];
    final peak = amounts.indexOf(amounts.reduce((a, b) => a > b ? a : b));
    for (var i = 1; i < amounts.length; i++) {
      expect(amounts[i], inInclusiveRange(0, 1));
      expect(amounts[i], i <= peak ? greaterThanOrEqualTo(amounts[i - 1]) : lessThanOrEqualTo(amounts[i - 1]));
    }
  });

  test('typedAtLocal is the moment that many characters are typed', () {
    expect(typedAtLocal(0, 200), typeStart);
    expect(typedAtLocal(200, 200), closeTo(typeEnd, 1e-9));
    expect(SceneTime(3 + typedAtLocal(50, 200)).typed, closeTo(0.25, 1e-9));
  });

  test('every word has stopped zooming before the still frame and before the code fades', () {
    const lastZoomEnds = typeEnd + wordZoomSeconds / sceneSeconds;
    expect(lastZoomEnds, lessThan(stillPosition));
    expect(lastZoomEnds, lessThan(codeFadeStart));
  });
}
