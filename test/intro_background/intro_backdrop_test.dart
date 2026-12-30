import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_portfolio/view/intro/components/background/code_snippets.dart';
import 'package:flutter_portfolio/view/intro/components/background/code_typer.dart';
import 'package:flutter_portfolio/view/intro/components/background/floating_words.dart';
import 'package:flutter_portfolio/view/intro/components/background/intro_backdrop.dart';
import 'package:flutter_portfolio/view/intro/components/background/intro_scene.dart';
import 'package:flutter_portfolio/view/intro/components/background/phone_showcase.dart';
import 'package:flutter_portfolio/view/intro/components/background/scene_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

/// The typed code's own text widget. The words that zoom are text widgets of their own inside it.
RichText codeOf(WidgetTester tester) => tester.widget<RichText>(find.descendant(of: find.byType(CodeTyper), matching: find.byType(RichText)).first);

/// The code on show, without the cursor that always follows it.
String typedText(WidgetTester tester) {
  final buffer = StringBuffer();
  codeOf(tester).text.visitChildren((span) {
    if (span is TextSpan) buffer.write(span.text ?? '');
    if (span is WidgetSpan) buffer.write((span.child as ZoomWord).text);
    return true;
  });
  final text = buffer.toString();
  return text.substring(0, text.length - 1);
}

Finder zoomWord(String word) => find.byWidgetPredicate((w) => w is ZoomWord && w.text == word);

/// How many times its normal size [word] is drawn at right now. Null when it is plain text.
double? zoomOf(WidgetTester tester, String word) {
  if (zoomWord(word).evaluate().isEmpty) return null;
  return tester.widget<Transform>(find.descendant(of: zoomWord(word), matching: find.byType(Transform))).transform.getMaxScaleOnAxis();
}

/// How long after the loop starts the last letter of [word] in the first snippet is typed.
Duration typedMoment(String word) {
  final end = codeSnippets[0].indexOf(word) + word.length;
  return Duration(microseconds: (typedAtLocal(end, codeSnippets[0].length) * sceneSeconds * 1e6).round());
}

final Duration zoomRise = Duration(milliseconds: (wordZoomRise * 1000).round());

/// Shows the backdrop filling a window of [size].
Future<void> pumpBackdrop(WidgetTester tester, Size size, {double textScale = 1}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
    home: const IntroScene(child: IntroBackdrop(codeFont: TextStyle())),
  ));
}

