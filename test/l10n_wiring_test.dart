import 'package:flatplan/l10n/l10n.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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

    // MaterialApp falls back to DefaultMaterialLocalizations, which also says
    // 'OK', so the label alone would pass without the delegates; the type shows
    // they are registered.
    expect(localizations, isA<GlobalMaterialLocalizations>());
    expect(localizations.okButtonLabel, 'OK');
  });

  testWidgets(
    'context.l10n and context.formats expose the English texts and formats',
    (tester) async {
      late AppLocalizations l10n;
      late AppFormats formats;
      await tester.pumpWidget(
        localizedApp(
          Builder(
            builder: (context) {
              l10n = context.l10n;
              formats = context.formats;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(l10n.languageName, 'English');
      expect(formats.locale, 'en');
      expect(formats.currency('EUR').format(1234.5), '€1,234.50');
    },
  );

  testWidgets('localizedApp hands its theme to the widget under test', (
    tester,
  ) async {
    late Color primary;
    await tester.pumpWidget(
      localizedApp(
        Builder(
          builder: (context) {
            primary = Theme.of(context).colorScheme.primary;
            return const SizedBox();
          },
        ),
        theme: ThemeData(
          colorScheme: const ColorScheme.light(primary: Color(0xFFD4A84B)),
        ),
      ),
    );

    expect(primary, const Color(0xFFD4A84B));
  });

  testWidgets('localizedRouterApp carries the delegates onto a route', (
    tester,
  ) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Text(context.l10n.languageName),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(localizedRouterApp(router));

    expect(find.text('English'), findsOneWidget);
  });
}
