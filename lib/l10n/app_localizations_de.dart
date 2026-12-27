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
  String get dashboardCheckAgain => 'Erneut prüfen';

  @override
  String get dashboardEmptyFolderHint =>
      'Wenn du den Ordner absichtlich geleert hast, kann FlatPlan darin neu beginnen.';

  @override
  String get dashboardUseEmptyFolder =>
      'Diesen Ordner so verwenden, wie er ist';

  @override
  String get commonPlannedExceedsLimit =>
      'Geplante Ausgaben übersteigen das Limit';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'Geplante Einnahmen übersteigen den erwarteten Betrag';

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
  String get categoryTilePlannedIncomeReceived => 'Geplante Einnahme: erhalten';

  @override
  String get categoryTilePlannedIncomePending =>
      'Geplante Einnahme: ausstehend';

  @override
  String get categoryTilePlannedIncomeOverdue =>
      'Geplante Einnahme: überfällig';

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
  String periodCopiesBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Im Archiv liegen $count Kopien von Zeitraumdateien',
      one: 'Im Archiv liegt $count Kopie einer Zeitraumdatei',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'Kopien anzeigen';

  @override
  String get periodCopyListHintLocal =>
      'Jede dieser Dateien enthält eine zweite Version eines Zeitraums: Ein Synchronisierungsprogramm hat sie angelegt oder FlatPlan selbst, als der Zeitraum an zwei Stellen gleichzeitig geändert wurde. FlatPlan zeigt den Zeitraum aus seiner Hauptdatei an und löscht niemals eine Kopie. Vergleiche jede Kopie mit dem Zeitraum, trage alles Fehlende in FlatPlan ein und lösche dann die Kopie aus dem Archivordner.';

  @override
  String get periodCopyListHintRemote =>
      'Jede dieser Dateien enthält eine zweite Version eines Zeitraums: FlatPlan hat sie angelegt, als der Zeitraum an zwei Stellen gleichzeitig geändert wurde. FlatPlan zeigt den Zeitraum aus seiner Hauptdatei an und löscht niemals eine Kopie. Vergleiche jede Kopie mit dem Zeitraum, trage alles Fehlende in FlatPlan ein und lösche dann die Kopie aus dem Archivordner auf dem Server: FlatPlan entfernt sie bei der nächsten Synchronisierung von diesem Gerät.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Kopie von „$period“, geändert am $copyChanged · FlatPlan zeigt $mainFile, geändert am $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Enthält dieselben Daten wie der Zeitraum: Du kannst die Kopie löschen.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'Änderungen an „$period“ sind noch nicht gespeichert: $reason. FlatPlan behält die Änderungen und speichert sie, sobald es möglich ist.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'Der Archivordner „$path“ ist nicht auffindbar';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'Der Archivordner „$path“ enthält keine Zeitraumdateien mehr';
  }

  @override
  String get periodSaveReasonVaultUnavailable =>
      'Das Archiv kann nicht geöffnet werden';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return '„$period“ wurde auch an anderer Stelle geändert. Deine Version ist gespeichert; die andere bleibt in der Datei $file erhalten.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return '„$period“ wurde an anderer Stelle später geändert als hier, und die dortige Version wird angezeigt. Deine Änderung bleibt in der Datei $file erhalten.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return '$mainFile konnte nicht gelesen werden oder hat sich ständig geändert, daher wurde deine Änderung an „$period“ stattdessen in der Datei $file gespeichert.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Änderungen an „$period“ konnten noch nicht gespeichert werden: $reason. FlatPlan behält die Änderungen und versucht es erneut.';
  }

  @override
  String get periodSaveNotResponding =>
      'Der Archivordner antwortet nicht. FlatPlan behält deine Änderungen und speichert sie, sobald der Ordner antwortet.';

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
  String get categoryDetailRemovePlannedIncomeTitle =>
      'Geplante Einnahme entfernen?';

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
  String get categoryDetailIncomeCommentLabel =>
      'Kommentar / Quelle (optional)';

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
  String get categoryDialogRemovedElsewhere =>
      'Diese Kategorie wurde an anderer Stelle entfernt, daher wurde die Änderung nicht übernommen';

  @override
  String categoryDialogAdded({required String name}) {
    return 'Kategorie „$name“ hinzugefügt';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Zeitraum „$name“ erstellt.';
  }

  @override
  String periodDialogNotCreated({
    required String name,
    required String reason,
  }) {
    return 'Zeitraum „$name“ wurde nicht erstellt: $reason';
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
  String get plannedIncomeTitleEdit => 'Geplante Einnahme bearbeiten';

  @override
  String get plannedExpenseTitleNew => 'Neue geplante Ausgabe';

  @override
  String get plannedIncomeTitleNew => 'Neue geplante Einnahme';

  @override
  String get plannedExpenseDescriptionLabel => 'Beschreibung';

  @override
  String get plannedExpenseDescriptionHint => 'z. B. Miete, Versicherung';

  @override
  String get plannedIncomeDescriptionHint => 'z. B. Gehalt, Bonus';

  @override
  String get plannedExpenseAmountLabel => 'Betrag';

  @override
  String get plannedExpenseAmountHint => 'z. B. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Fälligkeitsdatum';

  @override
  String get plannedIncomeDueDateTitle => 'Erwartetes Datum';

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
  String plannedIncomeUpdated({required String description}) {
    return 'Geplante Einnahme „$description“ aktualisiert';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'Diese geplante Ausgabe wurde an anderer Stelle entfernt, daher wurde die Änderung nicht übernommen';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'Diese geplante Einnahme wurde an anderer Stelle entfernt, daher wurde die Änderung nicht übernommen';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Geplante Ausgabe „$description“ hinzugefügt';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'Geplante Einnahme „$description“ hinzugefügt';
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
  String statsChartTooltipExpected({required String amount}) {
    return 'erwartet  $amount';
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
  String vaultFolderEmptied({required String path}) {
    return 'Der Archivordner „$path“ enthält keine Zeitraumdateien mehr. Falls er auf einem Laufwerk oder einer Netzwerkfreigabe liegt, verbinde das Laufwerk oder die Freigabe erneut.';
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
  String syncProblemS3KeyUnknown({required String accessKeyId}) {
    return 'Der S3-Server kennt den Zugriffsschlüssel $accessKeyId nicht. Ersetze ihn in den Archiveinstellungen.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'Der S3-Server hat die Signatur des Zugriffsschlüssels $accessKeyId nicht akzeptiert: Der geheime Schlüssel ist falsch, oder ein Proxy verändert die Anfragen. Prüfe den Schlüssel in den Archiveinstellungen.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'Der Zugriffsschlüssel darf den Inhalt von $location nicht auflisten. Erteile ihm diese Berechtigung oder prüfe den Schlüssel in den Archiveinstellungen.',
      'read':
          'Der Zugriffsschlüssel darf $location nicht lesen. Erteile ihm diese Berechtigung oder prüfe den Schlüssel in den Archiveinstellungen.',
      'write':
          'Der Zugriffsschlüssel darf nicht in $location schreiben. Erteile ihm diese Berechtigung oder prüfe den Schlüssel in den Archiveinstellungen.',
      'other':
          'Der Zugriffsschlüssel darf $location nicht löschen. Erteile ihm diese Berechtigung oder prüfe den Schlüssel in den Archiveinstellungen.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3AccessDeniedDetail({
    required String operation,
    required String location,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'Der Zugriffsschlüssel darf den Inhalt von $location nicht auflisten ($detail). Erteile ihm diese Berechtigung oder prüfe den Schlüssel in den Archiveinstellungen.',
      'read':
          'Der Zugriffsschlüssel darf $location nicht lesen ($detail). Erteile ihm diese Berechtigung oder prüfe den Schlüssel in den Archiveinstellungen.',
      'write':
          'Der Zugriffsschlüssel darf nicht in $location schreiben ($detail). Erteile ihm diese Berechtigung oder prüfe den Schlüssel in den Archiveinstellungen.',
      'other':
          'Der Zugriffsschlüssel darf $location nicht löschen ($detail). Erteile ihm diese Berechtigung oder prüfe den Schlüssel in den Archiveinstellungen.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'Der Bucket $bucket wurde nicht gefunden. Vielleicht wurde er gelöscht, oder der Zugriffsschlüssel hat keinen Zugriff darauf.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Der Bucket $bucket liegt in der Region $region. Lege ein neues Archiv mit dieser Region und ihrem Endpunkt an.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'Der Server leitet Anfragen an den Bucket $bucket zu einer anderen Adresse weiter. Prüfe Endpunkt und Region und lege ein neues Archiv mit den richtigen Angaben an.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return '$host hat die Anfrage abgelehnt, weil die Uhr dieses Geräts falsch geht. Stelle Datum und Uhrzeit richtig ein und synchronisiere dann erneut.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'Der Server hat $location nur teilweise aufgelistet, daher synchronisiert FlatPlan diesen Ordner nicht. Prüfe den Server oder verwende einen Ordner mit weniger Dateien.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'Die Markierungsdatei .flatplan-vault ist aus $location verschwunden: Der Ordner wurde geleert oder ersetzt, eine Lebenszyklusregel hat seine Dateien gelöscht, oder der Schlüssel führt jetzt zu einem anderen Bucket. FlatPlan synchronisiert diesen Ordner nicht, daher wird auf diesem Gerät nichts entfernt. Schalte jede Lebenszyklusregel aus, die Dateien des Ordners löscht, und lege dann ein neues Archiv für den Ordner an.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return '$location gehört jetzt zu einem anderen Archiv: Die Markierungsdatei .flatplan-vault darin hat sich geändert. FlatPlan synchronisiert diesen Ordner nicht. Lege ein neues Archiv für den Ordner an.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return '$location ist $megabytes MB groß, größer als jede Datei, die FlatPlan schreibt. Verschiebe die Datei aus dem Archivordner.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return '$location ist keine Textdatei und kann daher keine Budgetdatei sein. Verschiebe die Datei aus dem Archivordner.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'Der Server hat mit $value statt mit der Dateiliste des Ordners geantwortet. Prüfe Endpunkt und Adressierung.',
      'otherBucket':
          'Der Server hat den Bucket $value aufgelistet, nicht den dieses Archivs. Prüfe Endpunkt und Adressierung.',
      'otherPrefix':
          'Der Server hat einen anderen Ordner ($value) aufgelistet als den angefragten.',
      'noTruncationFlag':
          'Die Dateiliste des Servers sagt nicht, ob noch mehr folgt.',
      'entryIncomplete':
          'Die Dateiliste des Servers enthält eine Datei ohne Namen, Version oder Größe.',
      'subfolderIncomplete':
          'Die Dateiliste des Servers enthält einen Unterordner ohne Namen.',
      'keyOutsideFolder':
          'Die Dateiliste des Servers enthält einen Eintrag, der außerhalb des Ordners liegt: $value.',
      'probeObjectExists':
          'Laut Server gibt es eine Testdatei mit einem neuen, zufälligen Namen bereits. Es ist also kein Verlass darauf, dass er das Überschreiben einer Datei ablehnt.',
      'other': 'Die Antwort des Servers kann nicht gelesen werden.',
    });
    return '$_temp0 FlatPlan synchronisiert nicht auf Basis einer Antwort, der es nicht trauen kann.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Gib zuerst den Endpunkt ein.',
      'region': 'Gib zuerst die Region ein.',
      'bucket': 'Gib zuerst den Namen des Buckets ein.',
      'accessKeyId': 'Gib zuerst die Zugriffsschlüssel-ID ein.',
      'secretAccessKey': 'Gib zuerst den geheimen Zugriffsschlüssel ein.',
      'other': 'Fülle zuerst alle Felder aus.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Gib den Endpunkt als https://host oder https://host:port ein, ohne etwas dahinter.',
      'region':
          'Eine Region besteht nur aus Buchstaben, Ziffern, Punkten, Bindestrichen und Unterstrichen, z. B. eu-west-3.',
      'bucket':
          'Der Name eines Buckets besteht nur aus Buchstaben, Ziffern, Punkten, Bindestrichen und Unterstrichen und darf nicht einfach . oder .. lauten.',
      'folder': 'Kein Ordner im Pfad darf . oder .. heißen.',
      'accessKeyId':
          'Eine Zugriffsschlüssel-ID enthält keine Leerzeichen oder Schrägstriche.',
      'other': 'Prüfe dieses Feld.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          '„Bucket im Hostnamen“ stellt den Namen des Buckets vor den Hostnamen des Servers. Bei einer IP-Adresse oder localhost ist das nicht möglich. Wähle „Bucket im Pfad“.',
      'capitals':
          '„Bucket im Hostnamen“ setzt den Namen des Buckets in einen Hostnamen, und der darf keine Großbuchstaben oder Unterstriche enthalten. Wähle „Bucket im Pfad“.',
      'other':
          'Wenn der Name des Buckets Punkte enthält, passt „Bucket im Hostnamen“ nicht zum HTTPS-Zertifikat des Servers. Wähle „Bucket im Pfad“.',
    });
    return '$_temp0';
  }

  @override
  String connectS3KeyRejected({
    required String reason,
    required String accessKeyId,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'unknownKey':
          'Der Server kennt die Zugriffsschlüssel-ID $accessKeyId nicht. Prüfe sie und versuche es erneut.',
      'other':
          'Der Server hat die Signatur nicht akzeptiert: Der geheime Zugriffsschlüssel gehört nicht zu $accessKeyId, oder ein Proxy verändert die Anfragen. Prüfe den Schlüssel und versuche es erneut.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'Sichere Verbindung zu $host fehlgeschlagen ($detail). Falls der Server kein HTTPS verwendet, gib den Endpunkt mit http:// am Anfang ein.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'Dieser Schlüssel kann den Ordner lesen, aber nichts hineinschreiben. Gib ihm die Berechtigung, Objekte im Ordner zu schreiben und zu löschen, oder verwende einen anderen Schlüssel.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'Dieser Schlüssel kann den Ordner lesen, aber nichts hineinschreiben ($detail). Gib ihm die Berechtigung, Objekte im Ordner zu schreiben und zu löschen, oder verwende einen anderen Schlüssel.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'Dieser Schlüssel kann in den Ordner schreiben, aber nichts daraus löschen, und FlatPlan braucht beides. Der Test hat im Ordner eine Datei hinterlassen, deren Name mit .flatplan-probe beginnt. FlatPlan ignoriert sie, und du kannst sie löschen.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'Dieser Schlüssel kann in den Ordner schreiben, aber nichts daraus löschen ($detail), und FlatPlan braucht beides. Der Test hat im Ordner eine Datei hinterlassen, deren Name mit .flatplan-probe beginnt. FlatPlan ignoriert sie, und du kannst sie löschen.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'Dieser Ordner enthält eine Datei .flatplan-vault, die nicht von FlatPlan stammt (sie beginnt mit „$detail“). Verwende einen anderen Ordner.';
  }

  @override
  String get connectS3OtherVault =>
      'Dieser Schlüssel führt zu einem anderen Ordner als dem des Archivs: Die Datei .flatplan-vault fehlt dort oder gehört zu einem anderen Archiv. Verwende einen Schlüssel für den Bucket dieses Archivs.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Der Bucket $bucket liegt in der Region $region. Gib diese Region ein und auch ihren Endpunkt, falls der Anbieter für jede Region einen eigenen hat.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'Der Server leitet Anfragen an den Bucket $bucket zu einer anderen Adresse weiter. Prüfe Endpunkt und Region.';
  }

  @override
  String get vaultKindS3 => 'S3-kompatibler Speicher';

  @override
  String get s3FormEndpoint => 'Endpunkt';

  @override
  String get s3FormRegion => 'Region';

  @override
  String get s3FormAddressing => 'Adressierung';

  @override
  String get s3FormAddressingPath => 'Bucket im Pfad (Endpunkt/Bucket)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Bucket im Hostnamen (Bucket.Endpunkt)';

  @override
  String get s3FormBucket => 'Bucket';

  @override
  String get s3FormFolderHelper => 'Leer bedeutet: der gesamte Bucket.';

  @override
  String get s3FormAccessKeyId => 'Zugriffsschlüssel-ID';

  @override
  String get s3FormSecretAccessKey => 'Geheimer Zugriffsschlüssel';

  @override
  String get s3FormHelpTitle => 'Wo du diese Angaben findest';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: der Endpunkt der Region, in der der Bucket liegt, z. B. https://s3.eu-central-1.amazonaws.com. Verwende den Zugriffsschlüssel eines IAM-Benutzers, dessen Richtlinie Folgendes erlaubt: s3:ListBucket auf dem Bucket für das Präfix des Ordners sowie s3:GetObject, s3:PutObject und s3:DeleteObject auf den Objekten des Ordners. Mehr ist nicht nötig.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: Der Endpunkt ist https://<Konto-ID>.r2.cloudflarestorage.com, und die Region ist auto. Erstelle einen R2-API-Token mit der Berechtigung Object Read & Write, beschränkt auf den Bucket.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: Der Endpunkt ist https://s3.<Region>.backblazeb2.com, wie er auf der Seite des Buckets steht. Erstelle einen Anwendungsschlüssel, der auf den Bucket beschränkt ist. B2 behält jede überschriebene Version einer Datei, bis eine Lebenszyklusregel sie entfernt.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO und andere eigene Server: meist „Bucket im Pfad“ und die Region, mit der der Server eingerichtet ist.';

  @override
  String get s3FormHelpLifecycle =>
      'Lass niemals eine Lebenszyklusregel die Dateien des Ordners löschen: Sie würde Budgetdateien auf jedem Gerät löschen, und FlatPlan bemerkt das erst, wenn die Markierungsdatei .flatplan-vault verschwunden ist.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Im Ordner liegen außerdem $count andere Dateien, die ebenfalls synchronisiert werden.',
      one:
          'Im Ordner liegt außerdem $count andere Datei, die ebenfalls synchronisiert wird.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'Dieser Server erkennt keine Änderungen, die im selben Moment vorgenommen werden. Vermeide es, denselben Zeitraum auf zwei Geräten gleichzeitig zu bearbeiten.';

  @override
  String get s3FormKeyStored => 'Schlüssel gespeichert';

  @override
  String get s3FormReplaceKey => 'Schlüssel ersetzen';

  @override
  String get s3FormChangeLocationHint =>
      'Um einen anderen Bucket oder Ordner zu verwenden, lege ein neues Archiv an.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'Bucket im Pfad',
      'other': 'Bucket im Hostnamen',
    });
    return 'Region $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Der gespeicherte Schlüssel konnte nicht gelesen werden: $detail';
  }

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
      'Der Server hat den Benutzernamen oder das App-Passwort abgelehnt. Ersetze beides in den Archiveinstellungen.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'Der Ordner $folder ist nicht auf dem Server. Falls er auf einem Laufwerk liegt, das nicht eingebunden ist, binde das Laufwerk ein.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'Der Ordner enthält die Markierungsdatei $marker dieses Archivs nicht mehr. Falls der Ordner auf einem Laufwerk liegt, das nicht eingebunden ist, binde das Laufwerk ein. Öffne andernfalls die Archiveinstellungen und prüfe den Ordner; entferne das Archiv nicht, denn es enthält die noch nicht synchronisierten Änderungen.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'Der Server hat für $name keine Version (ETag) angegeben, daher kann FlatPlan die Datei nicht sicher synchronisieren.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          '$name ist keine Textdatei. Verschiebe die Datei aus dem Archivordner.',
      'tooLarge':
          '$name ist größer als 4 MB. Verschiebe die Datei aus dem Archivordner.',
      'other':
          'FlatPlan kann keine Datei mit dem Namen $name speichern. Benenne sie auf dem Server um.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'Der Server hat Änderungen an Dateien in diesem Ordner abgelehnt (HTTP $status). Prüfe, ob das Konto dort schreiben darf.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'Der Server hat keinen Speicherplatz mehr für diesen Ordner.';

  @override
  String get connectWebDavAddressMissing => 'Gib zuerst die Ordneradresse ein.';

  @override
  String get connectWebDavUserMissing => 'Gib den Benutzernamen ein.';

  @override
  String get connectWebDavPasswordMissing => 'Gib das App-Passwort ein.';

  @override
  String get connectWebDavAddressInvalid =>
      'Das ist keine Ordneradresse. Beginne sie mit https:// und dem Namen des Servers.';

  @override
  String get connectWebDavCredentialsRejected =>
      'Der Server hat diesen Benutzernamen oder dieses App-Passwort abgelehnt. Prüfe beides und versuche es erneut.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'Unter $address antwortet kein WebDAV-Ordner. Prüfe die Adresse.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'Diese Adresse leitet zu $location weiter.';
  }

  @override
  String get connectWebDavUseAddress => 'Diese Adresse verwenden';

  @override
  String get connectWebDavReadOnly =>
      'Dieses Konto kann den Ordner lesen, aber keine Dateien darin ändern.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'Der Server überschreibt eine Datei, die bereits existiert. FlatPlan kann mit diesem Server nicht sicher synchronisieren.',
      'ignoresIfMatch':
          'Der Server ignoriert Dateiversionen, wenn eine Datei geändert wird. FlatPlan kann mit diesem Server nicht sicher synchronisieren.',
      'hidesDotFiles':
          'Der Server listet Dateien, deren Name mit einem Punkt beginnt, nicht auf. FlatPlan kann mit diesem Server nicht sicher synchronisieren.',
      'noVersions':
          'Der Server gibt keine Dateiversionen (ETags) an. FlatPlan kann mit diesem Server nicht sicher synchronisieren.',
      'weakVersions':
          'Der Server gibt nur unzuverlässige Dateiversionen an, oft weil seine Uhr nachgeht. FlatPlan kann mit diesem Server nicht sicher synchronisieren.',
      'tagsDiffer':
          'Der Server gibt für dieselbe Datei unterschiedliche Versionen an. FlatPlan kann mit diesem Server nicht sicher synchronisieren.',
      'other':
          'Der Server lehnt Änderungen an einer Datei ab, obwohl die angegebene Version aktuell ist. FlatPlan kann mit diesem Server nicht sicher synchronisieren.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'Der Ordner $parent existiert auch nicht. Prüfe die Adresse.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'Dieser Ordner enthält die Markierungsdatei dieses Archivs nicht. Verwende das Konto, mit dem das Archiv angelegt wurde.';

  @override
  String get webDavFormAddress => 'Ordneradresse';

  @override
  String get webDavFormAddressHelpTitle => 'Wo du die Adresse findest';

  @override
  String get webDavFormAddressHelp =>
      'Öffne in Nextcloud „Files“ und wähle unten links „Files settings“. Kopiere die „WebDAV URL“ und hänge den Namen des Ordners an, z. B. …/remote.php/dav/files/alice/Budget. Auf anderen Servern verwende die vollständige WebDAV-Adresse des Ordners.';

  @override
  String get webDavFormUserName => 'Benutzername';

  @override
  String get webDavFormPassword => 'App-Passwort';

  @override
  String get webDavFormPasswordHelpTitle => 'So erstellst du ein App-Passwort';

  @override
  String get webDavFormPasswordHelp =>
      'Öffne in Nextcloud „Personal settings“ und dann „Security“. Gib unter „Devices & sessions“ einen App-Namen ein und wähle „Create new app password“; verwende den Benutzernamen und das Passwort, die dort angezeigt werden. Auf anderen Servern verwende dein Passwort oder ein App-Passwort, falls der Server eines anbietet.';

  @override
  String get webDavFormStepSignIn => 'Anmeldung';

  @override
  String get webDavFormStepVault => 'Archiv';

  @override
  String get webDavFormSignedIn => 'angemeldet';

  @override
  String webDavFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Zeitraumdateien gefunden',
      one: '$count Zeitraumdatei gefunden',
    );
    return '$_temp0';
  }

  @override
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count andere .yaml- oder .md-Dateien, die ebenfalls synchronisiert werden',
      one:
          '$count andere .yaml- oder .md-Datei, die ebenfalls synchronisiert wird',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'Dieser Ordner ist leer.';

  @override
  String get webDavFolderMissing => 'Dieser Ordner existiert noch nicht.';

  @override
  String get webDavFormCreateFolder => 'Ordner erstellen';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan konnte seine Testdateien $names nicht entfernen. Du kannst sie löschen.',
      one:
          'FlatPlan konnte seine Testdatei $names nicht entfernen. Du kannst sie löschen.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'Das App-Passwort ist gespeichert.';

  @override
  String get webDavFormReplacePassword => 'Passwort ersetzen';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'Das gespeicherte Passwort konnte nicht gelesen werden: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'Um einen anderen Ordner zu verwenden, lege ein neues Archiv an.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'Der Server gibt für $name weiterhin nur eine unzuverlässige Version an, oft weil seine Uhr nachgeht. FlatPlan versucht es später erneut.';
  }

  @override
  String get webDavFormCheckFolder => 'Ordner prüfen';

  @override
  String get webDavFormMarkerFound =>
      'Der Ordner enthält die Markierungsdatei dieses Archivs.';

  @override
  String get webDavFormMarkerMissing =>
      'Der Ordner enthält die Markierungsdatei dieses Archivs nicht.';

  @override
  String get webDavFormUseFolder => 'Diesen Ordner für dieses Archiv verwenden';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan vergleicht jede Datei dieses Archivs mit diesem Ordner: Dateien, die es nur auf einer Seite gibt, werden auf die andere kopiert, und wo sich beide unterscheiden, bleiben beide Versionen erhalten.';

  @override
  String get webDavFormFolderTaken =>
      'Mit dem Speichern wird dieser Ordner wieder zum Ordner des Archivs.';
}
