// Finds string literals in app code that look like user-facing English, so a
// text that never reached app_en.arb fails the check instead of shipping
// untranslated. A heuristic: machine text that trips it goes into
// tool/l10n/allowlist.txt.
//
// Plain Dart: no Flutter import, so the check script runs under `dart run`.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// The folders under `lib/src` whose Dart files are scanned.
const scannedFolders = [
  'views',
  'components',
  'providers',
  'sync',
  'storage',
  'logic',
];

/// Files under [scannedFolders] that are left out on purpose: the AI stats
/// file is read by a model, not a person, and stays English.
const unscannedFiles = {'lib/src/logic/period_stats_markdown.dart'};

/// Where the allowlist lives, relative to the repository root.
const allowlistPath = 'tool/l10n/allowlist.txt';

/// A literal that looks like user-facing text.
class HardcodedHit {
  const HardcodedHit(this.file, this.line, this.literal);

  /// The file, relative to the repository root, with `/` separators.
  final String file;

  /// The 1-based line the literal starts on.
  final int line;

  /// The literal's source between its quotes, interpolations as written.
  final String literal;

  Map<String, Object> toJson() => {
    'file': file,
    'line': line,
    'literal': literal,
  };

  @override
  bool operator ==(Object other) =>
      other is HardcodedHit &&
      other.file == file &&
      other.line == line &&
      other.literal == literal;

  @override
  int get hashCode => Object.hash(file, line, literal);

  @override
  String toString() => '$file:$line: $literal';
}

/// Literals that are machine text, not UI: `path:literal` (the literal as a
/// report shows it) or `path:*` for a whole file, one per line, `#` comments.
class Allowlist {
  Allowlist._(this._literals, this._files);

  static final empty = Allowlist._(const {}, const {});

  factory Allowlist.parse(String text) {
    final literals = <String, Set<String>>{};
    final files = <String>{};
    final lines = const LineSplitter().convert(text);
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      final colon = line.indexOf(':');
      if (colon <= 0) {
        throw FormatException(
          'allowlist line ${i + 1} is not path:literal or path:*',
          line,
        );
      }
      final path = line.substring(0, colon).trim();
      final literal = line.substring(colon + 1).trim();
      if (literal == '*') {
        files.add(path);
      } else {
        literals.putIfAbsent(path, () => <String>{}).add(literal);
      }
    }
    return Allowlist._(literals, files);
  }

  final Map<String, Set<String>> _literals;
  final Set<String> _files;

  bool allows(String file, String literal) =>
      _files.contains(file) ||
      (_literals[file]?.contains(literal.trim()) ?? false);
}

/// The paths listed in a file such as `unmigrated.txt`: one per line, blank
/// lines and `#` comments skipped.
Set<String> parsePathList(String text) => {
  for (final line in const LineSplitter().convert(text))
    if (line.trim().isNotEmpty && !line.trim().startsWith('#')) line.trim(),
};

/// Whether a literal's text, interpolations removed, reads like UI text: it
/// holds a word of two or more letters and either a space or a leading
/// capital letter.
bool looksUserFacing(String text) =>
    _word.hasMatch(text) &&
    (text.contains(' ') || _leadingCapital.hasMatch(text));

final _word = RegExp(r'\p{L}{2,}', unicode: true);
final _leadingCapital = RegExp(r'^\p{Lu}', unicode: true);

/// The hits in one Dart [source], reported under [path].
///
/// Skipped: comments, `import` / `export` / `part` / `library` directives,
/// the arguments of an annotation (`@JsonKey(name: 'x')`) and of a `log(`
/// call, however many lines they span.
List<HardcodedHit> scanSource(
  String path,
  String source, {
  Allowlist? allowlist,
}) {
  final allowed = allowlist ?? Allowlist.empty;
  final lexer = _Lexer(source)..code(untilBrace: false);
  final literals = lexer.literals..sort((a, b) => a.offset.compareTo(b.offset));
  return [
    for (final literal in literals)
      if (!literal.skipped &&
          looksUserFacing(literal.text) &&
          !allowed.allows(path, literal.raw))
        HardcodedHit(path, lexer.lineOf(literal.offset), literal.raw),
  ];
}

/// Every hit under `lib/src/{views,components,providers,sync,storage,logic}`
/// of [repoRoot], generated files and [unscannedFiles] left out, allowlisted
/// literals removed. Sorted by file, then line.
List<HardcodedHit> scanHardcoded(Directory repoRoot) {
  final allowlistFile = File(p.join(repoRoot.path, allowlistPath));
  final allowlist = allowlistFile.existsSync()
      ? Allowlist.parse(allowlistFile.readAsStringSync())
      : Allowlist.empty;

  final files = <String, File>{};
  for (final folder in scannedFolders) {
    final dir = Directory(p.join(repoRoot.path, 'lib', 'src', folder));
    if (!dir.existsSync()) continue;
    for (final entity in dir.listSync(recursive: true)) {
      if (entity is! File) continue;
      final name = p.basename(entity.path);
      if (!name.endsWith('.dart') ||
          name.endsWith('.g.dart') ||
          name.endsWith('.freezed.dart')) {
        continue;
      }
      final relative = p
          .split(p.relative(entity.path, from: repoRoot.path))
          .join('/');
      if (unscannedFiles.contains(relative)) continue;
      files[relative] = entity;
    }
  }

  return [
    for (final path in files.keys.toList()..sort())
      ...scanSource(
        path,
        files[path]!.readAsStringSync(),
        allowlist: allowlist,
      ),
  ];
}

class _Literal {
  _Literal(this.offset, this.raw, this.text, this.skipped);

  final int offset;

  /// Source between the quotes.
  final String raw;

