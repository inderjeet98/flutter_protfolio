# Home Background Animation Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Behind the home screen, faint Flutter code types itself and a phone outline changes screens; each old screen lifts out of the phone, floats away and fades.

**Architecture:** One repeating `AnimationController` (the "loop") lives in `IntroScene` and is handed down through an inherited widget. Pure functions in `scene_timeline.dart` turn the loop value into "what is typed, which screen is in the phone, which cards are floating". Two views read it: `CodeTyper` (a `Text.rich`) behind the page, and `PhoneShowcase` (a `CustomPainter`) laid out in the free space of the home row.

**Tech Stack:** Flutter 3.47 (web), `CustomPainter`, `google_fonts` (already a dependency) for JetBrains Mono, `flutter_test`.

**Spec:** `docs/superpowers/specs/2026-12-30-home-background-animation-design.md`

## Global Constraints

- Home screen only. No other page changes.
- No new packages and no new asset files.
- The background never takes clicks: everything it adds sits under `IgnorePointer` and `ExcludeSemantics`.
- The headline, buttons and bird card stay exactly where they are today.
- No "overflowed by N pixels" at any width from 360 to 1920.
- Colours come from the site: pink `Colors.pinkAccent`, blue `Colors.blue`, amber `Colors.amber`, background `bgColor`.
- Use `Color.withValues(alpha:)`, not the deprecated `withOpacity`.
- Commits: none. The owner commits this repository by hand; leave the work in the working tree.
- All new code goes in `lib/view/intro/components/background/`; all new tests in `test/intro_background/`.

## Review Focus

1. Window 1080–1150 px wide, where the free space beside the headline is only 80–110 px: the phone shrinks to fit or disappears, and never covers the headline. → Task 3 (`phoneRectIn`).
2. Very short window (page under 400 px high): no exception, phone no taller than 46% of the page. → Task 3 and Task 5.
3. Device asks for reduced motion: one still frame, no ticker running. → Task 2.
4. Download Resume, the menu button and the LinkedIn icon still receive taps with the background in place. → Task 5.
5. Leaving the home screen and coming back: the loop is disposed with the page and starts again. → Task 5.

---

### Task 1: Timeline and code snippets (pure Dart)

**Files:**
- Create: `lib/view/intro/components/background/scene_timeline.dart`
- Create: `lib/view/intro/components/background/code_snippets.dart`
- Test: `test/intro_background/scene_timeline_test.dart`, `test/intro_background/code_snippets_test.dart`

**Interfaces — produces:**

```dart
// scene_timeline.dart — all fractions are of one scene
const int sceneCount = 5;
const double sceneSeconds = 6;
const double typeStart = 0.04;     // code starts typing
const double typeEnd = 0.58;       // code complete: the phone swaps screens
const double swapEnd = 0.74;       // new screen settled in the phone
const double codeFadeStart = 0.92; // code fades out until the scene ends
const double cardLife = 1.15;      // scenes a floating card lives
const double stillPosition = 0.8;  // frame shown when motion is reduced

class FloatingCard { final int screen; final double progress; /* 0..1 */ final int order; /* scene it left in */ }

class SceneTime {
  const SceneTime(this.position);            // 0 <= position < sceneCount
  factory SceneTime.fromLoop(double value);  // loop value 0..1, wraps
  final double position;
  int get scene;            // position.floor()
  double get local;         // fraction of the current scene
  double get typed;         // 0..1 of the current snippet
  bool get isTyping;        // 0 < typed < 1
  double get codeOpacity;   // 1, then 1→0 over codeFadeStart..1
  int get screenInPhone;    // scene once local >= typeEnd, else the previous scene (wrapping)
  double get arrival;       // 0→1 over typeEnd..swapEnd, otherwise 1
  List<FloatingCard> get floatingCards; // oldest first
}

// code_snippets.dart
enum CodeKind { plain, keyword, type, string, comment }
class CodeToken { const CodeToken(this.text, this.kind); final String text; final CodeKind kind; }
const List<String> codeSnippets;                                   // one per scene: Login, Chat, Dashboard, Shop, Profile
List<CodeToken> highlight(String source);                          // lossless; every '\n' is its own plain token
List<CodeToken> firstCharacters(List<CodeToken> tokens, int count); // tokens cut off after [count] characters
```

A card leaves the phone at `j + typeEnd` for every scene `j` and shows screen `j - 1`. Its age is `(position - j - typeEnd) mod sceneCount`; it exists while `age < cardLife`.

Highlight rules: `//` to end of line is a comment; `'…'` is a string; a word is a keyword if it is one of `class extends const final return void for in if else this true false null` or starts with `@`; a word starting with a capital is a type; everything else is plain.

