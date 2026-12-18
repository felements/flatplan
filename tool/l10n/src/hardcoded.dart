// Finds string literals in app code that look like user-facing English, so a
// text that never reached app_en.arb fails the check instead of shipping
// untranslated, the number and date formats a view builds on its own instead
// of reading them off the locale, and imports of the translations where they
// do not belong. A heuristic: machine text that trips it goes into
// tool/l10n/allowlist.txt.
//
// Plain Dart: no Flutter import, so the check script runs under `dart run`.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'input.dart';

/// Files under `lib/` the scan leaves out on purpose: the AI stats file is
/// read by a model, not a person, and stays English. Generated code
/// (`*.g.dart`, `*.freezed.dart`, gen-l10n's `lib/l10n/app_localizations*.dart`)
/// is left out too; see [isScannedFile].
const unscannedFiles = {'lib/src/logic/period_stats_markdown.dart'};

/// Whether the hard-coded scan reads [path] (relative to the repository root,
/// `/` separators): every Dart file under `lib/` but generated code and
/// [unscannedFiles].
bool isScannedFile(String path) {
  if (!path.startsWith('lib/') || !path.endsWith('.dart')) return false;
  final name = p.posix.basename(path);
  return !name.endsWith('.g.dart') &&
      !name.endsWith('.freezed.dart') &&
      !(path.startsWith('lib/l10n/') && name.startsWith('app_localizations')) &&
      !unscannedFiles.contains(path);
}

/// The folders whose code shows text to a person: a `DateFormat` or
/// `NumberFormat` built there bypasses the locale (`context.formats`).
const formatCheckedFolders = ['lib/src/views/', 'lib/src/components/'];

/// The layers that report typed values and leave the text to the views, so
/// they must not import the translations.
const textFreeFolders = ['lib/src/storage/', 'lib/src/sync/', 'lib/src/logic/'];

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
final _lettersOnly = RegExp(r'^\p{L}+$', unicode: true);

/// The calls whose first argument is a text a user reads.
const _textCalls = {'Text', 'SelectableText'};

/// The named arguments that take a text a user reads.
const _textArguments = {
  'text',
  'label',
  'title',
  'subtitle',
  'tooltip',
  'message',
  'labelText',
  'hintText',
  'helperText',
  'prefixText',
  'suffixText',
  'helpText',
  'cancelText',
  'confirmText',
  'errorText',
  'semanticLabel',
  'semanticsLabel',
};

/// Whether [literal] is a hit: it [looksUserFacing]; or it is given straight
/// to `Text(` or a text argument such as `tooltip:` and holds a word
/// (`Text('paid')`); or it is a bare word one branch of a `?:`, a switch
/// expression arm, a `??` or a `return` in a switch statement picks
/// (`n == 1 ? 'day' : 'days'`, `x ?? 'none'`, `case A: return 'spent';`); or
/// an interpolation is glued to letters (`'${day}th'`), English grammar built
/// in code.
bool _isHit(_Literal literal) =>
    looksUserFacing(literal.text) ||
    (literal.textArgument && _word.hasMatch(literal.text)) ||
    (literal.branch && _lettersOnly.hasMatch(literal.text)) ||
    literal.glued;

/// The hits in one Dart [source], reported under [path].
///
/// In a file under [formatCheckedFolders] every construction of a
/// `DateFormat` or `NumberFormat` (`DateFormat('MMM d')`,
/// `NumberFormat.simpleCurrency(name: c)`) is a hit too, with the call as
/// written up to its `(` as the literal: a view reads its formats from the
/// locale, so a pattern fixed in the view stays English.
///
/// Skipped: comments, `import` / `export` / `part` / `library` directives,
/// the arguments of an annotation (`@JsonKey(name: 'x')`) and of a `log(`
/// call, however many lines they span, and, in the same folders that report
/// the construction, the pattern a `DateFormat(` or `NumberFormat(` is given
/// (the construction is the hit there). Elsewhere that pattern is scanned like
/// any literal: `DateFormat('MMM d')` in a provider reports `MMM d`.
///
/// Not flagged, whatever they hold: a literal after `??=` and one returned in
/// a braced case body (`case A: { return 'x'; }`), because only a `return` or
/// `=>` straight inside a `switch` body counts as a branch.
List<HardcodedHit> scanSource(
  String path,
  String source, {
  Allowlist? allowlist,
}) {
  final allowed = allowlist ?? Allowlist.empty;
  final formatChecked = formatCheckedFolders.any(path.startsWith);
  final lexer = _Lexer(source, skipFormatPatterns: formatChecked)
    ..code(untilBrace: false);
  final found = <({int offset, String literal})>[
    for (final literal in lexer.literals)
      if (!literal.skipped && _isHit(literal))
        (offset: literal.offset, literal: literal.raw),
    if (formatChecked)
      for (final call in lexer.formatCalls)
        (offset: call.offset, literal: call.text),
  ]..sort((a, b) => a.offset.compareTo(b.offset));
  return [
    for (final (:offset, :literal) in found)
      if (!allowed.allows(path, literal))
        HardcodedHit(path, lexer.lineOf(offset), literal),
  ];
}

