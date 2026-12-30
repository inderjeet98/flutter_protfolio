/// The clock of the home screen's background.
///
/// The background loops through [sceneCount] scenes. In each one a code snippet types itself,
/// then the phone swaps to the screen that code "builds" and the screen it replaces floats away
/// as a card. The times below are fractions of one scene, 0 to 1.
library;

const int sceneCount = 5;
const double sceneSeconds = 6;

/// The code starts typing.
const double typeStart = 0.04;

/// The code is complete, and the phone swaps screens.
const double typeEnd = 0.58;

/// The new screen has settled in the phone.
const double swapEnd = 0.74;

/// The code fades out from here to the end of the scene.
const double codeFadeStart = 0.92;

/// How long a card floats after leaving the phone, in scenes.
const double cardLife = 1.15;

/// The frame shown, unmoving, to visitors who asked their device for reduced motion.
const double stillPosition = 0.8;

/// Some words of the code zoom when they are typed. This is for how long, in seconds.
const double wordZoomSeconds = 0.9;

/// A zooming word is at its largest this long after it is typed, in seconds.
const double wordZoomRise = 0.2;

/// How many times its normal size a zooming word is at its largest.
const double wordZoomPeak = 1.6;

/// When in a scene, 0 to 1, the first [characters] of a snippet of [total] characters are typed.
double typedAtLocal(int characters, int total) => typeStart + (typeEnd - typeStart) * characters / total;

/// How zoomed a word is [age] seconds after it was typed: 0 at its normal size, 1 at its largest.
/// It jumps up quickly and settles back slowly.
double zoomAmount(double age) {
  if (age <= 0 || age >= wordZoomSeconds) return 0;
  if (age < wordZoomRise) {
    final left = 1 - age / wordZoomRise;
    return 1 - left * left * left;
  }
  final back = (age - wordZoomRise) / (wordZoomSeconds - wordZoomRise);
  return 1 - back * back * (3 - 2 * back);
}

/// A screen that has left the phone and is floating away.
class FloatingCard {
  const FloatingCard({required this.screen, required this.progress, required this.order});

  final int screen;

  /// 0 as it leaves the phone, 1 when it is gone.
  final double progress;

  /// The scene it left in. Cards alternate their path by this.
  final int order;
}

/// One moment of the loop.
class SceneTime {
  /// [position] counts scenes: 2.5 is halfway through the third. It is at least 0 and less than
  /// [sceneCount].
  const SceneTime(this.position);

  /// From the loop animation's value, which runs 0 to 1 over the whole loop.
  factory SceneTime.fromLoop(double value) => SceneTime((value * sceneCount) % sceneCount);

  final double position;

  int get scene => position.floor() % sceneCount;

  /// How far through the current scene, 0 to 1.
  double get local => position - position.floor();

  /// How much of the current scene's code is typed, 0 to 1.
  double get typed => ((local - typeStart) / (typeEnd - typeStart)).clamp(0.0, 1.0);

  bool get isTyping => typed > 0 && typed < 1;

  double get codeOpacity => 1 - ((local - codeFadeStart) / (1 - codeFadeStart)).clamp(0.0, 1.0);

  /// The screen inside the phone: the previous scene's until this scene's code is complete.
  int get screenInPhone => local >= typeEnd ? scene : (scene - 1) % sceneCount;

  /// How far the screen in the phone has slid into place: 0 as the swap starts, 1 once settled.
  double get arrival => local < typeEnd ? 1 : ((local - typeEnd) / (swapEnd - typeEnd)).clamp(0.0, 1.0);

  /// The screens floating away right now, oldest first.
  List<FloatingCard> get floatingCards {
    final cards = <FloatingCard>[];
    for (var left = 0; left < sceneCount; left++) {
      // Scenes since the swap in scene `left`. For the current scene this is `local - typeEnd`,
      // the same sum screenInPhone compares, so a card appears in the very frame the phone lets
      // go of its screen.
      var age = (scene - left) % sceneCount + (local - typeEnd);
      if (age < 0) age += sceneCount;
      if (age < cardLife) {
        cards.add(FloatingCard(screen: (left - 1) % sceneCount, progress: age / cardLife, order: left));
      }
    }
    cards.sort((a, b) => b.progress.compareTo(a.progress));
    return cards;
  }
}