Snippets: 13–16 lines each, no line longer than 48 characters, each declares `class <Name>Screen extends StatelessWidget` and builds the widgets the matching drawn screen shows.

- [ ] **Step 1: Write the failing tests**

```dart
// scene_timeline_test.dart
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
  expect(const SceneTime(2.58).arrival, 0);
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
  expect(cards.last.progress, 0);
  expect(cards.first.progress, closeTo(1 / 1.15, 1e-9));
  expect(const SceneTime(2.9).floatingCards.single.screen, 1);
  expect(const SceneTime(0.1).floatingCards.single.screen, 3); // wraps round the loop
});
test('never more than two cards, progress always in 0..1', () {
  for (var p = 0.0; p < sceneCount; p += 0.01) {
    final cards = SceneTime(p).floatingCards;
    expect(cards.length, lessThanOrEqualTo(2));
    for (final c in cards) expect(c.progress, inInclusiveRange(0, 1));
  }
});

// code_snippets_test.dart
test('one snippet per scene, short enough to sit behind the page', () {
  expect(codeSnippets, hasLength(sceneCount));
  for (final s in codeSnippets) {
    final lines = s.split('\n');
    expect(lines.length, inInclusiveRange(13, 16));
    expect(lines.every((l) => l.length <= 48), isTrue);
    expect(s, matches(RegExp(r'^class \w+Screen extends StatelessWidget')));
  }
});
test('highlighting loses nothing and keeps newlines apart', () {
  for (final s in codeSnippets) {
    final tokens = highlight(s);
    expect(tokens.map((t) => t.text).join(), s);
    expect(tokens.every((t) => t.text == '\n' || !t.text.contains('\n')), isTrue);
  }
});
test('kinds', () {
  final kinds = {for (final t in highlight("@override return const Text('Hi'); // note")) t.text: t.kind};
  expect(kinds['@override'], CodeKind.keyword);
  expect(kinds['return'], CodeKind.keyword);
  expect(kinds['Text'], CodeKind.type);
  expect(kinds["'Hi'"], CodeKind.string);
  expect(kinds['// note'], CodeKind.comment);
});
test('firstCharacters cuts in the middle of a token', () {
  final tokens = highlight('return const');
  expect(firstCharacters(tokens, 9).map((t) => t.text).join(), 'return co');
  expect(firstCharacters(tokens, 0), isEmpty);
  expect(firstCharacters(tokens, 99).map((t) => t.text).join(), 'return const');
});
```

- [ ] **Step 2:** Run `flutter test test/intro_background` — expect compile failure (files missing).
- [ ] **Step 3:** Implement both files to the interfaces above.
- [ ] **Step 4:** Run `flutter test test/intro_background` — expect all pass.

### Task 2: The loop (`IntroScene`)

**Files:**
- Create: `lib/view/intro/components/background/intro_scene.dart`
- Test: `test/intro_background/intro_scene_test.dart`

**Interfaces — produces:**

```dart
class IntroScene extends StatefulWidget {
  const IntroScene({super.key, required this.child});
  /// The loop, 0..1 over sceneCount * sceneSeconds. Null when there is no IntroScene above.
  static Animation<double>? maybeOf(BuildContext context);
}
```

Repeats forever. When `MediaQuery.disableAnimationsOf(context)` is true it stops at `stillPosition / sceneCount`; when that turns false again it repeats from there.

- [ ] **Step 1: Write the failing tests**

```dart
testWidgets('runs one scene every sceneSeconds', (tester) async {
  late Animation<double> loop;
  await tester.pumpWidget(IntroScene(child: Builder(builder: (c) { loop = IntroScene.maybeOf(c)!; return const SizedBox(); })));
  await tester.pump(const Duration(seconds: 3));
  expect(SceneTime.fromLoop(loop.value).position, closeTo(0.5, 0.01));
});
testWidgets('reduced motion shows one still frame', (tester) async {
  late Animation<double> loop;
  await tester.pumpWidget(MediaQuery(
    data: const MediaQueryData(disableAnimations: true),
    child: IntroScene(child: Builder(builder: (c) { loop = IntroScene.maybeOf(c)!; return const SizedBox(); })),
  ));
  await tester.pump(const Duration(seconds: 3));
  expect(SceneTime.fromLoop(loop.value).position, closeTo(stillPosition, 1e-9));
  expect(tester.binding.transientCallbackCount, 0);
});
testWidgets('no scene above means null', (tester) async {
  Animation<double>? loop;
  await tester.pumpWidget(Builder(builder: (c) { loop = IntroScene.maybeOf(c); return const SizedBox(); }));
  expect(loop, isNull);
});
```

- [ ] **Step 2:** Run — expect compile failure. **Step 3:** Implement. **Step 4:** Run — expect pass.