/// Every Dart file under `lib/` of [repoRoot], by its path relative to the
/// root with `/` separators, sorted.
Map<String, File> _dartFilesUnderLib(Directory repoRoot) {
  final lib = Directory(p.join(repoRoot.path, 'lib'));
  if (!lib.existsSync()) return const {};
  final files = <String, File>{};
  for (final entity in lib.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final relative = p
        .split(p.relative(entity.path, from: repoRoot.path))
        .join('/');
    files[relative] = entity;
  }
  return {for (final path in files.keys.toList()..sort()) path: files[path]!};
}

/// Every hit in the files [isScannedFile] accepts under `lib/` of
/// [repoRoot], allowlisted literals removed. Sorted by file, then line.
///
/// Throws [CheckInputException] when the allowlist or a Dart file cannot be
/// read.
List<HardcodedHit> scanHardcoded(Directory repoRoot) {
  final allowlist = readCheckInput(
    File(p.join(repoRoot.path, allowlistPath)),
    allowlistPath,
    Allowlist.parse,
    orElse: Allowlist.empty,
  );
  return [
    for (final MapEntry(key: path, value: file) in _dartFilesUnderLib(
      repoRoot,
    ).entries)
      if (isScannedFile(path))
        ...readCheckInput(
          file,
          path,
          (source) => scanSource(path, source, allowlist: allowlist),
          orElse: const <HardcodedHit>[],
        ),
  ];
}

/// An `import` or `export` of the translations in a layer that must stay
/// free of them ([textFreeFolders]).
class L10nImport {
  const L10nImport(this.file, this.line, this.uri);

  /// The file, relative to the repository root, with `/` separators.
  final String file;

  /// The 1-based line of the directive.
  final int line;

  /// The imported URI as written.
  final String uri;

  Map<String, Object> toJson() => {'file': file, 'line': line, 'import': uri};

  @override
  String toString() => '$file:$line: $uri';
}

final _directive = RegExp(r"""^\s*(?:import|export)\s+['"]([^'"]+)['"]""");

/// The directives in [source] that import or export the translations:
/// anything under `lib/l10n/` (`../../l10n/app_localizations.dart`,
/// `package:flatplan/l10n/delegates.dart`) or a gen-l10n file.
List<L10nImport> l10nImportsIn(String path, String source) {
  final lines = const LineSplitter().convert(source);
  return [
    for (var i = 0; i < lines.length; i++)
      if (_directive.firstMatch(lines[i])?.group(1) case final uri?)
        if (uri.contains('l10n/') || uri.contains('app_localizations'))
          L10nImport(path, i + 1, uri),
  ];
}

/// Every import of the translations under [textFreeFolders] of [repoRoot],
/// sorted by file, then line.
List<L10nImport> scanL10nImports(Directory repoRoot) => [
  for (final MapEntry(key: path, value: file) in _dartFilesUnderLib(
    repoRoot,
  ).entries)
    if (textFreeFolders.any(path.startsWith))
      ...readCheckInput(
        file,
        path,
        (source) => l10nImportsIn(path, source),
        orElse: const <L10nImport>[],
      ),
];

class _Literal {
  _Literal(
    this.offset,
    this.raw,
    this.text, {
    required this.skipped,
    required this.textArgument,
    required this.branch,
    required this.glued,
  });

  final int offset;

  /// Source between the quotes.
  final String raw;

  /// The text with interpolations removed and escapes resolved roughly.
  final String text;

  /// Inside a directive, an annotation's or a `log(` call's arguments, or (in
  /// a folder that reports the construction) the pattern given to a
  /// `DateFormat(` or `NumberFormat(`.
  final bool skipped;

  /// The first argument of `Text(` / `SelectableText(`, or the value of a
  /// named text argument (`tooltip:`, `labelText:`, …).
  final bool textArgument;

