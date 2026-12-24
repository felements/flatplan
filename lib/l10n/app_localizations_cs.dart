// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get languageName => 'Čeština';

  @override
  String get shellNavToday => 'Dnes';

  @override
  String get shellNavStats => 'Statistiky';

  @override
  String get shellNextPeriod => 'Další období';

  @override
  String get shellNavSettings => 'Nastavení';

  @override
  String get settingsTitle => 'Nastavení';

  @override
  String get settingsVaultTitle => 'Úložiště';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Chyba při otevírání úložiště: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return 'Úložiště: $kind';
  }

  @override
  String get settingsVaultHint =>
      'Úložiště je složka se soubory období. Přepínat a spravovat úložiště můžete ve spodní části postranního panelu.';

  @override
  String get settingsManageVaults => 'Spravovat úložiště';

  @override
  String get settingsLanguageTitle => 'Jazyk';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'Podle systému ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan používá jazyk systému, pokud zde nevyberete jiný.';

  @override
  String get settingsAiTitle => 'Data pro AI analýzy';

  @override
  String get settingsAiStatsToggle => 'Generovat statistiky aktuálního období';

  @override
  String get settingsAiStatsHint =>
      'Při každé změně zapisuje vedle souborů období snímek current_stats.md, připravený pro AI analýzu výdajů. Vypnutím se soubor odstraní.';

  @override
  String get settingsTrackingTitle => 'Aktuálně sledované období';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Aktuální období: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Základní měna: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Počet kategorií: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'Nebylo nalezeno žádné aktivní období.';

  @override
  String get settingsNoPeriodHint =>
      'Chcete-li začít sledovat výdaje, vygenerujte nebo načtěte šablonu období.';

  @override
  String get settingsAboutTitle => 'O aplikaci';

  @override
  String get settingsAboutDescription =>
      'FlatPlan je aplikace pro správu rozpočtu, která ukládá data především lokálně.';

  @override
  String settingsVersion({required String version}) {
    return 'Verze: $version';
  }

  @override
  String get settingsLicenses => 'Licence open source';

  @override
  String get dashboardGreetingMorning => 'Dobré ráno';

  @override
  String get dashboardGreetingAfternoon => 'Dobré odpoledne';

  @override
  String get dashboardGreetingEvening => 'Dobrý večer';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Naposledy upraveno $date';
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
      other: 'zbývá $count dní',
      few: 'zbývají $count dny',
      one: 'zbývá $count den',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      few: '$count dny',
      one: '$count den',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Akce období';

  @override
  String get dashboardEditPeriod => 'Upravit období';

  @override
  String get dashboardManageCategories => 'Spravovat kategorie';

  @override
  String get dashboardBudgetTitle => 'Celkový rozpočet (plán)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return 'z $amount';
  }

  @override
  String get dashboardBudgetTooltip =>
      'Celkové plánované výdaje ve srovnání s plánovanými příjmy. Barvy ukazují bezpečnostní rezervu plánovaného rozpočtu.';

  @override
  String get dashboardSpentTitle => 'Celkem utraceno (skutečnost)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return 'oproti příjmům $amount';
  }

  @override
  String get dashboardSpentTooltip =>
      'Skutečné celkové výdaje do této chvíle ve srovnání se skutečně obdrženými příjmy. Barvy ukazují bezpečnostní rezervu současných výdajů.';

  @override
  String get dashboardOverBudgetTitle => 'Přečerpáno';

  @override
  String get dashboardOverBudgetNone => 'všechny kategorie v rámci limitu';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$over z $total kategorií nad limitem',
      few: '$over z $total kategorií nad limitem',
      one: '$over z $total kategorie nad limitem',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'O kolik jste nad plánem: součet toho, co každá kategorie utratila nad svůj limit. Kategorie, které jsou stále pod limitem, to nevyrovnávají, takže jde o peníze, které bylo nutné najít nad rámec plánu.';

  @override
  String get dashboardFreeMoneyTitle => 'Volné peníze';

  @override
  String get dashboardFreeMoneySubtitle => 'skutečné příjmy – plánované výdaje';

  @override
  String get dashboardFreeMoneyTooltip =>
      'Volný zůstatek, který máte právě teď skutečně k dispozici. Počítá se jako skutečně obdržené příjmy minus celkové plánované výdaje na období.';

  @override
  String get dashboardSectionMandatory => 'Povinné výdaje';

  @override
  String get dashboardSectionOptional => 'Nepovinné výdaje';

  @override
  String get dashboardSectionIncomes => 'Příjmy';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'zhruba jednou za $days dní',
      few: 'zhruba jednou za $days dny',
      one: 'zhruba jednou denně',
    );
    return 'obvykle $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'v průměru $rate/den – směřuje k přečerpání o $overshoot';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'v průměru $rate/den – v rámci rozpočtu';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'v průměru $average/den z plánovaných $planned/den';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'v průměru $average/den';
  }

  @override
  String get dashboardSyncAttention => 'Synchronizace vyžaduje vaši pozornost.';

  @override
  String get dashboardWelcomeTitle => 'Vítejte v aplikaci FlatPlan';

  @override
  String get dashboardNoPeriod => 'Nebylo nalezeno žádné aktivní období.';

  @override
  String get dashboardCreateFirstPeriod => 'Vytvořit první období';

  @override
  String get dashboardVaultUnavailable => 'Úložiště není dostupné';

  @override
  String get dashboardOpenVaultSettings => 'Otevřít nastavení úložiště';

  @override
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit => 'Plánované výdaje překračují limit';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return 'zbývá $amount / den';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount bezpečně na nákup';
  }

  @override
  String get categoryTilePlannedCompleted => 'Plánovaný výdaj: vyřízeno';

  @override
  String get categoryTilePlannedPending => 'Plánovaný výdaj: čeká';

  @override
  String get categoryTilePlannedOverdue => 'Plánovaný výdaj: po splatnosti';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souborů období nelze přečíst',
      few: '$count soubory období nelze přečíst',
      one: '$count soubor období nelze přečíst',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'Zobrazit podrobnosti';

  @override
  String get periodLoadListHint =>
      'Tyto soubory jsou ve složce období, ale nelze je přečíst. Zůstávají nedotčené – opravte je nebo odstraňte a restartujte aplikaci.';

  @override
  String periodCopiesBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count copies of period files are in the vault',
      one: '$count copy of a period file is in the vault',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'View copies';

  @override
  String get periodCopyListHintLocal =>
      'Each of these files holds a second version of a period: a sync client made it, or FlatPlan did when the period was changed in two places at once. FlatPlan shows the period from its main file and never deletes a copy. Compare each copy with the period, enter anything missing in FlatPlan, then delete the copy from the vault folder.';

  @override
  String get periodCopyListHintRemote =>
      'Each of these files holds a second version of a period: FlatPlan made it when the period was changed in two places at once. FlatPlan shows the period from its main file and never deletes a copy. Compare each copy with the period, enter anything missing in FlatPlan, then delete the copy from the repository: FlatPlan removes it here at the next sync.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Copy of \"$period\", changed $copyChanged · FlatPlan shows $mainFile, changed $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Holds the same data as the period: you can delete it.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'Changes to \"$period\" are not saved yet: $reason. FlatPlan keeps them and saves them when it can.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'the vault folder \"$path\" cannot be found';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'the vault folder \"$path\" has no period files any more';
  }

  @override
  String get periodSaveReasonVaultUnavailable => 'the vault cannot be opened';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return '\"$period\" was also changed elsewhere. Your version is saved; the other one is kept in $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return '\"$period\" was changed elsewhere more recently, and that version is shown. Your change is kept in $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return '$mainFile could not be read or kept changing, so your change to \"$period\" was saved to $file instead.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Changes to \"$period\" could not be saved yet: $reason. FlatPlan keeps them and tries again.';
  }

  @override
  String get periodSaveNotResponding =>
      'The vault folder is not responding. FlatPlan keeps your changes and saves them when it answers.';

  @override
  String periodLoadYamlInvalid({
    required int line,
    required int column,
    required String detail,
  }) {
    return 'řádek $line, sloupec $column: $detail';
  }

  @override
  String get periodLoadNotAMapping =>
      'nejvyšší úroveň není mapování (řádky „klíč: hodnota“)';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'řádek $line: chybí pole „$field“';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'řádek $line: neplatné pole „$field“: $detail';
  }

  @override
  String get tagChipNoComment => 'Bez komentáře';

  @override
  String get topTagsTitle => 'Top štítky';

  @override
  String get topTagsTooltip =>
      'Výdaje podle #štítku v komentářích plateb: v tomto období a celkem za všechna období. Platba s více štítky se započítá celou částkou do každého z nich.';

  @override
  String get topTagsPeriodColumn => 'období';

  @override
  String get topTagsTotalColumn => 'celkem';

  @override
  String get commonCancel => 'Zrušit';

  @override
  String get commonSave => 'Uložit';

  @override
  String get commonAdd => 'Přidat';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Zadejte číslo, např. $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Chyba: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Období nebylo nalezeno.';

  @override
  String get categoryDetailCategoryNotFound => 'Kategorie nebyla nalezena.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Utraceno: $spent / Limit: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Přijato: $received / Očekáváno: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'Navíc: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Zbývá: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'zaplaceno $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'přijato $amount';
  }

  @override
  String get categoryDetailEdit => 'Upravit';

  @override
  String get categoryDetailRemove => 'Odebrat';

  @override
  String get categoryDetailRemovePlannedTitle => 'Odebrat plánovaný výdaj?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'Tím se odebere „$description“ i související skutečný záznam.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Odebrat příjem';

  @override
  String get categoryDetailRemoveExpense => 'Odebrat výdaj';

  @override
  String get categoryDetailAmountLabel => 'Částka';

  @override
  String get categoryDetailCommentLabel => 'Komentář / obchodník (nepovinné)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Plánované příjmy';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Plánované výdaje';

  @override
  String get categoryDetailActualIncomeTitle => 'Skutečné příjmy';

  @override
  String get categoryDetailActualSpendingTitle => 'Skutečné výdaje';

  @override
  String get categoryDetailNoPlannedIncomes => 'Žádné plánované příjmy.';

  @override
  String get categoryDetailNoPlannedExpenses => 'Žádné plánované výdaje.';

  @override
  String get categoryDetailNoActualIncome => 'Zatím žádné skutečné příjmy.';

  @override
  String get categoryDetailNoActualSpending => 'Zatím žádné skutečné výdaje.';

  @override
  String get budgetScalePerDayLeft => 'zbývá na den';

  @override
  String get budgetScaleAveragedPerDay => 'průměrně za den';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return 'plánováno $amount / den';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount / den';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount nad limit';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vychází z vašich posledních $count období.',
      few: 'Vychází z vašich posledních $count období.',
      one: 'Vychází z vašeho posledního $count období.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'bezpečně na nákup';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'obvyklý nákup $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'typický nákup';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'Limit $amount';
  }

  @override
  String get budgetScaleBudgetRow => 'Rozpočet';

  @override
  String get budgetScaleForecastRow => 'Prognóza';

  @override
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  }) {
    return 'Při tempu minulého období $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return 'přečerpáno o $amount';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return '$amount pod limitem';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Utraceno $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Drobné útraty zabraly ve vašich posledních $count obdobích až $share % rozpočtu.',
      few:
          'Drobné útraty zabraly ve vašich posledních $count obdobích až $share % rozpočtu.',
      one:
          'Drobné útraty zabraly ve vašem posledním $count období až $share % rozpočtu.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Drobné útraty $amount · $share % limitu';
  }

  @override
  String get budgetScaleReserveUsedUp =>
      'Rezerva na drobné útraty je vyčerpána';

  @override
  String budgetScaleShops({
    required String amount,
    required String trips,
    required String basket,
    required String cadence,
  }) {
    return 'Nákupy $amount = $trips × $basket · $cadence';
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
      other: 'jednou za $daysString dní',
      many: 'jednou za $daysString dne',
      few: 'jednou za $daysString dny',
      one: 'jednou denně',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'Zbývá $amount';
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
      other: '$purchases minulých nákupů',
      few: '$purchases minulých nákupů',
      one: '$purchases minulého nákupu',
    );
    return 'Zbývá $amount ≈ $count × $typical · podle $_temp0';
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
      other: '$purchases minulých nákupů',
      few: '$purchases minulých nákupů',
      one: '$purchases minulého nákupu',
    );
    return 'Zbývá $amount < 1 × $typical · podle $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Označit jako zaplacené';

  @override
  String get plannedPaymentTitleReceived => 'Označit jako přijaté';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Plánováno $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Zaplacená částka';

  @override
  String get plannedPaymentAmountReceived => 'Přijatá částka';

  @override
  String get plannedPaymentConfirmPaid => 'Označit jako zaplacené';

  @override
  String get plannedPaymentConfirmReceived => 'Označit jako přijaté';

  @override
  String get categoryEditorBackTooltip => 'Zpět na období';

  @override
  String get categoryEditorTitle => 'Správa kategorií';

  @override
  String get categoryEditorAddCategory => 'Přidat kategorii';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nastavených kategorií',
      few: '$count nastavené kategorie',
      one: '$count nastavená kategorie',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'Zatím žádné kategorie';

  @override
  String get categoryEditorEmptyHint => 'Začněte tlačítkem „Přidat kategorii“.';

  @override
  String get categoryEditorDeleteTitle => 'Smazat kategorii';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return 'Opravdu chcete smazat „$name“? Všechny plánované i zaznamenané výdaje v této kategorii budou ztraceny.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return 'Opravdu chcete smazat „$name“? Všechny plánované i zaznamenané příjmy v této kategorii budou ztraceny.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Smazat';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'Kategorie „$name“ byla smazána';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Povinné';

  @override
  String get categoryEditorBadgeOptional => 'Nepovinné';

  @override
  String get categoryEditorBadgeIncome => 'Příjem';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return 'limit $amount';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return 'očekáváno $amount';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'Denní rozpočet je zapnutý';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plánovaných výdajů',
      few: '$count plánované výdaje',
      one: '$count plánovaný výdaj',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plánovaných příjmů',
      few: '$count plánované příjmy',
      one: '$count plánovaný příjem',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Smazat kategorii';

  @override
  String get categoryDialogTitleEdit => 'Upravit kategorii';

  @override
  String get categoryDialogTitleNew => 'Nová kategorie';

  @override
  String get categoryDialogNameLabel => 'Název kategorie';

  @override
  String get categoryDialogNameHint => 'např. Potraviny, Nájem';

  @override
  String get categoryDialogDescriptionLabel => 'Popis (nepovinné)';

  @override
  String get categoryDialogLimitLabel => 'Limit výdajů (nepovinné)';

  @override
  String get categoryDialogExpectedLabel => 'Očekávaná částka (nepovinné)';

  @override
  String get categoryDialogLimitHint => 'např. 500,00';

  @override
  String get categoryDialogTypeLabel => 'Typ kategorie';

  @override
  String get categoryDialogTypeMandatory => 'Povinný výdaj';

  @override
  String get categoryDialogTypeOptional => 'Nepovinný výdaj';

  @override
  String get categoryDialogTypeIncome => 'Příjem';

  @override
  String get categoryDialogDailyAllowance => 'Denní rozpočet';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Zobrazovat u této kategorie rozpočet zbývající na den.';

  @override
  String get categoryDialogThresholdLabel => 'Práh velkého nákupu';

  @override
  String get categoryDialogThresholdHelper =>
      'Částky od této hodnoty výše se počítají jako nákup, nižší jako drobné útraty. Ponechte prázdné, pokud nechcete zobrazovat bezpečnou částku na nákup.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Navrženo podle vaší historie: $amount – částky od této hodnoty výše se počítají jako nákup, nižší jako drobné útraty. Ponechte prázdné, pokud nechcete zobrazovat bezpečnou částku na nákup.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'Kategorie „$name“ byla aktualizována';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'This category was removed elsewhere, so the change was not applied';

  @override
  String categoryDialogAdded({required String name}) {
    return 'Kategorie „$name“ byla přidána';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Období „$name“ bylo vytvořeno.';
  }

  @override
  String periodDialogNotCreated({
    required String name,
    required String reason,
  }) {
    return 'Period \"$name\" was not created: $reason';
  }

  @override
  String periodDialogRolledOver({required String name}) {
    return 'Úspěšně přeneseno do období $name.';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'Období „$name“ bylo aktualizováno.';
  }

  @override
  String get periodDialogStartDate => 'Datum začátku:';

  @override
  String get periodDialogEditTitle => 'Upravit období';

  @override
  String get periodDialogNameLabel => 'Název období';

  @override
  String get periodDialogEditPreviousEnds =>
      'Předchozí období skončí den před tímto datem začátku.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'Období tím změní své místo vůči jiným: $names. Období jdou po sobě podle data začátku, takže se může změnit pořadí v postranním panelu i aktuální období.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '„$name“';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest a $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'Vytvořit první období';

  @override
  String get periodDialogCreateFirstNameLabel =>
      'Název období (např. únor 2026)';

  @override
  String get periodDialogCurrencyLabel => 'Základní měna (např. EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'Datum konce se vypočítá automaticky: 30 dní od začátku, nebo do začátku dalšího období.';

  @override
  String get periodDialogCreateConfirm => 'Vytvořit';

  @override
  String get periodDialogGenerateTitle => 'Vygenerovat další období';

  @override
  String get periodDialogGenerateNameLabel =>
      'Název nového období (např. březen 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'Kategorie a opakované plánované platby se přenesou z období „$template“. Jednorázové platby a skutečné výdaje se nepřenášejí.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'Předchozí období automaticky skončí den před tímto datem začátku.';

  @override
  String get periodDialogGenerateConfirm => 'Vygenerovat';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': '$day. den v měsíci',
      'two': '$day. den v měsíci',
      'few': '$day. den v měsíci',
      'other': '$day. den v měsíci',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Upravit plánovaný výdaj';

  @override
  String get plannedExpenseTitleNew => 'Nový plánovaný výdaj';

  @override
  String get plannedExpenseDescriptionLabel => 'Popis';

  @override
  String get plannedExpenseDescriptionHint => 'např. Nájem, Pojištění';

  @override
  String get plannedExpenseAmountLabel => 'Částka';

  @override
  String get plannedExpenseAmountHint => 'např. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Datum splatnosti';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'Den v měsíci';

  @override
  String get plannedExpenseDueTypeExact => 'Přesné datum';

  @override
  String get plannedExpenseDayLabel => 'Den (1–31)';

  @override
  String get plannedExpenseDateLabel => 'Datum';

  @override
  String get plannedExpenseDatePlaceholder => 'Vyberte datum';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'Plánovaný výdaj „$description“ byl aktualizován';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Plánovaný výdaj „$description“ byl přidán';
  }

  @override
  String get statsTitle => 'Statistiky';

  @override
  String get statsNoPeriods =>
      'Zatím nejsou žádná období, která by šlo zobrazit v grafu.';

  @override
  String get statsAllPeriods => 'Všechna období';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Rozsah období';

  @override
  String get statsRangeFromTo => 'Od – do';

  @override
  String get statsRangeApply => 'Použít';

  @override
  String get statsSubjectAll => 'Vše (utraceno a vyděláno)';

  @override
  String get statsGroupTotals => 'CELKEM';

  @override
  String get statsGroupExpenses => 'VÝDAJE';

  @override
  String get statsGroupIncome => 'PŘÍJMY';

  @override
  String get statsGroupTags => 'ŠTÍTKY';

  @override
  String get statsSearchHint => 'Hledat…';

  @override
  String get statsLineSpent => 'Utraceno';

  @override
  String get statsLineEarned => 'Vyděláno';

  @override
  String get statsNoPeriodsInRange => 'V tomto rozsahu nejsou žádná období.';

  @override
  String get statsNothingRecorded =>
      'Pro vybrané položky není v tomto rozsahu nic zaznamenáno.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plateb',
      few: '$count platby',
      one: '$count platba',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'V tomto období není nic zaznamenáno.';

  @override
  String get statsPaymentsClose => 'Zavřít';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'limit  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return 'Zabezpečené připojení k serveru $host selhalo: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Server $host neodpověděl do $seconds s.',
      few: 'Server $host neodpověděl do $seconds s.',
      one: 'Server $host neodpověděl do $seconds s.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return 'Nepodařilo se spojit se serverem $host: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return 'Server $host odpověděl kódem $status, další pokus proběhne později.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub požádal FlatPlan o zpomalení, další pokus proběhne později.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab odmítl token. Nahraďte ho v nastavení úložiště.',
      'github': 'GitHub odmítl token. Nahraďte ho v nastavení úložiště.',
      'other': 'Server odmítl token. Nahraďte ho v nastavení úložiště.',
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
          'GitLab odmítl token: $reason. Nahraďte ho v nastavení úložiště.',
      'github':
          'GitHub odmítl token: $reason. Nahraďte ho v nastavení úložiště.',
      'other':
          'Server odmítl token: $reason. Nahraďte ho v nastavení úložiště.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return 'Certifikát serveru $host není důvěryhodný nebo se změnil. Označte ho jako důvěryhodný v nastavení úložiště.';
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
      'gitlab': 'Neočekávaná odpověď od GitLabu: $detail',
      'github': 'Neočekávaná odpověď od GitHubu: $detail',
      'other': 'Neočekávaná odpověď serveru: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab nevrátil ID blobu pro $path';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub přesměrovává na $location.',
      'other': 'Server přesměrovává na $location.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRedirectedNoLocation({
    required String provider,
    required int status,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub odpověděl HTTP $status, ale neuvedl, kam přesměrovává.',
      'other': 'Server odpověděl HTTP $status, ale neuvedl, kam přesměrovává.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return 'Repozitář $repository byl přejmenován na $newName. Vytvořte pro něj nové úložiště.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return 'Repozitář $repository byl přesunut. Vytvořte pro něj nové úložiště.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Repozitář $repository nebyl nalezen, nebo k němu token nemá přístup. Mohl být přejmenován nebo smazán.',
      'other':
          'Repozitář $repository nebyl nalezen. Mohl být přejmenován nebo smazán.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return 'Repozitář $repository už není ten, se kterým bylo toto úložiště vytvořeno. Vytvořte nové úložiště.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return 'Repozitář $repository je na GitHubu archivovaný, takže do něj nelze nic odeslat.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return 'Větev „$branch“ nebyla v repozitáři $repository nalezena.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '„$path“ je soubor, ne složka.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub vypsal obsah složky „$folder“ jen částečně, proto ji FlatPlan nebude synchronizovat.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab odmítl odeslání změn do větve „$branch“: $detail. Použijte jinou větev nebo token s rolí Maintainer.',
      'github':
          'GitHub odmítl odeslání změn do větve „$branch“: $detail. Zkontrolujte, že token má oprávnění Contents: Read and write a větev není chráněná.',
      'other':
          'Server odmítl odeslání změn do větve „$branch“: $detail. Zkontrolujte, že token má oprávnění write:repository a větev není chráněná.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'Data na serveru se během synchronizace neustále měnila, další pokus proběhne později.';

  @override
  String get syncProblemUnknown => 'Něco se pokazilo.';

  @override
  String get syncStatusSyncing => 'Synchronizace…';

  @override
  String get syncStatusOffline => 'Bez připojení';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count změn čeká na odeslání',
      few: '$count změny čekají na odeslání',
      one: '$count změna čeká na odeslání',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Synchronizace selhala';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Synchronizace selhala: $problem';
  }

  @override
  String get syncStatusNever => 'Zatím nesynchronizováno';

  @override
  String get syncStatusSyncedNow => 'Synchronizováno právě teď';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Synchronizováno před $minutes min',
      few: 'Synchronizováno před $minutes min',
      one: 'Synchronizováno před $minutes min',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Synchronizováno před $hours h',
      few: 'Synchronizováno před $hours h',
      one: 'Synchronizováno před $hours h',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Synchronizováno před $days dny',
      few: 'Synchronizováno před $days dny',
      one: 'Synchronizováno před $days dnem',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Vyžaduje pozornost';

  @override
  String get vaultSwitcherTooltip => 'Přepnout úložiště';

  @override
  String get vaultSwitcherManage => 'Spravovat úložiště…';

  @override
  String get vaultsDefaultName => 'Můj rozpočet';

  @override
  String get vaultsLastNotRemovable => 'Poslední úložiště nelze odebrat.';

  @override
  String get vaultAccessKindUnsupported =>
      'Tento typ úložiště není v této verzi podporován.';

  @override
  String get vaultAccessSecretMissing =>
      'Znovu se k tomuto úložišti přihlaste v jeho nastavení.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'Složku „$path“ nelze najít. Vyberte ji znovu v nastavení úložiště.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan nemohl otevřít „$path“: přístup byl odepřen. Vyberte složku znovu v nastavení úložiště.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan nemohl otevřít „$path“ ($detail). Vyberte složku znovu v nastavení úložiště.';
  }

  @override
  String get vaultAccessOpenFailed => 'Toto úložiště nelze otevřít.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'Toto úložiště nelze otevřít: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'Seznam úložišť se nepodařilo přečíst. Byl přesunut do $file a byl vytvořen nový seznam. Vaše soubory období zůstaly nedotčené.';
  }

  @override
  String get vaultBannerDismiss => 'Zavřít';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count změn čeká na synchronizaci.',
      few: '$count změny čekají na synchronizaci.',
      one: '$count změna čeká na synchronizaci.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Otevřít nastavení úložiště';

  @override
  String vaultRemoveTitle({required String name}) {
    return 'Odebrat „$name“?';
  }

  @override
  String get vaultRemoveBody =>
      'FlatPlan toto úložiště zapomene. Vaše soubory se nesmažou.';

  @override
  String get vaultRemoveConfirm => 'Odebrat';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return 'Úložiště „$name“ nelze odebrat: $detail';
  }

  @override
  String get vaultRemoveAction => 'Odebrat';

  @override
  String get vaultListTitle => 'Úložiště';

  @override
  String get vaultListNewVault => 'Nové úložiště';

  @override
  String get vaultListCurrent => 'Aktuální';

  @override
  String get vaultListNeedsAttention => 'Vyžaduje pozornost';

  @override
  String get vaultListSyncNow => 'Synchronizovat';

  @override
  String get vaultListEdit => 'Upravit';

  @override
  String get vaultKindLocal => 'Místní složka';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'Nepodporovaný typ ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'Platnost tokenu vypršela $date';
  }

  @override
  String get vaultKindTokenExpiresToday => 'Platnost tokenu vyprší dnes';

  @override
  String get vaultKindTokenExpiresTomorrow => 'Platnost tokenu vyprší zítra';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Platnost tokenu vyprší za $days dní',
      few: 'Platnost tokenu vyprší za $days dny',
      one: 'Platnost tokenu vyprší za $days den',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'Platnost tokenu vyprší $date';
  }

  @override
  String get vaultFormTitleNew => 'Nové úložiště';

  @override
  String get vaultFormTitleEdit => 'Upravit úložiště';

  @override
  String get vaultFormMissing => 'Toto úložiště už neexistuje.';

  @override
  String get vaultFormUnsupported =>
      'Tento typ úložiště není v této verzi podporován. Chcete-li ho otevřít, aktualizujte FlatPlan.';

  @override
  String get vaultFormSelectFolder => 'Vyberte složku úložiště';

  @override
  String get vaultFormFolderDefault =>
      'Uloženo v aplikaci, dokud nevyberete složku.';

  @override
  String get vaultFormChooseFolder => 'Vybrat složku…';

  @override
  String get vaultFormStoredOnDevice =>
      'Toto úložiště je uloženo v aplikaci na tomto zařízení.';

  @override
  String get connectAddressMissing => 'Nejdříve zadejte adresu serveru.';

  @override
  String get connectTokenMissing => 'Nejdříve zadejte přístupový token.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab tento token odmítl. Zkontrolujte ho a zkuste to znovu.',
      'github': 'GitHub tento token odmítl. Zkontrolujte ho a zkuste to znovu.',
      'other': 'Server tento token odmítl. Zkontrolujte ho a zkuste to znovu.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'Tento repozitář můžete číst, ale nemůžete do něj odesílat změny.';

  @override
  String get connectRepositoryArchived =>
      'Tento repozitář je archivovaný, takže do něj nelze nic odeslat.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Tento token může číst, ale ne zapisovat. Vytvořte token s oprávněním Contents: Read and write.',
      'other':
          'Tento token může číst, ale ne zapisovat. Vytvořte token s oprávněním Repository: Read and Write.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'Tento token typu classic nemá přístup k soukromým repozitářům. Tlačítkem níže vytvořte token typu fine-grained.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'Tento token typu legacy potřebuje rozsah „api“. Vytvořte nový token s tímto rozsahem, nebo token typu fine-grained s oprávněními uvedenými níže.';

  @override
  String connectNoGiteaApi({required String address}) {
    return 'Na adrese $address nebylo nalezeno API Gitea ani Forgejo. Zkontrolujte adresu.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'Server přesměrovává na $server. Použijte raději tuto adresu.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'Tento server používá verzi $version; FlatPlan vyžaduje Gitea nebo Forgejo 1.$minimumMinor či novější.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return 'Server $host odpověděl kódem $status. Zkuste to za chvíli znovu.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub požádal FlatPlan o zpomalení. Zkuste to za chvíli znovu.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Neočekávaná chyba: $detail';
  }

  @override
  String get connectFolderChecking => 'Kontrola složky…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nalezeno $count souborů období',
      few: 'Nalezeny $count soubory období',
      one: 'Nalezen $count soubor období',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'Zatím tu nejsou žádné soubory období, vytvoří se při první synchronizaci';

  @override
  String get connectFolderMissing =>
      'Složka nebyla nalezena, vytvoří se při první synchronizaci';

  @override
  String get connectFolderNewRepository =>
      'Nový repozitář, větev se vytvoří při první synchronizaci';

  @override
  String get connectFolderUnreadable => 'Složku nelze přečíst';

  @override
  String get connectListHintPublicRepository =>
      'Veřejný repozitář? Vložte owner/repo.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'Tento token nemá žádné soukromé repozitáře. Při vytváření tokenu nějaký vyberte v části Repository access, nebo vložte owner/repo.';

  @override
  String get remoteFormConnect => 'Připojit';

  @override
  String get remoteFormTokenStored => 'Token je uložen';

  @override
  String get remoteFormReplaceToken => 'Nahradit token';

  @override
  String get remoteFormConnected => 'Připojeno';

  @override
  String get remoteFormTokenVerified => 'Token ověřen';

  @override
  String get remoteFormHttpAllowed =>
      'Pro interní servery je povoleno i http://.';

  @override
  String get remoteFormTokenHelpTitle => 'Jak vytvořit token';

  @override
  String get remoteFormStepToken => 'Token';

  @override
  String get remoteFormStepRepository => 'Repozitář';

  @override
  String get remoteFormStepLocation => 'Umístění';

  @override
  String get remoteFormLocation => 'Umístění';

  @override
  String get remoteFormChangeLocationHint =>
      'Chcete-li použít jiný repozitář nebo složku, vytvořte nové úložiště.';

  @override
  String get remoteFormTrustedCertificate => 'Důvěryhodný certifikát';

  @override
  String get remoteFormTrustAgain => 'Znovu důvěřovat';

  @override
  String get remoteFormBranch => 'Větev';

  @override
  String get remoteFormBranchWillBeCreated =>
      'Vytvoří se při první synchronizaci';

  @override
  String get remoteFormRepository => 'Repozitář';

  @override
  String get remoteFormFolder => 'Složka';

  @override
  String get remoteFormFolderHelper => 'Prázdné pole znamená kořen repozitáře.';

  @override
  String get vaultFormName => 'Název';

  @override
  String get vaultFormNameRequired => 'Zadejte název úložiště.';

  @override
  String get vaultFormCreateVault => 'Vytvořit úložiště';

  @override
  String get remoteFormBack => 'Zpět';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'Úložiště nelze uložit: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'Uložený token nelze přečíst: $detail';
  }

  @override
  String get remoteFormTrustTitle => 'Důvěřovat tomuto certifikátu?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return 'Server $host předložil certifikát, kterému váš systém nedůvěřuje.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Předmět: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Přijat bude pouze přesně tento certifikát. Než mu začnete důvěřovat, porovnejte jeho otisk s otiskem uvedeným na svém serveru.';

  @override
  String get remoteFormTrustConfirm => 'Důvěřovat';

  @override
  String get gitlabFormSelfHosted => 'Instance na vlastním serveru';

  @override
  String get gitlabFormInstanceUrl => 'URL instance';

  @override
  String get gitlabFormProject => 'Projekt';

  @override
  String get gitlabFormProjectHint =>
      'Začněte psát pro vyhledání, nebo vložte group/repo';

  @override
  String get gitlabFormAvatarsForbidden =>
      'Loga projektů vyžadují u tokenu oprávnění Avatar: Read; místo nich se zobrazují iniciály.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (doporučeno)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. V části „Group and project access“ vyberte repozitář úložiště a udělte oprávnění Project: Read, Branch: Read, Repository: Read a Commit: Create; chcete-li vidět loga projektů, přidejte Avatar: Read. Na kartě User udělte Project: Read. Dostupné ve všech tarifech od verze GitLab 19.2.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Rozsah „api“. Nutný na instancích starších než GitLab 18.10. Správci mohou tokeny typu legacy po jimi zvoleném datu zablokovat; GitLab pak odpoví seznamem fine-grained oprávnění, která je třeba použít místo nich.';

  @override
  String get giteaFormServerUrl => 'URL serveru';

  @override
  String get giteaFormToken => 'Přístupový token';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'Připojeno k serveru $server';
  }

  @override
  String get giteaFormRepositoryHint =>
      'Začněte psát pro vyhledání, nebo vložte owner/repo';

  @override
  String get giteaFormPublicRepositoryHint =>
      'Veřejný repozitář? Zadejte jeho název nebo vložte owner/repo.';

  @override
  String get giteaFormTokenHelp =>
      'V User settings → Applications vygenerujte nový token. Pojmenujte ho, nastavte „Repository and organization access“ na „All“ (nebo, pokud to server nabízí, na repozitáře, které úložiště potřebuje) a oprávnění „repository“ nastavte na čtení i zápis. Nic dalšího není potřeba. Token se zobrazí jen jednou; zkopírujte si ho, než stránku opustíte.';

  @override
  String get githubFormCreateToken => 'Vytvořit token na GitHubu';

  @override
  String get githubFormConnected => 'Připojeno ke GitHubu';

  @override
  String get githubFormRepositoryHint => 'Filtrujte, nebo vložte owner/repo';

  @override
  String get githubFormTokenHelpTitle => 'Co token potřebuje';

  @override
  String get githubFormTokenHelp =>
      'V části „Repository access“ zvolte „Only select repositories“ a vyberte repozitář pro svůj rozpočet. „Contents: Read and write“ je už nastaveno. Platnost můžete změnit, až po „No expiration“. Stiskněte „Generate token“ a token vložte sem: GitHub ho zobrazí jen jednou.';

  @override
  String syncProblemS3KeyUnknown({required String accessKeyId}) {
    return 'The S3 server does not know the access key $accessKeyId. Replace it in the vault settings.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'The S3 server did not accept the signature of the access key $accessKeyId: the secret key is wrong, or a proxy changes the requests. Check the key in the vault settings.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'The access key may not list $location. Give it that permission, or check the key in the vault settings.',
      'read':
          'The access key may not read $location. Give it that permission, or check the key in the vault settings.',
      'write':
          'The access key may not write $location. Give it that permission, or check the key in the vault settings.',
      'other':
          'The access key may not delete $location. Give it that permission, or check the key in the vault settings.',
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
          'The access key may not list $location ($detail). Give it that permission, or check the key in the vault settings.',
      'read':
          'The access key may not read $location ($detail). Give it that permission, or check the key in the vault settings.',
      'write':
          'The access key may not write $location ($detail). Give it that permission, or check the key in the vault settings.',
      'other':
          'The access key may not delete $location ($detail). Give it that permission, or check the key in the vault settings.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'Bucket $bucket was not found. It may have been deleted, or the access key cannot see it.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Bucket $bucket is in region $region. Create a new vault with that region and its endpoint.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'The server sends bucket $bucket to another address. Check the endpoint and region, and create a new vault with the right ones.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return '$host refused the request because this device\'s clock is wrong. Correct the date and time, then sync again.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'The server listed $location only in part, so FlatPlan will not sync it. Check the server, or use a folder with fewer files.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'The marker file .flatplan-vault is gone from $location: the folder was emptied or replaced, a lifecycle rule expired its files, or the key now sees another bucket. FlatPlan will not sync it, so nothing is removed from this device. Turn off any lifecycle rule that expires the folder\'s files, then create a new vault for the folder.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return '$location now belongs to another vault: its marker file .flatplan-vault changed. FlatPlan will not sync it. Create a new vault for the folder.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return '$location is $megabytes MB, larger than any file FlatPlan writes. Move it out of the vault\'s folder.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return '$location is not a text file, so it cannot be a budget file. Move it out of the vault\'s folder.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'The server answered with $value instead of the folder\'s listing. Check the endpoint and addressing.',
      'otherBucket':
          'The server listed bucket $value instead of this vault\'s. Check the endpoint and addressing.',
      'otherPrefix':
          'The server listed another folder ($value) than the one asked for.',
      'noTruncationFlag':
          'The server\'s listing does not say whether more of it follows.',
      'entryIncomplete':
          'The server\'s listing has a file without a name, version or size.',
      'subfolderIncomplete':
          'The server\'s listing has a subfolder without a name.',
      'keyOutsideFolder':
          'The server\'s listing holds $value, which is outside the folder.',
      'probeObjectExists':
          'The server says a test file with a new random name already exists, so it cannot be trusted to refuse a write over a file.',
      'other': 'The server\'s answer cannot be read.',
    });
    return '$_temp0 FlatPlan does not sync with an answer it cannot trust.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Enter the endpoint first.',
      'region': 'Enter the region first.',
      'bucket': 'Enter the bucket name first.',
      'accessKeyId': 'Enter the access key ID first.',
      'secretAccessKey': 'Enter the secret access key first.',
      'other': 'Fill in every field first.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Enter the endpoint as https://host or https://host:port, with nothing after it.',
      'region':
          'A region has only letters, digits, dots, dashes and underscores, like eu-west-3.',
      'bucket':
          'A bucket name has only letters, digits, dots, dashes and underscores, and is not . or .. alone.',
      'folder': 'A folder name cannot be . or .. anywhere in its path.',
      'accessKeyId': 'An access key ID has no spaces or slashes.',
      'other': 'Check this field.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'Virtual-hosted style puts the bucket name in front of the server\'s host name, which an IP address or localhost cannot have. Choose path style.',
      'capitals':
          'Virtual-hosted style puts the bucket name into a host name, which cannot hold capital letters or underscores. Choose path style.',
      'other':
          'With dots in the bucket name, virtual-hosted style does not match the server\'s https certificate. Choose path style.',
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
          'The server does not know the access key ID $accessKeyId. Check it and try again.',
      'other':
          'The server did not accept the signature: the secret access key does not belong to $accessKeyId, or a proxy changes the requests. Check it and try again.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'A secure connection to $host failed ($detail). If the server does not use https, type the endpoint with http:// in front.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'This key can read the folder but not write to it. Give it permission to write and delete objects in the folder, or use another key.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'This key can read the folder but not write to it ($detail). Give it permission to write and delete objects in the folder, or use another key.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'This key can write to the folder but not delete from it, and FlatPlan needs both. The test left a file whose name starts with .flatplan-probe in the folder; FlatPlan ignores it, and you can delete it.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'This key can write to the folder but not delete from it ($detail), and FlatPlan needs both. The test left a file whose name starts with .flatplan-probe in the folder; FlatPlan ignores it, and you can delete it.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'This folder holds a .flatplan-vault file that FlatPlan did not write (it begins with “$detail”). Use another folder.';
  }

  @override
  String get connectS3OtherVault =>
      'This key reaches a different folder than the vault\'s: its .flatplan-vault file is missing or belongs to another vault. Use a key for this vault\'s bucket.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Bucket $bucket is in region $region. Enter that region, and that region\'s endpoint if the provider has one per region.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'The server sends bucket $bucket to another address. Check the endpoint and the region.';
  }

  @override
  String get vaultKindS3 => 'S3-compatible storage';

  @override
  String get s3FormEndpoint => 'Endpoint';

  @override
  String get s3FormRegion => 'Region';

  @override
  String get s3FormAddressing => 'Addressing';

  @override
  String get s3FormAddressingPath => 'Path style (endpoint/bucket)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Virtual-hosted style (bucket.endpoint)';

  @override
  String get s3FormBucket => 'Bucket';

  @override
  String get s3FormFolderHelper => 'Empty means the whole bucket.';

  @override
  String get s3FormAccessKeyId => 'Access key ID';

  @override
  String get s3FormSecretAccessKey => 'Secret access key';

  @override
  String get s3FormHelpTitle => 'Where to find these';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: the endpoint of the bucket\'s region, such as https://s3.eu-central-1.amazonaws.com. Use an IAM user\'s access key whose policy allows s3:ListBucket on the bucket for the prefix of the folder, and s3:GetObject, s3:PutObject and s3:DeleteObject on the folder\'s objects. Nothing else is needed.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: the endpoint is https://<account ID>.r2.cloudflarestorage.com and the region is auto. Create an R2 API token with Object Read & Write, limited to the bucket.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: the endpoint is https://s3.<region>.backblazeb2.com, as the bucket\'s page shows it. Create an application key limited to the bucket. B2 keeps every overwritten version of a file until a lifecycle rule removes them.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO and other servers of your own: usually path style, and the region the server is set up with.';

  @override
  String get s3FormHelpLifecycle =>
      'Never let a lifecycle rule expire the folder\'s files: it would delete budget files on every device, and FlatPlan notices only once the marker file .flatplan-vault is gone.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'The folder also holds $count other files, which will be synced too.',
      one: 'The folder also holds $count other file, which will be synced too.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'This server does not check for changes made at the same moment. Avoid editing the same period on two devices at once.';

  @override
  String get s3FormKeyStored => 'Key stored';

  @override
  String get s3FormReplaceKey => 'Replace key';

  @override
  String get s3FormChangeLocationHint =>
      'To use a different bucket or folder, create a new vault.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'path style',
      'other': 'virtual-hosted style',
    });
    return 'Region $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Could not read the stored key: $detail';
  }

  @override
  String wizardStepOf({
    required int number,
    required int count,
    required String label,
  }) {
    return 'Krok $number z $count: $label';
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