### Task 3: The phone (`PhoneShowcase`) and its drawn screens

**Files:**
- Create: `lib/view/intro/components/background/mock_screens.dart`
- Create: `lib/view/intro/components/background/phone_showcase.dart`
- Test: `test/intro_background/phone_showcase_test.dart`

**Interfaces — consumes:** `SceneTime`, `IntroScene.maybeOf`. **Produces:**

```dart
// mock_screens.dart
const Size mockScreenSize = Size(90, 195);
/// Draws app screen [index] (0 login, 1 chat, 2 dashboard, 3 shop, 4 profile) at Offset.zero & mockScreenSize.
void paintMockScreen(Canvas canvas, int index);

// phone_showcase.dart
/// The phone inside a box of [size], centred; null when the box is under 76 wide.
/// Width = size.width * 0.62, kept within 70..190 and at most size.height * 0.22. Height = width * 2.05.
Rect? phoneRectIn(Size size);

class PhoneShowcase extends StatelessWidget {
  const PhoneShowcase({super.key, this.opacity = 1, this.drift = const Offset(1.05, -1.15)});
  final double opacity; // the mobile corner phone is dimmer
  final Offset drift;   // where a floating card ends, in phone widths from the phone's centre
}
```

`PhoneShowcase` fills the box it is given, paints nothing without an `IntroScene`, and never takes pointer events. Drawing is done in a 100 × 205 design space scaled to `phoneRectIn`, so all `Paint`s and gradient shaders are created once.

What it paints, back to front: phone body with a pink→blue outline and glow (the glow brightens while `arrival` is between 0 and 1); the screen `screenInPhone`, sliding up from 18% lower as `arrival` goes 0→1; then each `FloatingCard`: it starts exactly over the phone's screen, pops to 1.1× in its first 10%, then eases along `drift` (odd `order`: 60% of the x and 120% of the y), tilting up to 0.2 rad (odd `order`: −0.12), shrinking to 78%, and fading to nothing from 35% of its life.

- [ ] **Step 1: Write the failing tests**

```dart
test('the phone fits its box or is left out', () {
  expect(phoneRectIn(const Size(60, 600)), isNull);
  expect(phoneRectIn(const Size(81, 600))!.width, 70);
  final big = phoneRectIn(const Size(440, 830))!;
  expect(big.width, 190);
  expect(big.height, closeTo(389.5, 1e-9));
  expect(big.center, const Offset(220, 415));
  expect(phoneRectIn(const Size(300, 300))!.width, closeTo(78, 1e-9)); // short window
  for (var w = 0.0; w <= 500; w += 1) {
    final r = phoneRectIn(Size(w, 700));
    expect(r == null || (r.width <= w && r.height <= 700 * 0.54), isTrue, reason: 'width $w');
  }
});
test('every drawn screen paints', () {
  final canvas = Canvas(PictureRecorder());
  for (var i = 0; i < sceneCount; i++) paintMockScreen(canvas, i);
});
testWidgets('paints through a whole loop without errors, and ignores taps', (tester) async {
  var taps = 0;
  await tester.pumpWidget(Directionality(
    textDirection: TextDirection.ltr,
    child: IntroScene(child: Stack(children: [
      Positioned.fill(child: GestureDetector(onTap: () => taps++, behavior: HitTestBehavior.opaque)),
      const Positioned.fill(child: PhoneShowcase()),
    ])),
  ));
  for (var i = 0; i < 62; i++) await tester.pump(const Duration(milliseconds: 500));
  expect(tester.takeException(), isNull);
  await tester.tapAt(const Offset(400, 300));
  expect(taps, 1);
});
testWidgets('paints nothing without a scene', (tester) async {
  await tester.pumpWidget(const PhoneShowcase());
  expect(find.byType(CustomPaint), findsNothing);
});
```

- [ ] **Step 2:** Run — expect compile failure. **Step 3:** Implement. **Step 4:** Run — expect pass.

### Task 4: The typed code (`CodeTyper`) and the backdrop

**Files:**
- Create: `lib/view/intro/components/background/code_typer.dart`
- Create: `lib/view/intro/components/background/intro_backdrop.dart`
- Test: `test/intro_background/intro_backdrop_test.dart`

**Interfaces — consumes:** everything above. **Produces:**

```dart
class CodeTyper extends StatefulWidget {
  const CodeTyper({super.key, required this.style, this.opacity = 0.3, this.dimBelow});
  final TextStyle style;   // font, size, line height
  final double opacity;
  final double? dimBelow;  // lines whose top is below this y are drawn at 30% of [opacity]; the three lines above it ease into that
}

class IntroBackdrop extends StatelessWidget {
  const IntroBackdrop({super.key, this.codeFont});
  final TextStyle? codeFont; // tests pass a plain style; the site uses GoogleFonts.jetBrainsMono()
}
```