  /// What one branch of a `?:`, a switch expression arm, a `??` or a
  /// `return` in a switch statement evaluates to.
  final bool branch;

  /// An interpolation sits right before or after a letter (`'${day}th'`).
  final bool glued;
}

/// A `DateFormat` or `NumberFormat` construction.
class _FormatCall {
  _FormatCall(this.offset, this.text);

  final int offset;

  /// The call as written up to its `(`: `DateFormat(`, `DateFormat.yMMMd(`.
  final String text;
}

/// An open `(`, `[`, `{` or `${`.
class _Open {
  _Open(this.char, {required this.skip, this.callee, this.switchBody = false});

  final String char;

  /// Literals inside are skipped (annotation and `log(` arguments).
  final bool skip;

  /// For `(`, the identifier right before it (`Text`, `switch`, `log`).
  final String? callee;

  /// A `{` that opens the body of `switch (…)`.
  final bool switchBody;
}

/// Just enough of a Dart lexer to find string literals and their context.
class _Lexer {
  _Lexer(this.source, {required this.skipFormatPatterns});

  final String source;

  /// Whether the pattern given to a `DateFormat(` or `NumberFormat(` is
  /// machine text to skip: where the construction is reported itself.
  final bool skipFormatPatterns;
  int pos = 0;
  final literals = <_Literal>[];
  final formatCalls = <_FormatCall>[];

  /// Every bracket open at [pos], innermost last.
  final _open = <_Open>[];

  /// The depths (`_open.length`) of the `?` of each conditional expression
  /// still waiting for its `:`.
  final _ternaries = <int>[];

  bool _inDirective = false;
  bool _annotationPending = false;

  /// The last token read: an identifier, a punctuation character, `=>`,
  /// `??`, `?` for a conditional's question mark only, `?:` for its colon,
  /// `string` for a literal.
  String? _previous;

  /// The token before the last `:` that was not a conditional's.
  String? _beforeColon;

  /// The callee of the last `(` closed.
  String? _lastClosedCallee;

  /// Whether the last literal was a text argument, so an adjacent literal
  /// (`Text('a' 'b')`) is one too.
  bool _lastLiteralTextArgument = false;

  static const _directives = {'import', 'export', 'part', 'library'};
  static const _formatTypes = {'DateFormat', 'NumberFormat'};

  /// What follows the type's name in a construction: `(` or `.name(`, but
  /// not a type annotation (`NumberFormat format`).
  static final _formatCall = RegExp(r'\s*(?:\.\s*[A-Za-z_]\w*)?\s*\(');
  static final _blank = RegExp(r'\s');

  bool get _skipping => _inDirective || (_open.isNotEmpty && _open.last.skip);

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