  /// The text with interpolations removed and escapes resolved roughly.
  final String text;

  /// Inside a directive, an annotation's or a `log(` call's arguments.
  final bool skipped;
}

/// Just enough of a Dart lexer to find string literals and their context.
class _Lexer {
  _Lexer(this.source);

  final String source;
  int pos = 0;
  final literals = <_Literal>[];

  /// One entry per open `(`: whether literals inside it are skipped.
  final _parens = <bool>[];
  int _braces = 0;
  bool _inDirective = false;
  bool _annotationPending = false;

  /// The last identifier or punctuation read, for `log(` and directives.
  String? _previous;

  static const _directives = {'import', 'export', 'part', 'library'};

  bool get _skipping => _inDirective || (_parens.isNotEmpty && _parens.last);

  bool get atEnd => pos >= source.length;
  String at(int i) => i >= 0 && i < source.length ? source[i] : '';

  late final List<int> _lineStarts = [
    0,
    for (var i = 0; i < source.length; i++)
      if (source[i] == '\n') i + 1,
  ];

  /// 1-based line of [offset].
  int lineOf(int offset) {
    var low = 0;
    var high = _lineStarts.length - 1;
    while (low < high) {
      final mid = (low + high + 1) >> 1;
      if (_lineStarts[mid] <= offset) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return low + 1;
  }

  /// Reads code; with [untilBrace], stops after the `}` that closes an
  /// interpolation.
  void code({required bool untilBrace}) {
    final depth = _braces;
    while (!atEnd) {
      final char = source[pos];
      final next = at(pos + 1);
      if (char.trim().isEmpty) {
        pos++;
      } else if (char == '/' && next == '/') {
        while (!atEnd && source[pos] != '\n') {
          pos++;
        }
      } else if (char == '/' && next == '*') {
        _blockComment();
      } else if (char == "'" || char == '"') {
        _string(raw: false);
      } else if (char == 'r' &&
          (next == "'" || next == '"') &&
          !_isIdentifierChar(at(pos - 1))) {
        pos++;
        _string(raw: true);
      } else if (_isIdentifierStart(char)) {
        _identifier();
      } else if (char == '@') {
        pos++;
        while (!atEnd &&
            (_isIdentifierChar(source[pos]) || source[pos] == '.')) {
          pos++;
        }
        _annotationPending = true;
        _previous = '@';
      } else {
        pos++;
        _punctuation(char);
        if (char == '}' && untilBrace && _braces < depth) return;
      }
    }
  }

  void _punctuation(String char) {
    switch (char) {
      case '(':
        _parens.add(_annotationPending || _previous == 'log' || _skipping);
      case ')':
        if (_parens.isNotEmpty) _parens.removeLast();
      case '{':
        _braces++;
      case '}':
        _braces--;
      case ';':
        if (_parens.isEmpty) _inDirective = false;
    }
    _annotationPending = false;
    _previous = char;
  }

  void _identifier() {
    final start = pos;
    while (!atEnd && _isIdentifierChar(source[pos])) {
      pos++;
    }
    final word = source.substring(start, pos);
    if (_directives.contains(word) &&
        _braces == 0 &&
        _parens.isEmpty &&
        (_previous == null ||
            _previous == ';' ||
            _previous == '}' ||
            _previous == ')')) {
      _inDirective = true;
    }
    _annotationPending = false;
    _previous = word;
  }

  void _blockComment() {
    var depth = 0;
    while (!atEnd) {
      if (source[pos] == '/' && at(pos + 1) == '*') {
        depth++;
        pos += 2;
      } else if (source[pos] == '*' && at(pos + 1) == '/') {
        depth--;
        pos += 2;
        if (depth == 0) return;
      } else {
        pos++;
      }
    }
  }

  /// Reads a literal starting at its opening quote (after any `r`).
  void _string({required bool raw}) {
    final start = raw ? pos - 1 : pos;
    final skipped = _skipping;
    final quote = source[pos];
    final triple = at(pos + 1) == quote && at(pos + 2) == quote;
    final delimiter = triple ? quote * 3 : quote;
    pos += delimiter.length;
    final rawStart = pos;
    final text = StringBuffer();

    while (!atEnd) {
      if (source.startsWith(delimiter, pos)) break;
      final char = source[pos];
      if (!triple && char == '\n') break; // Unterminated; stop at the line.
      if (!raw && char == r'\') {
        final escaped = at(pos + 1);
        text.write(const {'n': ' ', 'r': ' ', 't': ' '}[escaped] ?? escaped);
        pos += 2;
      } else if (!raw && char == r'$' && at(pos + 1) == '{') {
        pos += 2;
        _braces++;
        code(untilBrace: true);
      } else if (!raw && char == r'$' && _isIdentifierStart(at(pos + 1))) {
        pos++;
        while (!atEnd && _isInterpolatedChar(source[pos])) {
          pos++;
        }
      } else {
        text.write(char);
        pos++;
      }
    }

    final rawEnd = pos.clamp(rawStart, source.length);
    if (source.startsWith(delimiter, pos)) pos += delimiter.length;
    literals.add(
      _Literal(
        start,
        source.substring(rawStart, rawEnd),
        text.toString(),
        skipped,
      ),
    );
    _annotationPending = false;
    _previous = 'string';
  }

  static bool _isIdentifierStart(String char) =>
      char.isNotEmpty && RegExp(r'[A-Za-z_$]').hasMatch(char);

  static bool _isIdentifierChar(String char) =>
      char.isNotEmpty && RegExp(r'[A-Za-z0-9_$]').hasMatch(char);

  static bool _isInterpolatedChar(String char) =>
      char.isNotEmpty && RegExp(r'[A-Za-z0-9_]').hasMatch(char);
}
