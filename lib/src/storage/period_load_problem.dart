/// Why a period file could not be read back into a period, as a typed value.
///
/// `PeriodRepository.loadAll` reports one per unreadable file and the views
/// name it in the language of the app (`periodLoadProblemText`). The words of
/// the YAML parser, of Dart or of the system travel untranslated, as a
/// `detail`; the view puts them into the translated text.
sealed class PeriodLoadProblem {
  const PeriodLoadProblem();

  /// The values that make two problems equal, as a record.
  Object get _values;

  @override
  bool operator ==(Object other) =>
      other is PeriodLoadProblem &&
      other.runtimeType == runtimeType &&
      other._values == _values;

  @override
  int get hashCode => Object.hash(runtimeType, _values);

  /// A debug form, never shown to a person.
  @override
  String toString() => '$runtimeType$_values';
}

/// The file is not valid YAML.
final class PeriodYamlInvalid extends PeriodLoadProblem {
  /// Where the parser stopped, both counted from 1.
  final int line;
  final int column;

  /// The parser's message.
  final String detail;

  const PeriodYamlInvalid({
    required this.line,
    required this.column,
    required this.detail,
  });

  @override
  Object get _values => (line, column, detail);
}

/// The file is valid YAML, but a list or a single value, not `key: value`
/// lines.
final class PeriodNotAMapping extends PeriodLoadProblem {
  const PeriodNotAMapping();

  @override
  Object get _values => ();
}

/// A field a period cannot do without is absent or empty.
final class PeriodFieldMissing extends PeriodLoadProblem {
  /// The field as the file spells it, such as `start_date`. It may belong to
  /// a category or a payment inside the period.
  final String field;

  const PeriodFieldMissing(this.field);

  @override
  Object get _values => (field,);
}

/// A field holds a value that does not fit it.
final class PeriodFieldInvalid extends PeriodLoadProblem {
  /// The field as the file spells it, such as `start_date`. It may belong to
  /// a category or a payment inside the period.
  final String field;

  /// What the conversion reported.
  final String detail;

  const PeriodFieldInvalid(this.field, {required this.detail});

  @override
  Object get _values => (field, detail);
}

/// The file could not be read for a reason that has no text of its own, such
/// as a refused permission.
final class PeriodUnreadable extends PeriodLoadProblem {
  /// What the failure reported.
  final String detail;

  const PeriodUnreadable({required this.detail});

  @override
  Object get _values => (detail,);
}