`CodeTyper` shows the first `typed * length` characters of `codeSnippets[scene]`, coloured by kind (keyword pink, type light blue `0xFF64B5F6`, string amber, comment and plain grey-blue `0xFFB0B8D0`), followed by a pink block cursor (a no-break space with a background) that blinks when not typing. The line being typed is 1.7× brighter. It calls `setState` only when the visible text, cursor or opacity step changes. `softWrap: false`.

`IntroBackdrop` (uses `LayoutBuilder`; W, H are its box):
- W > 700: code at left `0.10 * W + 60`, top `max(14, 0.03 * H)`, font size 13 (12 under 1080), line height 1.5, opacity 0.42, `dimBelow` = `H / 2 - 150 - top`.
- W ≤ 700: code at left `0.06 * W`, top 12, font size 10.5, opacity 0.18, no `dimBelow`; plus a corner phone: `Positioned(right: -16, top: 0.06 * windowHeight + 100 - height / 2, width: 150, height: min(360, 0.55 * H))` (level with the picture) holding `PhoneShowcase(opacity: 0.6, drift: Offset(-0.45, 0.8))`.

- [ ] **Step 1: Write the failing tests**

```dart
String typedText(WidgetTester tester) => tester
    .widget<RichText>(find.descendant(of: find.byType(CodeTyper), matching: find.byType(RichText)))
    .text.toPlainText().replaceAll('▌', '');

Widget backdrop(Size size) => MaterialApp(home: Center(child: SizedBox.fromSize(
    size: size, child: const IntroScene(child: IntroBackdrop(codeFont: TextStyle())))));

testWidgets('types the snippet of the current scene', (tester) async {
  await tester.pumpWidget(backdrop(const Size(1300, 650)));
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
testWidgets('mobile widths get the corner phone, wider ones do not', (tester) async {
  await tester.pumpWidget(backdrop(const Size(400, 640)));
  expect(find.byType(PhoneShowcase), findsOneWidget);
  await tester.pumpWidget(backdrop(const Size(701, 640)));
  expect(find.byType(PhoneShowcase), findsNothing);
});
```

- [ ] **Step 2:** Run — expect compile failure. **Step 3:** Implement. **Step 4:** Run — expect pass.

### Task 5: Put it on the home screen

**Files:**
- Modify: `lib/view/intro/introduction.dart` — `Introduction` gains `this.codeFont`; its `Scaffold` body becomes `IntroScene(child: Stack(fit: StackFit.expand, children: [IntroBackdrop(codeFont: codeFont), Align(alignment: Alignment.topLeft, child: <the existing Row, unchanged>)]))` — aligned, not stretched, so mobile widths keep the page at the top.
- Modify: `lib/view/intro/components/intro_body.dart` — the trailing `Spacer(), [bird], Spacer()` becomes `Expanded(phone), [bird], [Spacer on desktop]`, where `phone` is `PhoneShowcase()` on desktop widths, `PhoneShowcase(drift: Offset(-0.25, -1.2))` on tablet widths (the page ends to the phone's right there) and an empty box at 700 and under. Flex totals stay the same, so the bird does not move.
- Test: `test/intro_background/home_screen_test.dart`

- [ ] **Step 1: Write the failing tests**

```dart
Future<void> pumpHome(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MaterialApp(
      home: Scaffold(drawer: Drawer(child: Text('drawer')), body: Introduction(codeFont: TextStyle()))));
  await tester.pump(const Duration(milliseconds: 300));
}

for (final size in const [Size(360, 640), Size(600, 800), Size(720, 900), Size(1024, 700), Size(1100, 700),
    Size(1300, 650), Size(1546, 1114), Size(1920, 950), Size(1300, 380)]) {
  testWidgets('home screen lays out and animates at $size', (tester) async {
    await pumpHome(tester, size);
    for (var i = 0; i < 16; i++) await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    expect(find.byType(CodeTyper), findsOneWidget);
    expect(find.byType(PhoneShowcase), findsOneWidget);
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
```

- [ ] **Step 2:** Run — expect failures (`codeFont` missing). **Step 3:** Make the two edits. **Step 4:** Run `flutter test` (whole suite) — expect all pass.
- [ ] **Step 5:** `flutter analyze lib/view/intro test` — expect no new issues.
- [ ] **Step 6:** Render the home screen to PNG at 1546×1114, 1300×650, 800×900 and 400×640, at 2 s, 4 s and 6.5 s into the loop, and look at each: code readable but faint, phone clear of the headline and the bird, cards fading, headline easy to read. Tune opacities and sizes if not.
- [ ] **Step 7:** `flutter build web` — expect success.
