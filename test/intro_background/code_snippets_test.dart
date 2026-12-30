import 'package:flutter_portfolio/view/intro/components/background/code_snippets.dart';
import 'package:flutter_portfolio/view/intro/components/background/scene_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

  test('the words that zoom are the names of the parts of each screen', () {
    List<String> zoomWords(String source) => [
          for (final t in highlight(source))
            if (t.zoom) t.text
        ];
    expect(zoomWords(codeSnippets[0]), ['LoginScreen', 'AppLogo', 'EmailField', 'PasswordField', 'GradientButton']);
    expect(zoomWords(codeSnippets[1]), ['ChatScreen', 'ChatHeader', 'MessageBubble', 'MessageInput']);
    for (final s in codeSnippets) {
      // Some of the words, not most of them, and never the ones every screen has.
      expect(zoomWords(s).length, inInclusiveRange(4, 6));
      expect(zoomWords(s).toSet().intersection({'StatelessWidget', 'Widget', 'BuildContext', 'Scaffold', 'Column', 'Row', 'ListView', 'GridView', 'Text'}), isEmpty);
    }
  });

  test('a word that is still being typed does not zoom', () {
    final tokens = highlight('class LoginScreen extends');
    expect(firstCharacters(tokens, 12).last.text, 'LoginS');
    expect(firstCharacters(tokens, 12).last.zoom, isFalse);
    expect(firstCharacters(tokens, 17).last.zoom, isTrue);
  });
}
