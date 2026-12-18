// A reader for the slice of ICU MessageFormat that gen-l10n accepts: plain
// text, `{name}` arguments and `{name, plural|select, case{message} ...}` with
// nested messages. FlatPlan's l10n.yaml keeps gen-l10n's default
// `use-escaping: false`, so an apostrophe is plain text, never a quote.
//
// Plain Dart: no Flutter import, so the check script runs under `dart run`.

/// One piece of a parsed message.
sealed class IcuNode {
  const IcuNode();
}

/// Text outside any braces.
class IcuText extends IcuNode {
  const IcuText(this.text);
  final String text;
}

/// A `{name}` argument, or `{name, number}` and similar without cases.
class IcuArgument extends IcuNode {
  const IcuArgument(this.name);
  final String name;
}

/// A `{name, plural|select, key{message} ...}` choice.
class IcuChoice extends IcuNode {
  const IcuChoice(this.name, this.type, this.cases);
  final String name;

  /// `plural`, `select`, or whatever else stood in the type slot.
  final String type;

  /// The case keys (`one`, `few`, `=0`, `gitlab`, `other`) in source order,
  /// each with its message.
  final List<(String, List<IcuNode>)> cases;

  bool get isPlural => type == 'plural';
}

/// Parses [message]; throws [FormatException] when its braces do not form
/// a message gen-l10n could read.
List<IcuNode> parseIcu(String message) {
  final reader = _Reader(message);
  final nodes = reader.message(topLevel: true);
  return nodes;
}

/// Every argument name in [icuMessage], including plural and select selectors
/// and arguments nested inside their cases.
Set<String> placeholdersOf(String icuMessage) =>
    placeholdersIn(parseIcu(icuMessage));

/// Every argument name in already parsed [nodes], nested ones included.
Set<String> placeholdersIn(List<IcuNode> nodes) {
  final names = <String>{};
  void walk(List<IcuNode> nodes) {
    for (final node in nodes) {
      switch (node) {
        case IcuText():
          break;
        case IcuArgument(:final name):
          names.add(name);
        case IcuChoice(:final name, :final cases):
          names.add(name);
          for (final (_, message) in cases) {
            walk(message);
          }
      }
    }
  }

  walk(nodes);
  return names;
}

/// Every plural choice in [icuMessage], nested ones included, in source order.
List<IcuChoice> pluralsOf(String icuMessage) =>
    _choicesOf(icuMessage, (choice) => choice.isPlural);

/// Every select choice in [icuMessage], nested ones included, in source order.
List<IcuChoice> selectsOf(String icuMessage) =>
    _choicesOf(icuMessage, (choice) => choice.type == 'select');

List<IcuChoice> _choicesOf(String icuMessage, bool Function(IcuChoice) keep) {
  final choices = <IcuChoice>[];
  void walk(List<IcuNode> nodes) {
    for (final node in nodes) {
      if (node is IcuChoice) {
        if (keep(node)) choices.add(node);
        for (final (_, message) in node.cases) {
          walk(message);
        }
      }
    }
  }

  walk(parseIcu(icuMessage));
  return choices;
}

/// The plural categories present in [icuMessage], by selector. Plurals that
/// share a selector (the same `{count, plural, …}` written in two branches of
/// a select, say) are merged into one set. Explicit values keep their `=N`
/// form (`=0`), so they never pass for a category.
Map<String, Set<String>> pluralCategoriesOf(String icuMessage) =>
    _casesBySelector(pluralsOf(icuMessage));

/// The case keys of every select in [icuMessage], by selector; selects that
/// share a selector are merged, as in [pluralCategoriesOf].
Map<String, Set<String>> selectCasesOf(String icuMessage) =>
    _casesBySelector(selectsOf(icuMessage));

Map<String, Set<String>> _casesBySelector(List<IcuChoice> choices) {
  final cases = <String, Set<String>>{};
  for (final choice in choices) {
    cases
        .putIfAbsent(choice.name, () => <String>{})
        .addAll(choice.cases.map((c) => c.$1));
  }
  return cases;
}

class _Reader {
  _Reader(this.source);

  final String source;
  int pos = 0;

  static final _name = RegExp(r'[A-Za-z0-9_]');
  static final _caseKey = RegExp(r'[A-Za-z0-9_=]');

  bool get atEnd => pos >= source.length;
  String get current => source[pos];

  Never fail(String what) => throw FormatException(what, source, pos);

  /// Text and arguments up to a `}` that closes an enclosing case (left
  /// unread), or the end of the source at the top level.
  List<IcuNode> message({required bool topLevel}) {
    final nodes = <IcuNode>[];
    final text = StringBuffer();
    void flush() {
      if (text.isNotEmpty) {
        nodes.add(IcuText(text.toString()));
        text.clear();
      }
    }

    while (!atEnd) {
      final char = current;
      if (char == '{') {
        flush();
        nodes.add(argument());
      } else if (char == '}') {
        if (topLevel) fail('Unmatched "}"');
        break;
      } else {
        text.write(char);
        pos++;
      }
    }
    if (atEnd && !topLevel) fail('Unclosed case message');
    flush();
    return nodes;
  }

  /// `{name}`, `{name, type}` or `{name, type, cases}`, starting at `{`.
  IcuNode argument() {
    pos++; // {
    skipSpace();
    final name = word(_name, 'argument name');
    skipSpace();
    if (atEnd) fail('Unclosed argument "$name"');
    if (current == '}') {
      pos++;
      return IcuArgument(name);
    }
    expect(',');
    skipSpace();
    final type = word(_name, 'argument type');
    skipSpace();
    if (atEnd) fail('Unclosed argument "$name"');
    if (current == '}') {
      pos++;
      return IcuArgument(name);
    }
    expect(',');
    final cases = <(String, List<IcuNode>)>[];
    while (true) {
      skipSpace();
      if (atEnd) fail('Unclosed $type "$name"');
      if (current == '}') {
        pos++;
        break;
      }
      final key = word(_caseKey, 'case key');
      skipSpace();
      expect('{');
      final body = message(topLevel: false);
      expect('}');
      cases.add((key, body));
    }
    if (cases.isEmpty) fail('$type "$name" has no cases');
    return IcuChoice(name, type, cases);
  }

  String word(RegExp allowed, String what) {
    final start = pos;
    while (!atEnd && allowed.hasMatch(current)) {
      pos++;
    }
    if (pos == start) fail('Expected $what');
    return source.substring(start, pos);
  }

  void expect(String char) {
    if (atEnd || current != char) fail('Expected "$char"');
    pos++;
  }

  void skipSpace() {
    while (!atEnd && current.trim().isEmpty) {
      pos++;
    }
  }
}
