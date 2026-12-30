/// The code that types itself behind the home screen, and how it is coloured.
library;

enum CodeKind { plain, keyword, type, string, comment }

class CodeToken {
  const CodeToken(this.text, this.kind, {this.zoom = false});

  final String text;
  final CodeKind kind;

  /// Whether this word zooms when it is typed: the whole name of a part of the screen.
  final bool zoom;
}

/// One per scene, in the order the phone shows the screens: login, chat, dashboard, shop, profile.
/// Each one builds what the drawn screen of the same scene shows.
const List<String> codeSnippets = [
  '''
class LoginScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        const AppLogo(),
        EmailField(controller: email),
        PasswordField(controller: password),
        GradientButton(
          label: 'Sign in',
          onTap: auth.signIn,
        ),
      ]),
    );
  }
}''',
  '''
class ChatScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ChatHeader(user: friend),
      body: ListView.builder(
        reverse: true,
        itemCount: messages.length,
        itemBuilder: (context, i) =>
            MessageBubble(messages[i]),
      ),
      bottomSheet: const MessageInput(),
    );
  }
}''',
  '''
class DashboardScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(children: [
      const Greeting(),
      WeeklyChart(data: stats.week),
      Row(children: [
        StatTile('Tasks', stats.tasks),
        StatTile('Done', stats.done),
      ]),
      for (final item in recent)
        ActivityRow(item),
    ]);
  }
}''',
  '''
class ShopScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SearchBar(),
      body: GridView.count(
        crossAxisCount: 2,
        children: [
          for (final p in products)
            ProductCard(product: p),
        ],
      ),
      bottomNavigationBar: const ShopTabs(),
    );
  }
}''',
  '''
class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Avatar(url: user.photo, radius: 44),
      Text(user.name, style: titleStyle),
      StatsRow(
        posts: user.posts,
        followers: user.followers,
      ),
      // Settings switches
      for (final s in settings)
        SettingTile(setting: s),
    ]);
  }
}''',
];

const _keywords = {'class', 'extends', 'const', 'final', 'return', 'void', 'for', 'in', 'if', 'else', 'this', 'true', 'false', 'null'};

// The names every screen has. The other names are the parts of one screen, and those zoom.
const _everydayTypes = {'StatelessWidget', 'Widget', 'BuildContext', 'Scaffold', 'Column', 'Row', 'ListView', 'GridView', 'Text'};

// A comment, a string, a word, or failing those any single character.
final _token = RegExp(r"(//[^\n]*)|('[^'\n]*')|(@?[A-Za-z_]\w*)|[\s\S]");

/// Splits [source] into coloured pieces. Joined back together they are [source] exactly, and a
/// line break is always a piece of its own.
List<CodeToken> highlight(String source) {
  final tokens = <CodeToken>[];
  for (final match in _token.allMatches(source)) {
    final text = match[0]!;
    final CodeKind kind;
    if (match[1] != null) {
      kind = CodeKind.comment;
    } else if (match[2] != null) {
      kind = CodeKind.string;
    } else if (match[3] != null && (_keywords.contains(text) || text.startsWith('@'))) {
      kind = CodeKind.keyword;
    } else if (match[3] != null && text[0] != text[0].toLowerCase()) {
      kind = CodeKind.type;
    } else {
      kind = CodeKind.plain;
    }
    final last = tokens.isEmpty ? null : tokens.last;
    if (kind == CodeKind.plain && text != '\n' && last != null && last.kind == CodeKind.plain && last.text != '\n') {
      tokens[tokens.length - 1] = CodeToken(last.text + text, CodeKind.plain);
    } else {
      tokens.add(CodeToken(text, kind, zoom: kind == CodeKind.type && !_everydayTypes.contains(text)));
    }
  }
  return tokens;
}

/// [tokens] cut off after [count] characters. A word that is cut does not zoom.
List<CodeToken> firstCharacters(List<CodeToken> tokens, int count) {
  final result = <CodeToken>[];
  var left = count;
  for (final token in tokens) {
    if (left <= 0) break;
    if (token.text.length <= left) {
      result.add(token);
    } else {
      result.add(CodeToken(token.text.substring(0, left), token.kind));
    }
    left -= token.text.length;
  }
  return result;
}
