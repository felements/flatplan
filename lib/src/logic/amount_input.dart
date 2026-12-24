/// Reads an amount typed into a text field, or null when the text is empty
/// or no number. The caller decides whether the amount may be zero or
/// negative in its field; it is always finite.
///
/// Both `500,50` and `500.50` are read in every language, and so are
/// thousands grouped by spaces, points or commas, as in `1,234.50`,
/// `1.234,50` and `1 234,50`:
///
/// * a point or comma that repeats groups thousands;
/// * the last one after another separator is the decimal separator;
/// * a single one before exactly three digits (`1,000`) could be either:
///   [decimalSeparator], the one the app's language writes, decides.
///
/// Separators that fit no number (`1.2.3`, `12 50`) make the text no number,
/// rather than a guess the user would not notice. So does what only
/// `double.parse` calls a number (`1e3`, `Infinity`).
double? parseAmount(String text, {required String decimalSeparator}) {
  final amount = text.trim().replaceAll(_spaces, ' ');
  final last = amount.lastIndexOf(_marks);
  final hasDecimals =
      last != -1 && _isDecimalMark(amount, last, decimalSeparator);
  final whole = hasDecimals ? amount.substring(0, last) : amount;
  final decimals = hasDecimals ? amount.substring(last + 1) : '';
  if (!_whole.hasMatch(whole) || !_decimals.hasMatch(decimals)) return null;

  final digits = whole.replaceAll(_groupMarks, '');
  final value = double.tryParse(
    decimals.isEmpty ? digits : '$digits.$decimals',
  );
  return value != null && value.isFinite ? value : null;
}

/// Whether [text] is an amount or can still become one with more digits, as
/// `1,234,5` can on the way to `1,234,567`: while it is being typed, it is
/// too early to call it wrong.
bool mayBecomeAmount(String text, {required String decimalSeparator}) =>
    ['', '0', '00', '000'].any(
      (more) =>
          parseAmount('$text$more', decimalSeparator: decimalSeparator) != null,
    );

/// Whether the point or comma at [last], the last one in [amount], starts its
/// decimals rather than a group of thousands.
bool _isDecimalMark(String amount, int last, String decimalSeparator) {
  final mark = amount[last];
  if (amount.indexOf(mark) != last) return false;
  return mark == decimalSeparator || !_whole.hasMatch(amount);
}

/// Any space, the no-break ones some languages group digits with included.
final _spaces = RegExp(r'\s+');

final _marks = RegExp('[.,]');

final _groupMarks = RegExp('[ .,]');

/// A whole number: plain digits (none before `,50`), or groups of three
/// behind the same separator. A number that starts with a zero has no groups.
final _whole = RegExp(r'^[+-]?(\d*|[1-9]\d{0,2}([ .,])\d{3}(\2\d{3})*)$');

final _decimals = RegExp(r'^\d*$');
