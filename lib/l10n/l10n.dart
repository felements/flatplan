import 'package:flutter/widgets.dart' show BuildContext;

import 'app_localizations.dart';
import 'formats.dart';

export 'app_localizations.dart';
export 'formats.dart';

/// The app's texts and formats, read off the [BuildContext] a view builds
/// with: `context.l10n.settingsTitle`, `context.formats.fullDate()`.
///
/// Read them in `build` or in a callback before any `await`, never in
/// `initState`, a field initialiser or a `static`: there the locale is not
/// known yet, or may change before the text is shown.
extension L10nContext on BuildContext {
  /// The texts of the language the app shows.
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// The number and date formats of that language.
  AppFormats get formats => AppFormats(AppLocalizations.of(this).localeName);
}