void main() {
  testWidgets('types the snippet of the current scene', (tester) async {
    await pumpBackdrop(tester, const Size(1300, 650));
    expect(typedText(tester), isEmpty);

    await tester.pump(const Duration(milliseconds: 1500));
    final half = typedText(tester);
    expect(half, isNotEmpty);
    expect(codeSnippets[0].startsWith(half), isTrue);
    expect(half.length, lessThan(codeSnippets[0].length));

    await tester.pump(const Duration(milliseconds: 2100)); // 3.6 s: typing is over
    expect(typedText(tester), codeSnippets[0]);

    await tester.pump(const Duration(milliseconds: 3900)); // 7.5 s: second scene
    expect(codeSnippets[1].startsWith(typedText(tester)), isTrue);
    expect(typedText(tester), isNotEmpty);
  });

  testWidgets('code that reaches the headline is faint', (tester) async {
    await pumpBackdrop(tester, const Size(1300, 650));
    await tester.pump(const Duration(milliseconds: 3600)); // the whole snippet is typed

    // The alpha each line of code is drawn with.
    final alphas = <double>[];
    final text = codeOf(tester).text;
    var startOfLine = true;
    text.visitChildren((span) {
      if (span is TextSpan && span.text == '\n') {
        startOfLine = true;
      } else if (span is TextSpan && span.text != null && startOfLine && span.style?.color != null) {
        alphas.add(span.style!.color!.a);
        startOfLine = false;
      }
      return true;
    });
    expect(alphas, hasLength(codeSnippets[0].split('\n').length));

    // Lines are 20 apart and start 19.5 down. The headline starts about 150 above the middle
    // of the page, at 175, just above where the ninth line starts.
    expect(alphas.sublist(8).toSet(), {closeTo(alphas.first * 0.3, 1e-6)});
    expect(alphas.sublist(0, 5).toSet(), {alphas.first});
  });

  testWidgets('the code keeps its size when the browser enlarges text', (tester) async {
    // It is decoration. Grown by half it would spread over the headline, and the lines there
    // would no longer be the faint ones.
    await pumpBackdrop(tester, const Size(1300, 650), textScale: 1.5);
    expect(codeOf(tester).textScaler, TextScaler.noScaling);
  });

  testWidgets('a word zooms when it has just been typed, then goes back to its size', (tester) async {
    await pumpBackdrop(tester, const Size(1546, 1234));
    const lead = Duration(milliseconds: 30);
    await tester.pump(typedMoment('LoginScreen') - lead);
    expect(zoomOf(tester, 'LoginScreen'), isNull); // still being typed

    await tester.pump(lead + zoomRise);
    expect(zoomOf(tester, 'LoginScreen'), closeTo(wordZoomPeak, 0.02));
    final atPeak = tester.widget<Text>(find.descendant(of: zoomWord('LoginScreen'), matching: find.byType(Text))).style!.color!.a;

    await tester.pump(const Duration(milliseconds: 300));
    expect(zoomOf(tester, 'LoginScreen'), inExclusiveRange(1, wordZoomPeak));

    await tester.pump(const Duration(seconds: 1));
    expect(zoomOf(tester, 'LoginScreen'), 1);
    final atRest = tester.widget<Text>(find.descendant(of: zoomWord('LoginScreen'), matching: find.byType(Text))).style!.color!.a;

    // Zoomed it is also brighter than the code around it, which is drawn at 0.42.
    expect(atRest, closeTo(0.42, 1e-6));
    expect(atPeak, greaterThan(0.9));
  });

  testWidgets('a zooming word takes the room it takes as plain text', (tester) async {
    await pumpBackdrop(tester, const Size(1546, 1234));
    await tester.pump(const Duration(milliseconds: 3600)); // the whole snippet is typed
    expect(zoomOf(tester, 'PasswordField'), 1);
    expect(typedText(tester), codeSnippets[0]);

    // In the test font every character is as wide as the font is tall, 13. Lines are 20 apart.
    final lines = codeSnippets[0].split('\n');
    final longest = lines.map((l) => l.length).reduce((a, b) => a > b ? a : b);
    expect(lines.firstWhere((l) => l.length == longest), contains('PasswordField'));
    expect(tester.getSize(find.byWidget(codeOf(tester))), Size(longest * 13.0, lines.length * 20.0));

    // It is the eighth line's ninth character on.
    expect(lines[7].indexOf('PasswordField'), 8);
    expect(tester.getTopLeft(zoomWord('PasswordField')) - tester.getTopLeft(find.byWidget(codeOf(tester))), const Offset(8 * 13.0, 7 * 20.0));
  });

  testWidgets('the code around a word stays put when the word starts to zoom', (tester) async {
    await pumpBackdrop(tester, const Size(1546, 1234));
    RenderParagraph code() => tester.renderObject<RenderParagraph>(find.byWidget(codeOf(tester)));
    // Where 'class', at the start of the line LoginScreen is in, is drawn.
    Rect classBox() => code().getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: 5)).first.toRect();

    await tester.pump(typedMoment('LoginScreen') - const Duration(milliseconds: 30));
    expect(zoomOf(tester, 'LoginScreen'), isNull);
    final before = classBox();
    final heightBefore = code().size.height;

    await tester.pump(const Duration(milliseconds: 30) + zoomRise);
    expect(zoomOf(tester, 'LoginScreen'), greaterThan(1.5));
    expect(classBox(), before);
    expect(code().size.height, heightBefore);
  });

  testWidgets('code that reaches the headline does not zoom', (tester) async {
    // At this size the ninth line, with GradientButton, is where the headline starts. The eighth,
    // with PasswordField, is one of the lines that go from full strength to faint.
    await pumpBackdrop(tester, const Size(1300, 650));
    await tester.pump(typedMoment('PasswordField') + zoomRise);
    expect(zoomOf(tester, 'PasswordField'), inExclusiveRange(1.05, wordZoomPeak - 0.2));

    await tester.pump(typedMoment('GradientButton') - typedMoment('PasswordField'));
    expect(typedText(tester), contains('GradientButton'));
    expect(zoomOf(tester, 'GradientButton') ?? 1, 1);
  });

  testWidgets('a word typed in the code also zooms in place somewhere on the page, and fades away', (tester) async {
    await pumpBackdrop(tester, const Size(1546, 1234));
    Finder floating(String word) => find.descendant(of: find.byType(FloatingWords), matching: find.text(word));
    double alphaOf(String word) => tester.widget<Text>(floating(word)).style!.color!.a;

    await tester.pump(typedMoment('LoginScreen') - const Duration(milliseconds: 30));
    expect(floating('LoginScreen'), findsNothing);

    await tester.pump(const Duration(milliseconds: 30 + 500));
    final early = tester.getRect(floating('LoginScreen'));
    final earlyAlpha = alphaOf('LoginScreen');

    await tester.pump(const Duration(milliseconds: 900)); // 1.4 s after it was typed
    final late = tester.getRect(floating('LoginScreen'));
    expect(late.width, greaterThan(early.width * 1.3));
    expect((late.center - early.center).distance, lessThan(0.01));
    expect(late.width, greaterThan(tester.getSize(floating('LoginScreen')).width * 2.5)); // its own size, unzoomed
    expect(alphaOf('LoginScreen'), inExclusiveRange(0, earlyAlpha));

    await tester.pump(const Duration(milliseconds: 700));
    expect(floating('LoginScreen'), findsNothing);
  });

  testWidgets('a word floating behind the headline and description is much fainter than one in the open', (tester) async {
    await pumpBackdrop(tester, const Size(1546, 1234));
    double alphaOf(String word) => tester.widget<Text>(find.descendant(of: find.byType(FloatingWords), matching: find.text(word))).style!.color!.a;

    // LoginScreen floats in the lower right of the page, BuildContext to the left of the middle.
    await tester.pump(typedMoment('LoginScreen') + const Duration(milliseconds: 500)); // at its most visible
    final inTheOpen = alphaOf('LoginScreen');
    await tester.pump(typedMoment('BuildContext') - typedMoment('LoginScreen'));
    expect(alphaOf('BuildContext'), closeTo(inTheOpen * quietStrength, 1e-6));
  });

  testWidgets('the words floating together are of different colours, and some are bold', (tester) async {
    await pumpBackdrop(tester, const Size(1546, 1234));
    await tester.pump(typedMoment('Scaffold') + const Duration(milliseconds: 100));

    // The first five names of the code are all still on the page.
    final words = tester.widgetList<Text>(find.descendant(of: find.byType(FloatingWords), matching: find.byType(Text))).toList();
    expect(words.map((w) => w.data), ['LoginScreen', 'StatelessWidget', 'Widget', 'BuildContext', 'Scaffold']);
    expect(words.map((w) => w.style!.color!.withValues(alpha: 1)).toSet(), hasLength(5));
    expect([
      for (final w in words)
        if (w.style!.fontWeight == FontWeight.w700) w.data
    ], [
      'LoginScreen',
      'BuildContext'
    ]);
  });

  for (final size in const [Size(1546, 1234), Size(390, 844)]) {
    testWidgets('a floating word is easy to see, but no brighter than the code, at $size', (tester) async {
      await pumpBackdrop(tester, size);
      await tester.pump(typedMoment('LoginScreen') + const Duration(milliseconds: 500)); // at its most visible
      final word = tester.widget<Text>(find.descendant(of: find.byType(FloatingWords), matching: find.text('LoginScreen')));
      final code = tester.widget<CodeTyper>(find.byType(CodeTyper));
      expect(word.style!.color!.a, lessThan(code.opacity + 0.1));
      expect(word.style!.color!.a, greaterThan(0.15));
    });
  }

  testWidgets('mobile widths get the phone beside the picture', (tester) async {
    await pumpBackdrop(tester, const Size(400, 640));
    expect(find.byType(PhoneShowcase), findsOneWidget);
  });

  testWidgets('wider screens leave the phone to the home row', (tester) async {
    await pumpBackdrop(tester, const Size(701, 640));
    expect(find.byType(PhoneShowcase), findsNothing);
  });

  testWidgets('never takes a tap', (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: IntroScene(
        child: Stack(fit: StackFit.expand, children: [
          GestureDetector(onTap: () => taps++, behavior: HitTestBehavior.opaque),
          const IntroBackdrop(codeFont: TextStyle()),
        ]),
      ),
    ));
    await tester.pump(const Duration(seconds: 2));
    await tester.tapAt(const Offset(200, 60)); // on the typed code
    expect(taps, 1);
  });
}
