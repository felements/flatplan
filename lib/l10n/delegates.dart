import 'package:flutter/widgets.dart' show LocalizationsDelegate;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

import 'app_localizations.dart';

/// Every localizations delegate the app registers.
///
/// The Material, Widgets and Cupertino delegates come from `material_ui`, not
/// from `flutter_localizations`: the app's widgets look up `material_ui`'s
/// `MaterialLocalizations`, which `flutter_localizations` does not register.
/// gen-l10n's own `AppLocalizations.localizationsDelegates` currently builds
/// the same list; this constant is the one place the app and the tests take it
/// from, so a later delegate is added here once.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];
