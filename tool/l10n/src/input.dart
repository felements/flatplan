// Reading the files the check depends on, so a broken one stops the check
// with one line naming it instead of a stack trace.
//
// Plain Dart: no Flutter import, so the check script runs under `dart run`.
import 'dart:io';

/// A file the check reads that it cannot use: not readable, not UTF-8, not
/// valid JSON or not the shape it expects. The CLI reports it in one line and
/// exits 2.
class CheckInputException implements Exception {
  const CheckInputException(this.path, this.problem);

  /// The file, relative to the repository root.
  final String path;

  final String problem;

  @override
  String toString() => '$path: $problem';
}

/// Reads [file] (reported as [path]) and hands its text to [parse]; [orElse]
/// when the file does not exist. A failure to read or to parse becomes a
/// [CheckInputException] naming [path].
T readCheckInput<T>(
  File file,
  String path,
  T Function(String text) parse, {
  required T orElse,
}) {
  if (!file.existsSync()) return orElse;
  try {
    return parse(file.readAsStringSync());
  } on CheckInputException {
    rethrow;
  } on FileSystemException catch (error) {
    throw CheckInputException(
      path,
      _oneLine(error.osError?.message ?? error.message),
    );
  } on FormatException catch (error) {
    throw CheckInputException(path, _oneLine(error.message));
  }
}

String _oneLine(String text) => text.replaceAll(RegExp(r'\s*\n\s*'), ' ');
