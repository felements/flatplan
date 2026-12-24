// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get languageName => 'Deutsch';

  @override
  String get shellNavToday => 'Heute';

  @override
  String get shellNavStats => 'Statistik';

  @override
  String get shellNextPeriod => 'Nächster Zeitraum';

  @override
  String get shellNavSettings => 'Einstellungen';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsVaultTitle => 'Archiv';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Fehler beim Öffnen des Archivs: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return 'Archiv: $kind';
  }

  @override
  String get settingsVaultHint =>
      'Ein Archiv ist ein Ordner mit Zeitraumdateien. Archive wechselst und verwaltest du unten in der Seitenleiste.';

  @override
  String get settingsManageVaults => 'Archive verwalten';

  @override
  String get settingsLanguageTitle => 'Sprache';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'System ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan verwendet deine Systemsprache, solange du hier keine andere Sprache wählst.';

  @override
  String get settingsAiTitle => 'Daten für KI-Auswertungen';

  @override
  String get settingsAiStatsToggle =>
      'Statistik zum aktuellen Zeitraum erstellen';

  @override
  String get settingsAiStatsHint =>
      'Schreibt bei jeder Änderung eine Momentaufnahme current_stats.md neben deine Zeitraumdateien, bereit für KI-Auswertungen deiner Ausgaben. Beim Ausschalten wird die Datei entfernt.';

  @override
  String get settingsTrackingTitle => 'Aktive Erfassung';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Aktueller Zeitraum: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Hauptwährung: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Kategorien insgesamt: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'Kein aktiver Zeitraum gefunden.';

  @override
  String get settingsNoPeriodHint =>
      'Erstelle oder lade eine Vorlage für einen Zeitraum, um mit der Erfassung zu beginnen.';

  @override
  String get settingsAboutTitle => 'Über FlatPlan';

  @override
  String get settingsAboutDescription =>
      'FlatPlan ist eine Budget-App nach dem Local-first-Prinzip.';

  @override
  String settingsVersion({required String version}) {
    return 'Version: $version';
  }

  @override
  String get settingsLicenses => 'Open-Source-Lizenzen';

  @override
  String get dashboardGreetingMorning => 'Guten Morgen';

  @override
  String get dashboardGreetingAfternoon => 'Guten Tag';

  @override
  String get dashboardGreetingEvening => 'Guten Abend';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Zuletzt geändert am $date';
  }

  @override
  String dashboardPeriodDates({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String dashboardDaysRemaining({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage verbleibend',
      one: '$count Tag verbleibend',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Aktionen zum Zeitraum';

  @override
  String get dashboardEditPeriod => 'Zeitraum bearbeiten';

  @override
  String get dashboardManageCategories => 'Kategorien verwalten';

  @override
  String get dashboardBudgetTitle => 'Gesamtbudget (Plan)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return 'von $amount';
  }

  @override
  String get dashboardBudgetTooltip =>
      'Deine geplanten Ausgaben insgesamt im Vergleich zu deinen geplanten Einnahmen. Die Farben zeigen deinen geplanten Sicherheitspuffer im Budget.';

  @override
  String get dashboardSpentTitle => 'Insgesamt ausgegeben (Ist)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return 'gegenüber $amount Einnahmen';
  }

  @override
  String get dashboardSpentTooltip =>
      'Deine tatsächlichen Ausgaben bisher im Vergleich zu deinen tatsächlich erhaltenen Einnahmen. Die Farben zeigen deinen aktuellen Sicherheitspuffer bei den Ausgaben.';

  @override
  String get dashboardOverBudgetTitle => 'Budgetüberschreitung';

  @override
  String get dashboardOverBudgetNone => 'alle Kategorien innerhalb des Limits';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$over von $total Kategorien über dem Limit',
      one: '$over von $total Kategorie über dem Limit',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'Wie weit du über dem Plan liegst: die Summe dessen, was jede Kategorie über ihr eigenes Limit hinaus ausgegeben hat. Kategorien, die noch unter ihrem Limit liegen, gleichen das nicht aus. Das ist also das Geld, das du über den Plan hinaus aufbringen musstest.';

  @override
  String get dashboardFreeMoneyTitle => 'Frei verfügbar';

  @override
  String get dashboardFreeMoneySubtitle => 'Ist-Einnahmen – Plan-Ausgaben';

  @override
  String get dashboardFreeMoneyTooltip =>
      'Der freie Betrag, der dir jetzt tatsächlich zur Verfügung steht. Berechnet aus den tatsächlich erhaltenen Einnahmen abzüglich aller geplanten Ausgaben, die der Zeitraum erfordert.';

  @override
  String get dashboardSectionMandatory => 'Pflichtausgaben';

  @override
  String get dashboardSectionOptional => 'Optionale Ausgaben';

  @override
  String get dashboardSectionIncomes => 'Einnahmen';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'etwa einmal alle $days Tage',
      one: 'etwa einmal pro Tag',
    );
    return 'meist $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'im Schnitt $rate pro Tag – voraussichtlich $overshoot über dem Limit';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'im Schnitt $rate pro Tag – innerhalb des Budgets';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'im Schnitt $average pro Tag bei geplanten $planned pro Tag';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'im Schnitt $average pro Tag';
  }

  @override
  String get dashboardSyncAttention =>
      'Die Synchronisierung braucht deine Aufmerksamkeit.';

  @override
  String get dashboardWelcomeTitle => 'Willkommen bei FlatPlan';

  @override
  String get dashboardNoPeriod => 'Kein aktiver Zeitraum gefunden.';

  @override
  String get dashboardCreateFirstPeriod => 'Ersten Zeitraum erstellen';

  @override
  String get dashboardVaultUnavailable => 'Archiv nicht verfügbar';

  @override
  String get dashboardOpenVaultSettings => 'Archiveinstellungen öffnen';

  @override
  String get commonPlannedExceedsLimit =>
      'Geplante Ausgaben übersteigen das Limit';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return '$amount pro Tag verbleibend';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount sicher pro Einkauf';
  }

  @override
  String get categoryTilePlannedCompleted => 'Geplante Ausgabe: erledigt';

  @override
  String get categoryTilePlannedPending => 'Geplante Ausgabe: ausstehend';

  @override
  String get categoryTilePlannedOverdue => 'Geplante Ausgabe: überfällig';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeitraumdateien konnten nicht gelesen werden',
      one: '$count Zeitraumdatei konnte nicht gelesen werden',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'Details anzeigen';

  @override
  String get periodLoadListHint =>
      'Diese Dateien liegen im Ordner der Zeiträume, konnten aber nicht gelesen werden. Sie bleiben unverändert – korrigiere oder entferne sie und starte die App neu.';

  @override
  String periodLoadYamlInvalid({
    required int line,
    required int column,
    required String detail,
  }) {
    return 'Zeile $line, Spalte $column: $detail';
  }

  @override
  String get periodLoadNotAMapping => 'oberste Ebene ist kein Mapping';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'Zeile $line: Feld „$field“ fehlt';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'Zeile $line: ungültiges Feld „$field“: $detail';
  }

  @override
  String get tagChipNoComment => 'Kein Kommentar';

  @override
  String get topTagsTitle => 'Top-Hashtags';

  @override
  String get topTagsTooltip =>
      'Ausgaben pro #Hashtag in den Kommentaren der Zahlungen: in diesem Zeitraum und insgesamt über alle Zeiträume. Eine Zahlung mit mehreren Hashtags zählt bei jedem davon voll.';

  @override
  String get topTagsPeriodColumn => 'Zeitraum';

  @override
  String get topTagsTotalColumn => 'Gesamt';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonSave => 'Speichern';

  @override
  String get commonAdd => 'Hinzufügen';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Gib eine Zahl ein, z. B. $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Fehler: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Zeitraum nicht gefunden.';

  @override
  String get categoryDetailCategoryNotFound => 'Kategorie nicht gefunden.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Ausgegeben: $spent / Limit: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Erhalten: $received / Erwartet: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'Überschuss: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Verbleibend: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return '$amount bezahlt';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return '$amount erhalten';
  }

  @override
  String get categoryDetailEdit => 'Bearbeiten';

  @override
  String get categoryDetailRemove => 'Entfernen';

  @override
  String get categoryDetailRemovePlannedTitle => 'Geplante Ausgabe entfernen?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'Dadurch werden „$description“ und eine damit verknüpfte tatsächliche Zahlung entfernt.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Einnahme entfernen';

  @override
  String get categoryDetailRemoveExpense => 'Ausgabe entfernen';

  @override
  String get categoryDetailAmountLabel => 'Betrag';

  @override
  String get categoryDetailCommentLabel => 'Kommentar / Händler (optional)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Geplante Einnahmen';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Geplante Ausgaben';

  @override
  String get categoryDetailActualIncomeTitle => 'Tatsächliche Einnahmen';

  @override
  String get categoryDetailActualSpendingTitle => 'Tatsächliche Ausgaben';

  @override
  String get categoryDetailNoPlannedIncomes => 'Keine geplanten Einnahmen.';

  @override
  String get categoryDetailNoPlannedExpenses => 'Keine geplanten Ausgaben.';

  @override
  String get categoryDetailNoActualIncome =>
      'Noch keine tatsächlichen Einnahmen.';

  @override
  String get categoryDetailNoActualSpending =>
      'Noch keine tatsächlichen Ausgaben.';

  @override
  String get budgetScalePerDayLeft => 'pro Tag verbleibend';

  @override
  String get budgetScaleAveragedPerDay => 'im Schnitt pro Tag';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return '$amount pro Tag geplant';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount pro Tag';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount über dem Limit';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auf Basis deiner letzten $count Zeiträume.',
      one: 'Auf Basis deines letzten $count Zeitraums.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'sicher pro Einkauf';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'üblicher Einkauf $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'typischer Kauf';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'Limit $amount';
  }

  @override
  String get budgetScaleBudgetRow => 'Budget';

  @override
  String get budgetScaleForecastRow => 'Prognose';

  @override
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  }) {
    return 'Beim Tempo des letzten Zeitraums: $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return 'Budgetüberschreitung um $amount';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return '$amount unter dem Limit';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Ausgegeben $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Kleine Ausgaben beanspruchten in deinen letzten $count Zeiträumen bis zu $share % des Budgets.',
      one:
          'Kleine Ausgaben beanspruchten in deinem letzten $count Zeitraum bis zu $share % des Budgets.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Kleine Ausgaben $amount · $share % des Limits';
  }

  @override
  String get budgetScaleReserveUsedUp =>
      'Reserve für kleine Ausgaben aufgebraucht';

  @override
  String budgetScaleShops({
    required String amount,
    required String trips,
    required String basket,
    required String cadence,
  }) {
    return 'Einkäufe $amount = $trips × $basket · $cadence';
  }

  @override
  String budgetScaleCadence({required num days}) {
    final intl.NumberFormat daysNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String daysString = daysNumberFormat.format(days);

    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'einmal alle $daysString Tage',
      one: 'einmal pro Tag',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'Verbleibend $amount';
  }

  @override
  String budgetScaleRemainingTypical({
    required String amount,
    required int count,
    required String typical,
    required int purchases,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      purchases,
      locale: localeName,
      other: '$purchases früheren Käufen',
      one: '$purchases früheren Kauf',
    );
    return 'Verbleibend $amount ≈ $count × $typical · aus $_temp0';
  }

  @override
  String budgetScaleRemainingLessThanOne({
    required String amount,
    required String typical,
    required int purchases,
  }) {
    String _temp0 = intl.Intl.pluralLogic(
      purchases,
      locale: localeName,
      other: '$purchases früheren Käufen',
      one: '$purchases früheren Kauf',
    );
    return 'Verbleibend $amount < 1 × $typical · aus $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Als bezahlt markieren';

  @override
  String get plannedPaymentTitleReceived => 'Als erhalten markieren';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Geplant $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Bezahlter Betrag';

  @override
  String get plannedPaymentAmountReceived => 'Erhaltener Betrag';

  @override
  String get plannedPaymentConfirmPaid => 'Als bezahlt markieren';

  @override
  String get plannedPaymentConfirmReceived => 'Als erhalten markieren';

  @override
  String get categoryEditorBackTooltip => 'Zurück zum Zeitraum';

  @override
  String get categoryEditorTitle => 'Kategorien verwalten';

  @override
  String get categoryEditorAddCategory => 'Kategorie hinzufügen';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kategorien eingerichtet',
      one: '$count Kategorie eingerichtet',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'Noch keine Kategorien';

  @override
  String get categoryEditorEmptyHint =>
      'Tippe auf „Kategorie hinzufügen“, um loszulegen.';

  @override
  String get categoryEditorDeleteTitle => 'Kategorie löschen';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return 'Möchtest du „$name“ wirklich löschen? Alle geplanten und erfassten Ausgaben dieser Kategorie gehen verloren.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return 'Möchtest du „$name“ wirklich löschen? Alle geplanten und erfassten Einnahmen dieser Kategorie gehen verloren.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Löschen';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'Kategorie „$name“ gelöscht';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Pflichtausgabe';

  @override
  String get categoryEditorBadgeOptional => 'Optionale Ausgabe';

  @override
  String get categoryEditorBadgeIncome => 'Einnahme';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return 'Limit $amount';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return '$amount erwartet';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'Tagesbudget aktiviert';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geplante Ausgaben',
      one: '$count geplante Ausgabe',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geplante Einnahmen',
      one: '$count geplante Einnahme',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Kategorie löschen';

  @override
  String get categoryDialogTitleEdit => 'Kategorie bearbeiten';

  @override
  String get categoryDialogTitleNew => 'Neue Kategorie';

  @override
  String get categoryDialogNameLabel => 'Kategoriename';

  @override
  String get categoryDialogNameHint => 'z. B. Lebensmittel, Miete';

  @override
  String get categoryDialogDescriptionLabel => 'Beschreibung (optional)';

  @override
  String get categoryDialogLimitLabel => 'Ausgabenlimit (optional)';

  @override
  String get categoryDialogExpectedLabel => 'Erwarteter Betrag (optional)';

  @override
  String get categoryDialogLimitHint => 'z. B. 500,00';

  @override
  String get categoryDialogTypeLabel => 'Kategorietyp';

  @override
  String get categoryDialogTypeMandatory => 'Pflichtausgabe';

  @override
  String get categoryDialogTypeOptional => 'Optionale Ausgabe';

  @override
  String get categoryDialogTypeIncome => 'Einnahme';

  @override
  String get categoryDialogDailyAllowance => 'Tagesbudget';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Verbleibendes Budget pro Tag für diese Kategorie anzeigen.';

  @override
  String get categoryDialogThresholdLabel => 'Schwelle für große Einkäufe';

  @override
  String get categoryDialogThresholdHelper =>
      'Beträge ab dieser Höhe zählen als Einkauf, darunter als kleine Ausgaben. Lass das Feld leer, wenn du keinen Hinweis pro Einkauf möchtest.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Vorschlag aus deinem Verlauf: $amount – Beträge ab dieser Höhe zählen als Einkauf, darunter als kleine Ausgaben. Lass das Feld leer, wenn du keinen Hinweis pro Einkauf möchtest.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'Kategorie „$name“ aktualisiert';
  }

  @override
  String categoryDialogAdded({required String name}) {
    return 'Kategorie „$name“ hinzugefügt';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Zeitraum „$name“ erstellt.';
  }

  @override
  String periodDialogRolledOver({required String name}) {
    return 'Erfolgreich auf $name übertragen.';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'Zeitraum „$name“ aktualisiert.';
  }

  @override
  String get periodDialogStartDate => 'Startdatum:';

  @override
  String get periodDialogEditTitle => 'Zeitraum bearbeiten';

  @override
  String get periodDialogNameLabel => 'Name des Zeitraums';

  @override
  String get periodDialogEditPreviousEnds =>
      'Der vorherige Zeitraum endet am Tag vor diesem Startdatum.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'Dadurch ändert der Zeitraum seine Position gegenüber $names. Zeiträume laufen in der Reihenfolge ihrer Startdaten, daher können sich die Reihenfolge in der Seitenleiste und der aktuelle Zeitraum ändern.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '„$name“';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest und $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'Ersten Zeitraum erstellen';

  @override
  String get periodDialogCreateFirstNameLabel =>
      'Name des Zeitraums (z. B. Februar 2026)';

  @override
  String get periodDialogCurrencyLabel => 'Hauptwährung (z. B. EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'Das Enddatum wird automatisch berechnet: 30 Tage ab Beginn oder bis der nächste Zeitraum beginnt.';

  @override
  String get periodDialogCreateConfirm => 'Erstellen';

  @override
  String get periodDialogGenerateTitle => 'Nächsten Zeitraum erzeugen';

  @override
  String get periodDialogGenerateNameLabel =>
      'Name des neuen Zeitraums (z. B. März 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'Kategorien und wiederkehrende geplante Zahlungen werden aus „$template“ übertragen. Einmalige Zahlungen und Ausgaben nicht.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'Der vorherige Zeitraum endet automatisch am Tag vor diesem Startdatum.';

  @override
  String get periodDialogGenerateConfirm => 'Erzeugen';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': '$day. des Monats',
      'two': '$day. des Monats',
      'few': '$day. des Monats',
      'other': '$day. des Monats',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Geplante Ausgabe bearbeiten';

  @override
  String get plannedExpenseTitleNew => 'Neue geplante Ausgabe';

  @override
  String get plannedExpenseDescriptionLabel => 'Beschreibung';

  @override
  String get plannedExpenseDescriptionHint => 'z. B. Miete, Versicherung';

  @override
  String get plannedExpenseAmountLabel => 'Betrag';

  @override
  String get plannedExpenseAmountHint => 'z. B. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Fälligkeitsdatum';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'Tag im Monat';

  @override
  String get plannedExpenseDueTypeExact => 'Genaues Datum';

  @override
  String get plannedExpenseDayLabel => 'Tag (1–31)';

  @override
  String get plannedExpenseDateLabel => 'Datum';

  @override
  String get plannedExpenseDatePlaceholder => 'Datum auswählen';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'Geplante Ausgabe „$description“ aktualisiert';
  }

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Geplante Ausgabe „$description“ hinzugefügt';
  }

  @override
  String get statsTitle => 'Statistik';

  @override
  String get statsNoPeriods => 'Noch keine Zeiträume zum Darstellen.';

  @override
  String get statsAllPeriods => 'Alle Zeiträume';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Auswahl der Zeiträume';

  @override
  String get statsRangeFromTo => 'Von – bis';

  @override
  String get statsRangeApply => 'Anwenden';

  @override
  String get statsSubjectAll => 'Alles (Ausgaben & Einnahmen)';

  @override
  String get statsGroupTotals => 'GESAMT';

  @override
  String get statsGroupExpenses => 'AUSGABEN';

  @override
  String get statsGroupIncome => 'EINNAHMEN';

  @override
  String get statsGroupTags => 'HASHTAGS';

  @override
  String get statsSearchHint => 'Suchen…';

  @override
  String get statsLineSpent => 'Ausgegeben';

  @override
  String get statsLineEarned => 'Eingenommen';

  @override
  String get statsNoPeriodsInRange => 'Keine Zeiträume in diesem Bereich.';

  @override
  String get statsNothingRecorded =>
      'Für die gewählten Einträge wurde in diesem Bereich nichts erfasst.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zahlungen',
      one: '$count Zahlung',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'In diesem Zeitraum wurde nichts erfasst.';

  @override
  String get statsPaymentsClose => 'Schließen';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'Limit  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return 'Sichere Verbindung zu $host fehlgeschlagen: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$host hat nicht innerhalb von $seconds s geantwortet.',
      one: '$host hat nicht innerhalb von $seconds s geantwortet.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return '$host konnte nicht erreicht werden: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return '$host hat mit $status geantwortet; neuer Versuch später.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub hat FlatPlan gebeten, langsamer zu machen; neuer Versuch später.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab hat den Token abgelehnt. Ersetze ihn in den Archiveinstellungen.',
      'github':
          'GitHub hat den Token abgelehnt. Ersetze ihn in den Archiveinstellungen.',
      'other':
          'Der Server hat den Token abgelehnt. Ersetze ihn in den Archiveinstellungen.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemAuthRejectedReason({
    required String provider,
    required String reason,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab hat den Token abgelehnt: $reason. Ersetze ihn in den Archiveinstellungen.',
      'github':
          'GitHub hat den Token abgelehnt: $reason. Ersetze ihn in den Archiveinstellungen.',
      'other':
          'Der Server hat den Token abgelehnt: $reason. Ersetze ihn in den Archiveinstellungen.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return 'Das Zertifikat von $host ist nicht vertrauenswürdig oder hat sich geändert. Du kannst ihm in den Archiveinstellungen vertrauen.';
  }

  @override
  String syncProblemRequestStatus({required int status}) {
    return 'HTTP $status';
  }

  @override
  String syncProblemUnexpectedAnswer({
    required String provider,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'Unerwartete Antwort von GitLab: $detail',
      'github': 'Unerwartete Antwort von GitHub: $detail',
      'other': 'Unerwartete Antwort vom Server: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab hat für $path keine Blob-ID zurückgegeben';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub leitet zu $location weiter.',
      'other': 'Der Server leitet zu $location weiter.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRedirectedNoLocation({
    required String provider,
    required int status,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'GitHub hat mit HTTP $status geantwortet, ohne ein Ziel anzugeben.',
      'other':
          'Der Server hat mit HTTP $status geantwortet, ohne ein Ziel anzugeben.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return '$repository wurde in $newName umbenannt. Lege dafür ein neues Archiv an.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return '$repository wurde verschoben. Lege dafür ein neues Archiv an.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Das Repository $repository wurde nicht gefunden, oder der Token hat keinen Zugriff darauf. Vielleicht wurde es umbenannt oder gelöscht.',
      'other':
          'Das Repository $repository wurde nicht gefunden. Vielleicht wurde es umbenannt oder gelöscht.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return '$repository ist nicht mehr das Repository, mit dem dieses Archiv angelegt wurde. Lege ein neues Archiv an.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return '$repository ist auf GitHub archiviert, daher kann nichts dorthin gepusht werden.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return 'Der Branch „$branch“ wurde in $repository nicht gefunden.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '„$path“ ist eine Datei, kein Ordner.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub hat „$folder“ nur teilweise aufgelistet, daher synchronisiert FlatPlan diesen Ordner nicht.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab hat den Push auf „$branch“ abgelehnt: $detail. Verwende einen anderen Branch oder einen Token mit der Rolle Maintainer.',
      'github':
          'GitHub hat den Push auf „$branch“ abgelehnt: $detail. Prüfe, ob der Token die Berechtigung Contents: Read and write hat und der Branch nicht geschützt ist.',
      'other':
          'Der Server hat den Push auf „$branch“ abgelehnt: $detail. Prüfe, ob der Token die Berechtigung write:repository hat und der Branch nicht geschützt ist.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'Die Daten auf dem Server haben sich während der Synchronisierung immer wieder geändert; neuer Versuch später.';

  @override
  String get syncProblemUnknown => 'Etwas ist schiefgelaufen.';

  @override
  String get syncStatusSyncing => 'Wird synchronisiert…';

  @override
  String get syncStatusOffline => 'Offline';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen ausstehend',
      one: '$count Änderung ausstehend',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Synchronisierung fehlgeschlagen';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Synchronisierung fehlgeschlagen: $problem';
  }

  @override
  String get syncStatusNever => 'Noch nicht synchronisiert';

  @override
  String get syncStatusSyncedNow => 'Gerade eben synchronisiert';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Vor $minutes Min. synchronisiert',
      one: 'Vor $minutes Min. synchronisiert',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Vor $hours Std. synchronisiert',
      one: 'Vor $hours Std. synchronisiert',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Vor $days Tagen synchronisiert',
      one: 'Vor $days Tag synchronisiert',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Erfordert Aufmerksamkeit';

  @override
  String get vaultSwitcherTooltip => 'Archiv wechseln';

  @override
  String get vaultSwitcherManage => 'Archive verwalten…';

  @override
  String get vaultsDefaultName => 'Mein Budget';

  @override
  String get vaultsLastNotRemovable =>
      'Das letzte Archiv kann nicht entfernt werden.';

  @override
  String get vaultAccessKindUnsupported =>
      'Dieser Archivtyp wird in dieser Version nicht unterstützt.';

  @override
  String get vaultAccessSecretMissing =>
      'Melde dich in den Einstellungen dieses Archivs erneut an.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'Der Ordner „$path“ wurde nicht gefunden. Wähle ihn in den Archiveinstellungen erneut aus.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan konnte „$path“ nicht öffnen: Der Zugriff wurde verweigert. Wähle den Ordner in den Archiveinstellungen erneut aus.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan konnte „$path“ nicht öffnen ($detail). Wähle den Ordner in den Archiveinstellungen erneut aus.';
  }

  @override
  String get vaultAccessOpenFailed =>
      'Dieses Archiv konnte nicht geöffnet werden.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'Dieses Archiv konnte nicht geöffnet werden: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'Deine Archivliste konnte nicht gelesen werden. Sie wurde nach $file verschoben, und eine neue Liste wurde angelegt. Deine Zeitraumdateien sind unverändert.';
  }

  @override
  String get vaultBannerDismiss => 'Ausblenden';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen warten auf die Synchronisierung.',
      one: '$count Änderung wartet auf die Synchronisierung.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Archiveinstellungen öffnen';

  @override
  String vaultRemoveTitle({required String name}) {
    return '„$name“ entfernen?';
  }

  @override
  String get vaultRemoveBody =>
      'FlatPlan vergisst dieses Archiv. Deine Dateien werden nicht gelöscht.';

  @override
  String get vaultRemoveConfirm => 'Entfernen';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return '„$name“ konnte nicht entfernt werden: $detail';
  }

  @override
  String get vaultRemoveAction => 'Entfernen';

  @override
  String get vaultListTitle => 'Archive';

  @override
  String get vaultListNewVault => 'Neues Archiv';

  @override
  String get vaultListCurrent => 'Aktuell';

  @override
  String get vaultListNeedsAttention => 'Erfordert Aufmerksamkeit';

  @override
  String get vaultListSyncNow => 'Jetzt synchronisieren';

  @override
  String get vaultListEdit => 'Bearbeiten';

  @override
  String get vaultKindLocal => 'Lokaler Ordner';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'Nicht unterstützt ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'Token ist am $date abgelaufen';
  }

  @override
  String get vaultKindTokenExpiresToday => 'Token läuft heute ab';

  @override
  String get vaultKindTokenExpiresTomorrow => 'Token läuft morgen ab';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Token läuft in $days Tagen ab',
      one: 'Token läuft in $days Tag ab',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'Token läuft am $date ab';
  }

  @override
  String get vaultFormTitleNew => 'Neues Archiv';

  @override
  String get vaultFormTitleEdit => 'Archiv bearbeiten';

  @override
  String get vaultFormMissing => 'Dieses Archiv existiert nicht mehr.';

  @override
  String get vaultFormUnsupported =>
      'Dieser Archivtyp wird in dieser Version nicht unterstützt. Aktualisiere FlatPlan, um das Archiv zu öffnen.';

  @override
  String get vaultFormSelectFolder => 'Archivordner auswählen';

  @override
  String get vaultFormFolderDefault =>
      'Wird in der App gespeichert, bis du einen Ordner wählst.';

  @override
  String get vaultFormChooseFolder => 'Ordner wählen…';

  @override
  String get vaultFormStoredOnDevice =>
      'Dieses Archiv wird in der App auf diesem Gerät gespeichert.';

  @override
  String get connectAddressMissing => 'Gib zuerst die Serveradresse ein.';

  @override
  String get connectTokenMissing => 'Gib zuerst einen Zugriffstoken ein.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab hat diesen Token abgelehnt. Prüfe ihn und versuche es erneut.',
      'github':
          'GitHub hat diesen Token abgelehnt. Prüfe ihn und versuche es erneut.',
      'other':
          'Der Server hat diesen Token abgelehnt. Prüfe ihn und versuche es erneut.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'Du kannst dieses Repository lesen, aber nicht dorthin pushen.';

  @override
  String get connectRepositoryArchived =>
      'Dieses Repository ist archiviert, daher kann nichts dorthin gepusht werden.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Dieser Token kann lesen, aber nicht schreiben. Erstelle einen Token mit Contents: Read and write.',
      'other':
          'Dieser Token kann lesen, aber nicht schreiben. Erstelle einen Token mit Repository: Read and Write.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'Dieser Classic-Token kann nicht auf private Repositorys zugreifen. Erstelle mit der Schaltfläche unten einen Fine-grained-Token.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'Dieser Legacy-Token braucht den Scope „api“. Erstelle einen neuen Token mit diesem Scope oder einen Fine-grained-Token mit den unten aufgeführten Berechtigungen.';

  @override
  String connectNoGiteaApi({required String address}) {
    return 'Unter $address wurde keine Gitea- oder Forgejo-API gefunden. Prüfe die Adresse.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'Der Server leitet zu $server weiter. Verwende stattdessen diese Adresse.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'Auf diesem Server läuft Version $version; FlatPlan braucht Gitea oder Forgejo 1.$minimumMinor oder neuer.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return '$host hat mit $status geantwortet. Versuche es gleich noch einmal.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub hat FlatPlan gebeten, langsamer zu machen. Versuche es gleich noch einmal.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Unerwarteter Fehler: $detail';
  }

  @override
  String get connectFolderChecking => 'Ordner wird geprüft…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeitraumdateien gefunden',
      one: '$count Zeitraumdatei gefunden',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'Hier gibt es noch keine Zeitraumdateien, sie werden bei der ersten Synchronisierung erstellt';

  @override
  String get connectFolderMissing =>
      'Ordner nicht gefunden, er wird bei der ersten Synchronisierung erstellt';

  @override
  String get connectFolderNewRepository =>
      'Neues Repository, der Branch wird bei der ersten Synchronisierung erstellt';

  @override
  String get connectFolderUnreadable =>
      'Der Ordner konnte nicht gelesen werden';

  @override
  String get connectListHintPublicRepository =>
      'Öffentliches Repository? Füge owner/repo ein.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'Dieser Token hat keine privaten Repositorys. Wähle beim Erstellen des Tokens eines unter „Repository access“ aus oder füge owner/repo ein.';

  @override
  String get remoteFormConnect => 'Verbinden';

  @override
  String get remoteFormTokenStored => 'Token gespeichert';

  @override
  String get remoteFormReplaceToken => 'Token ersetzen';

  @override
  String get remoteFormConnected => 'Verbunden';

  @override
  String get remoteFormTokenVerified => 'Token bestätigt';

  @override
  String get remoteFormHttpAllowed => 'http:// ist für interne Server erlaubt.';

  @override
  String get remoteFormTokenHelpTitle => 'So erstellst du einen Token';

  @override
  String get remoteFormStepToken => 'Token';

  @override
  String get remoteFormStepRepository => 'Repository';

  @override
  String get remoteFormStepLocation => 'Speicherort';

  @override
  String get remoteFormLocation => 'Speicherort';

  @override
  String get remoteFormChangeLocationHint =>
      'Um ein anderes Repository oder einen anderen Ordner zu verwenden, lege ein neues Archiv an.';

  @override
  String get remoteFormTrustedCertificate => 'Vertrauenswürdiges Zertifikat';

  @override
  String get remoteFormTrustAgain => 'Erneut vertrauen';

  @override
  String get remoteFormBranch => 'Branch';

  @override
  String get remoteFormBranchWillBeCreated =>
      'Wird bei der ersten Synchronisierung erstellt';

  @override
  String get remoteFormRepository => 'Repository';

  @override
  String get remoteFormFolder => 'Ordner';

  @override
  String get remoteFormFolderHelper =>
      'Leer bedeutet: Stammverzeichnis des Repositorys.';

  @override
  String get vaultFormName => 'Name';

  @override
  String get vaultFormNameRequired => 'Gib dem Archiv einen Namen.';

  @override
  String get vaultFormCreateVault => 'Archiv anlegen';

  @override
  String get remoteFormBack => 'Zurück';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'Das Archiv konnte nicht gespeichert werden: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'Der gespeicherte Token konnte nicht gelesen werden: $detail';
  }

  @override
  String get remoteFormTrustTitle => 'Diesem Zertifikat vertrauen?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return '$host hat ein Zertifikat vorgelegt, dem dein System nicht vertraut.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Ausgestellt für: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Nur genau dieses Zertifikat wird akzeptiert. Vergleiche den Fingerabdruck mit dem deines Servers, bevor du dem Zertifikat vertraust.';

  @override
  String get remoteFormTrustConfirm => 'Vertrauen';

  @override
  String get gitlabFormSelfHosted => 'Selbst gehostete Instanz';

  @override
  String get gitlabFormInstanceUrl => 'Instanz-URL';

  @override
  String get gitlabFormProject => 'Projekt';

  @override
  String get gitlabFormProjectHint =>
      'Zum Suchen tippen oder group/repo einfügen';

  @override
  String get gitlabFormAvatarsForbidden =>
      'Für Projektlogos braucht der Token die Berechtigung Avatar: Read; stattdessen werden Initialen angezeigt.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (empfohlen)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. Wähle unter „Group and project access“ das Repository des Archivs und erteile dann Project: Read, Branch: Read, Repository: Read und Commit: Create; füge Avatar: Read hinzu, um Projektlogos zu sehen. Erteile auf dem Tab „User“ die Berechtigung Project: Read. Verfügbar in allen Tarifen ab GitLab 19.2.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Scope „api“. Nötig auf Instanzen, die älter als GitLab 18.10 sind. Admins können Legacy-Tokens ab einem selbst gewählten Datum sperren; GitLab nennt dann die Fine-grained-Berechtigungen, die stattdessen nötig sind.';

  @override
  String get giteaFormServerUrl => 'Server-URL';

  @override
  String get giteaFormToken => 'Zugriffstoken';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'Verbunden mit $server';
  }

  @override
  String get giteaFormRepositoryHint =>
      'Zum Suchen tippen oder owner/repo einfügen';

  @override
  String get giteaFormPublicRepositoryHint =>
      'Öffentliches Repository? Gib seinen Namen ein oder füge owner/repo ein.';

  @override
  String get giteaFormTokenHelp =>
      'Erstelle unter User settings → Applications einen neuen Token. Gib ihm einen Namen, setze „Repository and organization access“ auf „All“ (oder, wo der Server es anbietet, auf die Repositorys, die das Archiv braucht) und setze die Berechtigung „repository“ auf Lesen und Schreiben. Mehr ist nicht nötig. Der Token wird nur einmal angezeigt; kopiere ihn, bevor du die Seite verlässt.';

  @override
  String get githubFormCreateToken => 'Token auf GitHub erstellen';

  @override
  String get githubFormConnected => 'Mit GitHub verbunden';

  @override
  String get githubFormRepositoryHint => 'Filtern oder owner/repo einfügen';

  @override
  String get githubFormTokenHelpTitle => 'Was der Token braucht';

  @override
  String get githubFormTokenHelp =>
      'Wähle unter „Repository access“ die Option „Only select repositories“ und dann das Repository für dein Budget. „Contents: Read and write“ ist bereits gesetzt. Du kannst die Gültigkeitsdauer ändern, bis hin zu „No expiration“. Klicke auf „Generate token“ und füge den Token hier ein: GitHub zeigt ihn nur einmal an.';

  @override
  String wizardStepOf({
    required int number,
    required int count,
    required String label,
  }) {
    return 'Schritt $number von $count: $label';
  }

  @override
  String get syncProblemWebDavAuthRejected =>
      'The server rejected the user name or app password. Replace them in the vault settings.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'The folder $folder is not on the server. If it is on a disk that is not mounted, mount the disk.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'The folder no longer holds this vault\'s marker file $marker. If the folder is on a disk that is not mounted, mount the disk. Otherwise, open the vault\'s settings and check the folder; do not remove the vault, it holds the changes not yet synced.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'The server gave no version (ETag) for $name, so FlatPlan cannot sync it safely.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText': '$name is not a text file. Move it out of the vault folder.',
      'tooLarge': '$name is larger than 4 MB. Move it out of the vault folder.',
      'other':
          'FlatPlan cannot store a file named $name. Rename it on the server.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'The server refused to change files in this folder (HTTP $status). Check that the account may write there.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'The server has no space left for this folder.';

  @override
  String get connectWebDavAddressMissing => 'Enter the folder address first.';

  @override
  String get connectWebDavUserMissing => 'Enter the user name.';

  @override
  String get connectWebDavPasswordMissing => 'Enter the app password.';

  @override
  String get connectWebDavAddressInvalid =>
      'This is not a folder address. Start it with https:// and the server\'s name.';

  @override
  String get connectWebDavCredentialsRejected =>
      'The server rejected this user name or app password. Check them and try again.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'No WebDAV folder answers at $address. Check the address.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'This address redirects to $location.';
  }

  @override
  String get connectWebDavUseAddress => 'Use this address';

  @override
  String get connectWebDavReadOnly =>
      'This account can read the folder but not change files in it.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'The server overwrites a file that already exists. FlatPlan cannot sync with this server safely.',
      'ignoresIfMatch':
          'The server ignores file versions when changing a file. FlatPlan cannot sync with this server safely.',
      'hidesDotFiles':
          'The server does not list files whose names start with a dot. FlatPlan cannot sync with this server safely.',
      'noVersions':
          'The server gives no file versions (ETags). FlatPlan cannot sync with this server safely.',
      'weakVersions':
          'The server gives only weak file versions, often because its clock is behind. FlatPlan cannot sync with this server safely.',
      'tagsDiffer':
          'The server gives different versions for the same file. FlatPlan cannot sync with this server safely.',
      'other':
          'The server refuses changes to a file at its current version. FlatPlan cannot sync with this server safely.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'The folder $parent does not exist either. Check the address.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'This folder does not hold this vault\'s marker file. Use the account the vault was created with.';

  @override
  String get webDavFormAddress => 'Folder address';

  @override
  String get webDavFormAddressHelpTitle => 'Where to find the address';

  @override
  String get webDavFormAddressHelp =>
      'In Nextcloud, open Files and choose \"Files settings\" at the bottom left. Copy the \"WebDAV URL\" and add the folder\'s name to its end, for example …/remote.php/dav/files/alice/Budget. On other servers, use the folder\'s full WebDAV address.';

  @override
  String get webDavFormUserName => 'User name';

  @override
  String get webDavFormPassword => 'App password';

  @override
  String get webDavFormPasswordHelpTitle => 'How to create an app password';

  @override
  String get webDavFormPasswordHelp =>
      'In Nextcloud, open Personal settings, then Security. Under \"Devices & sessions\", enter an app name and choose \"Create new app password\"; use the login and password it shows. On other servers, use your password, or an app password if the server offers one.';

  @override
  String get webDavFormStepSignIn => 'Sign in';

  @override
  String get webDavFormStepVault => 'Vault';

  @override
  String get webDavFormSignedIn => 'signed in';

  @override
  String webDavFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count period files found',
      one: '$count period file found',
    );
    return '$_temp0';
  }

  @override
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other .yaml or .md files, which will be synced too',
      one: '$count other .yaml or .md file, which will be synced too',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'This folder is empty.';

  @override
  String get webDavFolderMissing => 'This folder does not exist yet.';

  @override
  String get webDavFormCreateFolder => 'Create folder';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan could not remove its test files $names. You can delete them.',
      one: 'FlatPlan could not remove its test file $names. You can delete it.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'The app password is stored.';

  @override
  String get webDavFormReplacePassword => 'Replace password';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'The stored password could not be read: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'To use a different folder, create a new vault.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'The server keeps giving a weak version for $name, often because its clock is behind. FlatPlan will try again later.';
  }

  @override
  String get webDavFormCheckFolder => 'Check folder';

  @override
  String get webDavFormMarkerFound =>
      'The folder holds this vault\'s marker file.';

  @override
  String get webDavFormMarkerMissing =>
      'The folder does not hold this vault\'s marker file.';

  @override
  String get webDavFormUseFolder => 'Use this folder for this vault';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan will compare every file of this vault with this folder: files on one side only are copied to the other, and where the two differ both versions are kept.';

  @override
  String get webDavFormFolderTaken =>
      'Saving makes this folder the vault\'s folder again.';
}
