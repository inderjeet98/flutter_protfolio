import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'code_snippets.dart';
import 'intro_scene.dart';
import 'scene_timeline.dart';

/// Flutter code that types itself, one snippet per scene of the home background.
///
/// Needs an [IntroScene] above it.
class CodeTyper extends StatefulWidget {
  const CodeTyper({super.key, required this.style, this.opacity = 0.3, this.dimBelow});

  /// The font, size and line height. Colour comes from the kind of code.
  final TextStyle style;

  final double opacity;

  /// Lines further down than this are drawn much fainter, so that what the page puts over them
  /// stays easy to read. Measured from the top of this widget.
  final double? dimBelow;

  @override
  State<CodeTyper> createState() => _CodeTyperState();
}

class _CodeTyperState extends State<CodeTyper> {
  static final List<List<CodeToken>> _snippets = [for (final snippet in codeSnippets) highlight(snippet)];
  static const _fadeSteps = 24;
  static const _blinkSeconds = 0.45;

  Animation<double>? _loop;

  // What is on show. Only a change in these rebuilds the text: every frame while a snippet is
  // being typed, which is faster than one character a frame, and a few times a second otherwise.
  int _scene = 0;
  int _typedCount = 0;
  bool _typing = false;
  bool _cursorOn = true;
  int _fadeStep = _fadeSteps;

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

  /// Takes the loop's current moment. True when it changes what is on show.
  bool _read() {
    final time = SceneTime.fromLoop(_loop?.value ?? 0);
    final typedCount = (time.typed * codeSnippets[time.scene].length).floor();
    final cursorOn = time.isTyping || (time.position * sceneSeconds / _blinkSeconds).floor().isEven;
    final fadeStep = (time.codeOpacity * _fadeSteps).round();
    final changed = time.scene != _scene || typedCount != _typedCount || time.isTyping != _typing || cursorOn != _cursorOn || fadeStep != _fadeStep;
    _scene = time.scene;
    _typedCount = typedCount;
    _typing = time.isTyping;
    _cursorOn = cursorOn;
    _fadeStep = fadeStep;
    return changed;
  }

  @override
  Widget build(BuildContext context) {
    final fade = _fadeStep / _fadeSteps;
    // Lines are a whole number of pixels apart. The text engine rounds a line's height to one
    // anyway. Asked for one, it also puts a word that zooms, which is laid out on its own,
    // exactly where it would be as plain text; otherwise the two end up half a pixel apart.
    final fontSize = widget.style.fontSize ?? 14;
    final lineHeight = (fontSize * (widget.style.height ?? 1.2)).roundToDouble();
    final font = widget.style.copyWith(fontSize: fontSize, height: lineHeight / fontSize);
    final typingLine = '\n'.allMatches(codeSnippets[_scene].substring(0, _typedCount)).length;

    // How far into the faint part a line is: 0 above it, 1 in it. The three lines above it go
    // from one to the other, so there is no hard edge.
    double faintnessOf(int line) {
      final dimBelow = widget.dimBelow;
      if (dimBelow == null) return 0;
      return ((line * lineHeight - dimBelow) / (lineHeight * 3) + 1).clamp(0.0, 1.0);
    }

    double alphaOf(int line) {
      final alpha = widget.opacity * fade * (1 - 0.7 * faintnessOf(line));
      // The line being typed stands out, which is what makes the typing noticeable.
      return _typing && line == typingLine ? math.min(1, alpha * 1.7) : alpha;
    }

    var line = 0;
    var end = 0; // how many characters of the snippet there are up to the end of this piece
    final spans = <InlineSpan>[];
    for (final token in firstCharacters(_snippets[_scene], _typedCount)) {
      if (token.text == '\n') line++;
      end += token.text.length;
      final style = TextStyle(color: _colorOf(token.kind).withValues(alpha: alphaOf(line)));
      // Faint code is faint so that the page over it reads well, so it does not zoom either.
      final zoomStrength = token.zoom ? 1 - faintnessOf(line) : 0.0;
      if (zoomStrength > 0) {
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: ZoomWord(
            key: ValueKey(end),
            text: token.text,
            style: font.merge(style),
            scene: _scene,
            typedAt: typedAtLocal(end, codeSnippets[_scene].length),
            strength: zoomStrength,
          ),
        ));
      } else {
        spans.add(TextSpan(text: token.text, style: style));
      }
    }
    // The cursor is a no-break space with a background: a block, in whatever font is in use.
    final cursorAlpha = _cursorOn ? math.min(1.0, widget.opacity * 2.2) * fade : 0.0;
    spans.add(TextSpan(text: '\u00A0', style: TextStyle(backgroundColor: Colors.pinkAccent.withValues(alpha: cursorAlpha))));

    // Decoration, so it does not grow with the reader's text size: grown, it would spread over
    // the headline, and dimBelow would no longer match the lines.
    return Text.rich(TextSpan(children: spans), style: font, softWrap: false, textScaler: TextScaler.noScaling);
  }
}

/// A word of the code that zooms: it grows and brightens when it has just been typed, then
/// settles back. It always takes the room the word takes in its line at its normal size, so
/// nothing around it moves; zoomed, it is drawn over its neighbours.
///
/// Needs an [IntroScene] above it.
class ZoomWord extends StatefulWidget {
  const ZoomWord({super.key, required this.text, required this.style, required this.scene, required this.typedAt, this.strength = 1});

  final String text;

  /// The word's font, and its colour at its normal size.
  final TextStyle style;

  /// The scene whose code the word is in, and when in that scene, 0 to 1, its last letter is typed.
  final int scene;
  final double typedAt;

  /// 1 zooms all the way to [wordZoomPeak], less zooms less.
  final double strength;

  @override
  State<ZoomWord> createState() => _ZoomWordState();
}

class _ZoomWordState extends State<ZoomWord> {
  Animation<double>? _loop;

  // 0 at the normal size, [ZoomWord.strength] at the largest. Only a change in it rebuilds the word.
  double _amount = 0;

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
  void didUpdateWidget(ZoomWord oldWidget) {
    super.didUpdateWidget(oldWidget);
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

  /// Takes the loop's current moment. True when it changes how zoomed the word is.
  bool _read() {
    final time = SceneTime.fromLoop(_loop?.value ?? 0);
    final amount = time.scene == widget.scene ? zoomAmount((time.local - widget.typedAt) * sceneSeconds) * widget.strength : 0.0;
    final changed = amount != _amount;
    _amount = amount;
    return changed;
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.style.color ?? Colors.white;
    final brightest = math.min(1.0, color.a * 2.4);
    return Transform.scale(
      scale: 1 + (wordZoomPeak - 1) * _amount,
      child: Text(
        widget.text,
        style: widget.style.copyWith(color: color.withValues(alpha: color.a + (brightest - color.a) * _amount)),
        softWrap: false,
        textScaler: TextScaler.noScaling,
      ),
    );
  }
}

Color _colorOf(CodeKind kind) {
  return switch (kind) {
    CodeKind.keyword => Colors.pinkAccent,
    CodeKind.type => const Color(0xFF64B5F6),
    CodeKind.string => Colors.amber,
    CodeKind.comment => const Color(0xFF7C86A8),
    CodeKind.plain => const Color(0xFFB0B8D0),
  };
}
