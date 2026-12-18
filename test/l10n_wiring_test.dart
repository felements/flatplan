import 'package:flatplan/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/localized_app.dart';

void main() {
  testWidgets('English strings resolve through AppLocalizations', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedApp(
        Builder(
          builder: (context) => Text(AppLocalizations.of(context).languageName),
        ),
      ),
    );

    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('material_ui localizations are registered', (tester) async {
    late MaterialLocalizations localizations;
    await tester.pumpWidget(
      localizedApp(
        Builder(
          builder: (context) {
            localizations = MaterialLocalizations.of(context);
            return const SizedBox();
          },
        ),
      ),
    );

    expect(localizations.okButtonLabel, 'OK');
  });
}