  /// Reads code; with [untilBrace], stops after the `}` that closes the
  /// interpolation it was called for.
  void code({required bool untilBrace}) {
    final depth = _open.length;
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
      } else if (char == '=' && next == '>') {
        pos += 2;
        _annotationPending = false;
        _previous = '=>';
      } else if (char == '?' && next == '?') {
        pos += 2;
        _annotationPending = false;
        _previous = '??';
      } else {
        // dart format writes a conditional's `?` between spaces; a nullable
        // type's (`String?`), `?.` and `??` never are.
        final conditional =
            char == '?' &&
            (pos == 0 || at(pos - 1).trim().isEmpty) &&
            next.trim().isEmpty;
        pos++;
        _punctuation(char, conditional: conditional);
        if (char == '}' && untilBrace && _open.length < depth) return;
      }
    }
  }

  void _punctuation(String char, {required bool conditional}) {
    var token = char;
    switch (char) {
      case '(':
        _open.add(
          _Open(
            '(',
            skip: _annotationPending || _previous == 'log' || _skipping,
            callee: _previous != null && _isIdentifierStart(_previous![0])
                ? _previous
                : null,
          ),
        );
      case '[':
        _open.add(_Open('[', skip: _skipping));
      case '{':
        _open.add(
          _Open(
            '{',
            skip: _skipping,
            switchBody: _previous == ')' && _lastClosedCallee == 'switch',
          ),
        );
      case ')' || ']' || '}':
        if (_open.isNotEmpty) {
          final closed = _open.removeLast();
          if (char == ')') _lastClosedCallee = closed.callee;
        }
        _ternaries.removeWhere((depth) => depth > _open.length);
      case ',' || ';':
        if (char == ';' && _open.isEmpty) _inDirective = false;
        _ternaries.removeWhere((depth) => depth >= _open.length);
      case '?':
        if (conditional) {
          _ternaries.add(_open.length);
        } else {
          token = '?.';
        }
      case ':':
        if (_ternaries.isNotEmpty && _ternaries.last == _open.length) {
          _ternaries.removeLast();
          token = '?:';
        } else {
          _beforeColon = _previous;
        }
    }
    _annotationPending = false;
    _previous = token;
  }

  void _identifier() {
    final start = pos;
    while (!atEnd && _isIdentifierChar(source[pos])) {
      pos++;
    }
    final word = source.substring(start, pos);
    if (_directives.contains(word) &&
        _open.isEmpty &&
        (_previous == null ||
            _previous == ';' ||
            _previous == '}' ||
            _previous == ')')) {
      _inDirective = true;
    }
    _annotationPending = false;
    _previous = word;
    if (_formatTypes.contains(word) && !_skipping) {
      final call = _formatCall.matchAsPrefix(source, pos);
      if (call != null) {
        formatCalls.add(
          _FormatCall(start, word + call.group(0)!.replaceAll(_blank, '')),
        );
      }
    }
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
    final innermost = _open.isEmpty ? null : _open.last;
    // Where the construction is reported (see [formatCalls]) the pattern of
    // `DateFormat('MMM d')` is machine text; elsewhere it is a literal like
    // any other.
    final skipped =
        _skipping ||
        (skipFormatPatterns &&
            _previous == '(' &&
            _formatTypes.contains(innermost?.callee));
    final textArgument =
        (_previous == '(' && _textCalls.contains(innermost?.callee)) ||
        (_previous == ':' && _textArguments.contains(_beforeColon)) ||
        (_previous == 'string' && _lastLiteralTextArgument);
    final branch =
        _previous == '?' ||
        _previous == '?:' ||
        _previous == '??' ||
        ((_previous == '=>' || _previous == 'return') &&
            (innermost?.switchBody ?? false));

    final quote = source[pos];
    final triple = at(pos + 1) == quote && at(pos + 2) == quote;
    final delimiter = triple ? quote * 3 : quote;
    pos += delimiter.length;
    final rawStart = pos;
    final text = StringBuffer();
    var glued = false;
    var afterLetter = false;
    var afterInterpolation = false;

    while (!atEnd) {
      if (source.startsWith(delimiter, pos)) break;
      final char = source[pos];
      if (!triple && char == '\n') break; // Unterminated; stop at the line.
      if (!raw && char == r'\') {
        final escaped = at(pos + 1);
        text.write(const {'n': ' ', 'r': ' ', 't': ' '}[escaped] ?? escaped);
        pos += 2;
        afterLetter = afterInterpolation = false;
      } else if (!raw && char == r'$' && at(pos + 1) == '{') {
        glued |= afterLetter;
        pos += 2;
        _open.add(_Open(r'${', skip: skipped));
        _previous = r'${';
        code(untilBrace: true);
        afterLetter = false;
        afterInterpolation = true;
      } else if (!raw && char == r'$' && _isIdentifierStart(at(pos + 1))) {
        glued |= afterLetter;
        pos++;
        while (!atEnd && _isInterpolatedChar(source[pos])) {
          pos++;
        }
        afterLetter = false;
        afterInterpolation = true;
      } else {
        final letter = _letter.hasMatch(char);
        glued |= afterInterpolation && letter;
        text.write(char);
        pos++;
        afterLetter = letter;
        afterInterpolation = false;
      }
    }

    final rawEnd = pos.clamp(rawStart, source.length);
    if (source.startsWith(delimiter, pos)) pos += delimiter.length;
    literals.add(
      _Literal(
        start,
        source.substring(rawStart, rawEnd),
        text.toString(),
        skipped: skipped,
        textArgument: textArgument,
        branch: branch,
        glued: glued,
      ),
    );
    _lastLiteralTextArgument = textArgument;
    _annotationPending = false;
    _previous = 'string';
  }

  static final _letter = RegExp(r'\p{L}', unicode: true);

  static bool _isIdentifierStart(String char) =>
      char.isNotEmpty && RegExp(r'[A-Za-z_$]').hasMatch(char);

  static bool _isIdentifierChar(String char) =>
      char.isNotEmpty && RegExp(r'[A-Za-z0-9_$]').hasMatch(char);

  static bool _isInterpolatedChar(String char) =>
      char.isNotEmpty && RegExp(r'[A-Za-z0-9_]').hasMatch(char);
}
