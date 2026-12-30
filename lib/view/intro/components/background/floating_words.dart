import 'package:flutter/material.dart';

import 'code_snippets.dart';
import 'intro_scene.dart';
import 'scene_timeline.dart';

/// A floating word takes this long to zoom and fade away, in seconds.
const double floatSeconds = 2.0;

/// How many times the size it starts at a floating word is by the time it has faded away.
const double floatEndScale = 3.0;

/// The colours floating words come in: the blue of the names in the code, the site's pink, and
/// three that go with them on its dark background.
const List<Color> _colors = [Color(0xFF64B5F6), Color(0xFFFF4081), Color(0xFF4DD0E1), Color(0xFFFFD54F), Color(0xFFB388FF)];

/// The colour of the [index]th floating word of the loop. A word never has the colour of the
/// few before it, which are on the page with it.
Color wordColor(int index) => _colors[index % _colors.length];

/// Whether the [index]th floating word of the loop is bold: every third one, so that there are
/// bold words of every colour.
bool wordIsBold(int index) => index % 3 == 0;

/// A word of the code that is zooming somewhere on the page.
class FloatingWord {
  const FloatingWord({required this.text, required this.spot, required this.progress, this.color = const Color(0xFF64B5F6), this.bold = false});

  final String text;

  /// Its colour at full strength.
  final Color color;

  final bool bold;

  /// Where on the page it is: (0, 0) is the top left corner, (1, 1) the bottom right.
  final Offset spot;

  /// 0 as it appears, 1 when it is gone.
  final double progress;

  /// It grows all the time, fastest at first.
  double get scale => 1 + (floatEndScale - 1) * (1 - (1 - progress) * (1 - progress));

  /// It appears quickly, and starts to fade once it is already much larger than it began.
  double get opacity => _smooth(progress / 0.12) * (1 - _smooth((progress - 0.45) / (1 - 0.45)));
}

double _smooth(double x) {
  final t = x.clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

/// Where the [index]th floating word of the loop goes.
///
/// Each step moves most of the way across the page and more than half of the way down it, so a
/// word lands far from the ones before it, and together they cover every area of the page.
Offset wordSpot(int index) => Offset((0.8 + 0.7548776662466927 * index) % 1, (0.8 + 0.5698402909980532 * index) % 1);

/// How much of its strength a floating word keeps where the page has text to be read.
const double quietStrength = 0.4;

/// The room [text] takes at its largest when it starts at [fontSize], taking its letters to be
/// 0.6 of their size wide, as they are in a code font.
Size _reach(String text, double fontSize) => Size(text.length * fontSize * 0.6, fontSize * 1.2) * floatEndScale;

/// Where on a page of size [page] the centre of [word] is, when it starts at [fontSize].
///
/// Spots are spread over the part of the page where the word still fits at its largest.
Offset wordCentre(Size page, FloatingWord word, double fontSize) {
  final reach = _reach(word.text, fontSize);
  return Offset(
    reach.width / 2 + word.spot.dx * (page.width - reach.width).clamp(0.0, double.infinity),
    reach.height / 2 + word.spot.dy * (page.height - reach.height).clamp(0.0, double.infinity),
  );
}

/// How strongly [word] is drawn: fully, or at [quietStrength] if at its largest it reaches into
/// [quietArea], the part of the page that has text to be read.
double wordStrength(Size page, FloatingWord word, double fontSize, Rect? quietArea) {
  if (quietArea == null) return 1;
  final reach = _reach(word.text, fontSize);
  final room = Rect.fromCenter(center: wordCentre(page, word, fontSize), width: reach.width, height: reach.height);
  return room.overlaps(quietArea) ? quietStrength : 1;
}

/// A word that will float: when in its scene, 0 to 1, it is typed, and which word of the loop
/// it is, which decides where it goes and what it looks like.
class _Launch {
  const _Launch(this.text, this.typedAt, this.index);

  final String text;
  final double typedAt;
  final int index;
}

/// For each scene, the names in its code: Scaffold, ChatHeader and so on.
final List<List<_Launch>> _launches = () {
  var index = 0;
  final scenes = <List<_Launch>>[];
  for (final snippet in codeSnippets) {
    var end = 0; // how many characters of the snippet there are up to the end of this piece
    final launches = <_Launch>[];
    for (final token in highlight(snippet)) {
      end += token.text.length;
      if (token.kind == CodeKind.type) launches.add(_Launch(token.text, typedAtLocal(end, snippet.length), index++));
    }
    scenes.add(launches);
  }
  return scenes;
}();

/// The words floating at [time], oldest first.
List<FloatingWord> floatingWordsAt(SceneTime time) {
  final words = <FloatingWord>[];
  for (final launch in _launches[time.scene]) {
    final age = (time.local - launch.typedAt) * sceneSeconds;
    if (age < 0 || age >= floatSeconds) continue;
    words.add(FloatingWord(
      text: launch.text,
      spot: wordSpot(launch.index),
      progress: age / floatSeconds,
      color: wordColor(launch.index),
      bold: wordIsBold(launch.index),
    ));
  }
  return words;
}

/// The names in the typed code, zooming all over the page: as each one is typed it also appears
/// somewhere else, in one of a few colours and sometimes bold, grows large, and fades away.
///
/// Fills the space it is given. Needs an [IntroScene] above it.
class FloatingWords extends StatefulWidget {
  const FloatingWords({super.key, required this.style, this.opacity = 0.3, this.quietArea});

  /// The font, and the size a word starts at.
  final TextStyle style;

  /// How visible a word is at its most visible.
  final double opacity;

  /// Where the page has text to be read. Words that reach into it are much fainter.
  final Rect? quietArea;

  @override
  State<FloatingWords> createState() => _FloatingWordsState();
}

class _FloatingWordsState extends State<FloatingWords> {
  Animation<double>? _loop;
  List<FloatingWord> _words = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final loop = IntroScene.maybeOf(context);
    if (loop == _loop) return;
    _loop?.removeListener(_onTick);
    _loop = loop?..addListener(_onTick);
    _read();
  }

  @override
  void dispose() {
    _loop?.removeListener(_onTick);
    super.dispose();
  }

  void _onTick() {
    if (_read()) setState(() {});
  }

  /// Takes the loop's current moment. True when it changes what is on show: always, while there
  /// are words, since they never stop growing.
  bool _read() {
    final words = floatingWordsAt(SceneTime.fromLoop(_loop?.value ?? 0));
    final changed = words.isNotEmpty || _words.isNotEmpty;
    _words = words;
    return changed;
  }

  @override
  Widget build(BuildContext context) {
    if (_words.isEmpty) return const SizedBox.expand();
    final fontSize = widget.style.fontSize ?? 14;
    return LayoutBuilder(builder: (context, constraints) {
      return Stack(
        children: [
          for (final word in _words)
            Positioned(
              key: ValueKey(word.spot),
              left: wordCentre(constraints.biggest, word, fontSize).dx,
              top: wordCentre(constraints.biggest, word, fontSize).dy,
              // Centred on its spot, so that it grows in place.
              child: FractionalTranslation(
                translation: const Offset(-0.5, -0.5),
                child: Transform.scale(
                  scale: word.scale,
                  child: Text(
                    word.text,
                    style: widget.style.copyWith(
                      color: word.color.withValues(alpha: widget.opacity * word.opacity * wordStrength(constraints.biggest, word, fontSize, widget.quietArea)),
                      fontWeight: word.bold ? FontWeight.w700 : null,
                    ),
                    softWrap: false,
                    textScaler: TextScaler.noScaling,
                  ),
                ),
              ),
            ),
        ],
      );
    });
  }
}
