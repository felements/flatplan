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
  String get dashboardCheckAgain => 'Zkontrolovat znovu';

  @override
  String get dashboardEmptyFolderHint =>
      'Pokud jste složku vyprázdnili záměrně, FlatPlan v ní může začít znovu.';

  @override
  String get dashboardUseEmptyFolder => 'Použít tuto složku tak, jak je';

  @override
  String get commonPlannedExceedsLimit => 'Plánované výdaje překračují limit';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'Plánované příjmy překračují očekávanou částku';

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
  String get categoryTilePlannedIncomeReceived => 'Plánovaný příjem: přijato';

  @override
  String get categoryTilePlannedIncomePending => 'Plánovaný příjem: čeká';

  @override
  String get categoryTilePlannedIncomeOverdue =>
      'Plánovaný příjem: po splatnosti';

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
      other: 'V úložišti je $count kopií souborů období',
      few: 'V úložišti jsou $count kopie souborů období',
      one: 'V úložišti je $count kopie souboru období',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'Zobrazit kopie';

  @override
  String get periodCopyListHintLocal =>
      'Každý z těchto souborů obsahuje druhou verzi některého období: vytvořil ho synchronizační program, nebo FlatPlan, když bylo období změněno na dvou místech současně. FlatPlan zobrazuje období z jeho hlavního souboru a kopie nikdy nemaže. Porovnejte každou kopii s obdobím, doplňte v aplikaci FlatPlan vše, co v něm chybí, a potom kopii smažte ze složky úložiště.';

  @override
  String get periodCopyListHintRemote =>
      'Každý z těchto souborů obsahuje druhou verzi některého období: FlatPlan ho vytvořil, když bylo období změněno na dvou místech současně. FlatPlan zobrazuje období z jeho hlavního souboru a kopie nikdy nemaže. Porovnejte každou kopii s obdobím, doplňte v aplikaci FlatPlan vše, co v něm chybí, a potom kopii smažte ze složky úložiště na serveru: z tohoto zařízení ji FlatPlan odstraní při příští synchronizaci.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Kopie období „$period“, změněná $copyChanged · FlatPlan zobrazuje soubor $mainFile, změněný $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Kopie obsahuje stejná data jako období: můžete ji smazat.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'Změny období „$period“ zatím nejsou uložené: $reason. FlatPlan změny uchovává a uloží je, jakmile to bude možné.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'složku úložiště „$path“ nelze najít';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 've složce úložiště „$path“ už nejsou žádné soubory období';
  }

  @override
  String get periodSaveReasonVaultUnavailable => 'úložiště nelze otevřít';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return 'Období „$period“ bylo změněno i jinde. Vaše verze je uložená, ta druhá je uchována v souboru $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return 'Období „$period“ bylo jinde změněno později než zde a zobrazuje se tato novější verze. Vaše změna je uchována v souboru $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return 'Soubor $mainFile nebylo možné přečíst nebo se neustále měnil, proto byla vaše změna období „$period“ uložena místo něj do souboru $file.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Změny období „$period“ se zatím nepodařilo uložit: $reason. FlatPlan změny uchovává a zkusí to znovu.';
  }

  @override
  String get periodSaveNotResponding =>
      'Složka úložiště neodpovídá. FlatPlan vaše změny uchovává a uloží je, jakmile složka odpoví.';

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
  String get categoryDetailRemovePlannedIncomeTitle =>
      'Odebrat plánovaný příjem?';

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
  String get categoryDetailIncomeCommentLabel => 'Komentář / zdroj (nepovinné)';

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
      'Tato kategorie byla odstraněna jinde, takže se změna neprovedla';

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
    return 'Období „$name“ nebylo vytvořeno: $reason';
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
  String get plannedIncomeTitleEdit => 'Upravit plánovaný příjem';

  @override
  String get plannedExpenseTitleNew => 'Nový plánovaný výdaj';

  @override
  String get plannedIncomeTitleNew => 'Nový plánovaný příjem';

  @override
  String get plannedExpenseDescriptionLabel => 'Popis';

  @override
  String get plannedExpenseDescriptionHint => 'např. Nájem, Pojištění';

  @override
  String get plannedIncomeDescriptionHint => 'např. Výplata, Prémie';

  @override
  String get plannedExpenseAmountLabel => 'Částka';

  @override
  String get plannedExpenseAmountHint => 'např. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Datum splatnosti';

  @override
  String get plannedIncomeDueDateTitle => 'Očekávané datum';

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
  String plannedIncomeUpdated({required String description}) {
    return 'Plánovaný příjem „$description“ byl aktualizován';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'Tento plánovaný výdaj byl odstraněn jinde, takže se změna neprovedla';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'Tento plánovaný příjem byl odstraněn jinde, takže se změna neprovedla';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Plánovaný výdaj „$description“ byl přidán';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'Plánovaný příjem „$description“ byl přidán';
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
  String statsChartTooltipExpected({required String amount}) {
    return 'očekáváno  $amount';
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
    return 'Ve složce úložiště „$path“ už nejsou žádné soubory období. Pokud je složka na disku nebo síťové jednotce, znovu tento disk nebo jednotku připojte.';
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
    return 'Server S3 nezná přístupový klíč $accessKeyId. Nahraďte ho v nastavení úložiště.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'Server S3 nepřijal podpis přístupového klíče $accessKeyId: tajný klíč je nesprávný, nebo požadavky mění proxy server. Zkontrolujte klíč v nastavení úložiště.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'Přístupový klíč nemá oprávnění vypsat obsah $location. Udělte mu toto oprávnění, nebo klíč zkontrolujte v nastavení úložiště.',
      'read':
          'Přístupový klíč nemá oprávnění číst $location. Udělte mu toto oprávnění, nebo klíč zkontrolujte v nastavení úložiště.',
      'write':
          'Přístupový klíč nemá oprávnění zapisovat do $location. Udělte mu toto oprávnění, nebo klíč zkontrolujte v nastavení úložiště.',
      'other':
          'Přístupový klíč nemá oprávnění smazat $location. Udělte mu toto oprávnění, nebo klíč zkontrolujte v nastavení úložiště.',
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
          'Přístupový klíč nemá oprávnění vypsat obsah $location ($detail). Udělte mu toto oprávnění, nebo klíč zkontrolujte v nastavení úložiště.',
      'read':
          'Přístupový klíč nemá oprávnění číst $location ($detail). Udělte mu toto oprávnění, nebo klíč zkontrolujte v nastavení úložiště.',
      'write':
          'Přístupový klíč nemá oprávnění zapisovat do $location ($detail). Udělte mu toto oprávnění, nebo klíč zkontrolujte v nastavení úložiště.',
      'other':
          'Přístupový klíč nemá oprávnění smazat $location ($detail). Udělte mu toto oprávnění, nebo klíč zkontrolujte v nastavení úložiště.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'Bucket $bucket nebyl nalezen. Mohl být smazán, nebo ho přístupový klíč nevidí.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Bucket $bucket je v regionu $region. Vytvořte nové úložiště s tímto regionem a jeho koncovým bodem.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'Server přesměrovává bucket $bucket na jinou adresu. Zkontrolujte koncový bod a region a vytvořte nové úložiště se správnými údaji.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return 'Server $host odmítl požadavek, protože hodiny tohoto zařízení jdou špatně. Opravte datum a čas a potom spusťte synchronizaci znovu.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'Server vypsal obsah umístění $location jen částečně, proto ho FlatPlan nebude synchronizovat. Zkontrolujte server, nebo použijte složku s menším počtem souborů.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'V umístění $location už není označovací soubor .flatplan-vault: složka byla vyprázdněna nebo nahrazena, její soubory smazalo pravidlo životního cyklu, nebo klíč teď vidí jiný bucket. FlatPlan tuto složku nebude synchronizovat, takže se z tohoto zařízení nic neodstraní. Vypněte všechna pravidla životního cyklu, která mažou soubory v této složce, a potom pro ni vytvořte nové úložiště.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return 'Umístění $location teď patří jinému úložišti: označovací soubor .flatplan-vault se v něm změnil. FlatPlan toto umístění nebude synchronizovat. Vytvořte pro tuto složku nové úložiště.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return 'Soubor $location má $megabytes MB, což je víc než kterýkoli soubor, který FlatPlan zapisuje. Přesuňte ho ze složky úložiště jinam.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return 'Soubor $location není textový, takže nemůže být souborem rozpočtu. Přesuňte ho ze složky úložiště jinam.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'Server místo výpisu složky vrátil $value. Zkontrolujte koncový bod a adresování.',
      'otherBucket':
          'Server vypsal bucket $value místo bucketu tohoto úložiště. Zkontrolujte koncový bod a adresování.',
      'otherPrefix':
          'Server vypsal jinou složku ($value), než o jakou FlatPlan požádal.',
      'noTruncationFlag':
          'Výpis ze serveru neuvádí, zda následuje jeho další část.',
      'entryIncomplete':
          'Ve výpisu ze serveru je soubor bez názvu, verze nebo velikosti.',
      'subfolderIncomplete': 'Ve výpisu ze serveru je podsložka bez názvu.',
      'keyOutsideFolder':
          'Ve výpisu ze serveru je $value, tedy položka mimo danou složku.',
      'probeObjectExists':
          'Server tvrdí, že testovací soubor s novým náhodným názvem už existuje, takže se nelze spolehnout, že odmítne přepsání souboru.',
      'other': 'Odpověď serveru nelze přečíst.',
    });
    return '$_temp0 FlatPlan nesynchronizuje na základě odpovědi, které nemůže důvěřovat.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Nejdříve zadejte koncový bod.',
      'region': 'Nejdříve zadejte region.',
      'bucket': 'Nejdříve zadejte název bucketu.',
      'accessKeyId': 'Nejdříve zadejte ID přístupového klíče.',
      'secretAccessKey': 'Nejdříve zadejte tajný přístupový klíč.',
      'other': 'Nejdříve vyplňte všechna pole.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Zadejte koncový bod ve tvaru https://host nebo https://host:port a nic dalšího za něj nepřidávejte.',
      'region':
          'Region obsahuje jen písmena, číslice, tečky, pomlčky a podtržítka, například eu-west-3.',
      'bucket':
          'Název bucketu obsahuje jen písmena, číslice, tečky, pomlčky a podtržítka; samotné . nebo .. použít nelze.',
      'folder': 'Název . nebo .. nesmí mít žádná složka v cestě.',
      'accessKeyId': 'ID přístupového klíče neobsahuje mezery ani lomítka.',
      'other': 'Zkontrolujte toto pole.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'Při volbě „Bucket v názvu hostitele“ stojí název bucketu před názvem hostitele serveru, což u IP adresy ani u názvu localhost není možné. Zvolte „Bucket v cestě“.',
      'capitals':
          'Při volbě „Bucket v názvu hostitele“ je název bucketu součástí názvu hostitele, který nemůže obsahovat velká písmena ani podtržítka. Zvolte „Bucket v cestě“.',
      'other':
          'Pokud jsou v názvu bucketu tečky, adresa při volbě „Bucket v názvu hostitele“ neodpovídá https certifikátu serveru. Zvolte „Bucket v cestě“.',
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
          'Server nezná ID přístupového klíče $accessKeyId. Zkontrolujte ho a zkuste to znovu.',
      'other':
          'Server nepřijal podpis: tajný přístupový klíč nepatří k ID $accessKeyId, nebo požadavky mění proxy server. Zkontrolujte klíč a zkuste to znovu.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'Zabezpečené připojení k serveru $host selhalo ($detail). Pokud server nepoužívá https, zadejte koncový bod s http:// na začátku.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'Tento klíč může složku číst, ale ne do ní zapisovat. Udělte mu oprávnění zapisovat a mazat objekty v této složce, nebo použijte jiný klíč.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'Tento klíč může složku číst, ale ne do ní zapisovat ($detail). Udělte mu oprávnění zapisovat a mazat objekty v této složce, nebo použijte jiný klíč.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'Tento klíč může do složky zapisovat, ale ne z ní mazat, a FlatPlan potřebuje obojí. Po testu zůstal ve složce soubor, jehož název začíná na .flatplan-probe; FlatPlan ho ignoruje a můžete ho smazat.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'Tento klíč může do složky zapisovat, ale ne z ní mazat ($detail), a FlatPlan potřebuje obojí. Po testu zůstal ve složce soubor, jehož název začíná na .flatplan-probe; FlatPlan ho ignoruje a můžete ho smazat.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'V této složce je soubor .flatplan-vault, který nezapsal FlatPlan (začíná na „$detail“). Použijte jinou složku.';
  }

  @override
  String get connectS3OtherVault =>
      'Tento klíč vede do jiné složky, než je složka úložiště: soubor .flatplan-vault v ní chybí, nebo patří jinému úložišti. Použijte klíč pro bucket tohoto úložiště.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Bucket $bucket je v regionu $region. Zadejte tento region, a pokud má poskytovatel pro každý region vlastní koncový bod, i koncový bod tohoto regionu.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'Server přesměrovává bucket $bucket na jinou adresu. Zkontrolujte koncový bod a region.';
  }

  @override
  String get vaultKindS3 => 'Úložiště kompatibilní s S3';

  @override
  String get s3FormEndpoint => 'Koncový bod';

  @override
  String get s3FormRegion => 'Region';

  @override
  String get s3FormAddressing => 'Adresování';

  @override
  String get s3FormAddressingPath => 'Bucket v cestě (koncový bod/bucket)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Bucket v názvu hostitele (bucket.koncový bod)';

  @override
  String get s3FormBucket => 'Bucket';

  @override
  String get s3FormFolderHelper => 'Prázdné pole znamená celý bucket.';

  @override
  String get s3FormAccessKeyId => 'ID přístupového klíče';

  @override
  String get s3FormSecretAccessKey => 'Tajný přístupový klíč';

  @override
  String get s3FormHelpTitle => 'Kde tyto údaje najdete';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: koncový bod regionu, ve kterém je bucket, například https://s3.eu-central-1.amazonaws.com. Použijte přístupový klíč uživatele IAM, jehož zásady povolují s3:ListBucket na bucketu pro prefix složky a s3:GetObject, s3:PutObject a s3:DeleteObject na objektech ve složce. Nic dalšího není potřeba.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: koncový bod je https://<ID účtu>.r2.cloudflarestorage.com a region je auto. Vytvořte token R2 API s oprávněním Object Read & Write, omezený na tento bucket.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: koncový bod je https://s3.<region>.backblazeb2.com, jak ho uvádí stránka bucketu. Vytvořte aplikační klíč omezený na tento bucket. B2 uchovává každou přepsanou verzi souboru, dokud ji neodstraní pravidlo životního cyklu.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO a další vlastní servery: obvykle „Bucket v cestě“ a region, se kterým je server nastavený.';

  @override
  String get s3FormHelpLifecycle =>
      'Nikdy nenechte pravidlo životního cyklu mazat soubory v této složce: smazalo by soubory rozpočtu na všech zařízeních a FlatPlan si toho všimne, až když zmizí označovací soubor .flatplan-vault.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ve složce je i $count dalších souborů, které se budou také synchronizovat.',
      few:
          'Ve složce jsou i $count další soubory, které se budou také synchronizovat.',
      one:
          'Ve složce je i $count další soubor, který se bude také synchronizovat.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'Tento server nekontroluje změny provedené ve stejném okamžiku. Vyhněte se úpravám téhož období na dvou zařízeních současně.';

  @override
  String get s3FormKeyStored => 'Klíč je uložen';

  @override
  String get s3FormReplaceKey => 'Nahradit klíč';

  @override
  String get s3FormChangeLocationHint =>
      'Chcete-li použít jiný bucket nebo složku, vytvořte nové úložiště.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'bucket v cestě',
      'other': 'bucket v názvu hostitele',
    });
    return 'Region $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Uložený klíč nelze přečíst: $detail';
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
      'Server odmítl uživatelské jméno nebo heslo aplikace. Nahraďte je v nastavení úložiště.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'Složka $folder na serveru není. Pokud je na disku, který není připojený, disk připojte.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'Ve složce už není označovací soubor tohoto úložiště $marker. Pokud je složka na disku, který není připojený, disk připojte. Jinak otevřete nastavení úložiště a složku zkontrolujte; úložiště neodebírejte, jsou v něm změny, které ještě nebyly synchronizovány.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'Server neuvedl verzi (ETag) souboru $name, takže ho FlatPlan nemůže bezpečně synchronizovat.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          'Soubor $name není textový. Přesuňte ho ze složky úložiště jinam.',
      'tooLarge':
          'Soubor $name je větší než 4 MB. Přesuňte ho ze složky úložiště jinam.',
      'other':
          'FlatPlan nemůže uložit soubor s názvem $name. Přejmenujte ho na serveru.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'Server odmítl změnit soubory v této složce (HTTP $status). Zkontrolujte, že do ní účet smí zapisovat.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'Na serveru už pro tuto složku není místo.';

  @override
  String get connectWebDavAddressMissing => 'Nejdříve zadejte adresu složky.';

  @override
  String get connectWebDavUserMissing => 'Zadejte uživatelské jméno.';

  @override
  String get connectWebDavPasswordMissing => 'Zadejte heslo aplikace.';

  @override
  String get connectWebDavAddressInvalid =>
      'Toto není adresa složky. Na začátek napište https:// a název serveru.';

  @override
  String get connectWebDavCredentialsRejected =>
      'Server toto uživatelské jméno nebo heslo aplikace odmítl. Zkontrolujte je a zkuste to znovu.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'Na adrese $address neodpovídá žádná složka WebDAV. Zkontrolujte adresu.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'Tato adresa přesměrovává na $location.';
  }

  @override
  String get connectWebDavUseAddress => 'Použít tuto adresu';

  @override
  String get connectWebDavReadOnly =>
      'Tento účet může složku číst, ale nemůže v ní měnit soubory.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'Server přepíše i soubor, který už existuje. FlatPlan se s tímto serverem nemůže bezpečně synchronizovat.',
      'ignoresIfMatch':
          'Server při změně souboru nebere ohled na verze souborů. FlatPlan se s tímto serverem nemůže bezpečně synchronizovat.',
      'hidesDotFiles':
          'Server nevypisuje soubory, jejichž název začíná tečkou. FlatPlan se s tímto serverem nemůže bezpečně synchronizovat.',
      'noVersions':
          'Server neuvádí verze souborů (ETags). FlatPlan se s tímto serverem nemůže bezpečně synchronizovat.',
      'weakVersions':
          'Server uvádí jen nespolehlivé verze souborů, často proto, že jeho hodiny jdou pozadu. FlatPlan se s tímto serverem nemůže bezpečně synchronizovat.',
      'tagsDiffer':
          'Server uvádí pro tentýž soubor různé verze. FlatPlan se s tímto serverem nemůže bezpečně synchronizovat.',
      'other':
          'Server odmítá změnit soubor, i když jde o jeho aktuální verzi. FlatPlan se s tímto serverem nemůže bezpečně synchronizovat.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'Neexistuje ani složka $parent. Zkontrolujte adresu.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'V této složce není označovací soubor tohoto úložiště. Použijte účet, se kterým bylo úložiště vytvořeno.';

  @override
  String get webDavFormAddress => 'Adresa složky';

  @override
  String get webDavFormAddressHelpTitle => 'Kde adresu najdete';

  @override
  String get webDavFormAddressHelp =>
      'V Nextcloudu otevřete „Files“ a vlevo dole zvolte „Files settings“. Zkopírujte „WebDAV URL“ a na konec přidejte název složky, například …/remote.php/dav/files/alice/Budget. Na jiných serverech použijte úplnou adresu WebDAV dané složky.';

  @override
  String get webDavFormUserName => 'Uživatelské jméno';

  @override
  String get webDavFormPassword => 'Heslo aplikace';

  @override
  String get webDavFormPasswordHelpTitle => 'Jak vytvořit heslo aplikace';

  @override
  String get webDavFormPasswordHelp =>
      'V Nextcloudu otevřete „Personal settings“ a potom „Security“. V části „Devices & sessions“ zadejte název aplikace a zvolte „Create new app password“; použijte přihlašovací jméno a heslo, které se zobrazí. Na jiných serverech použijte své heslo, nebo heslo aplikace, pokud ho server nabízí.';

  @override
  String get webDavFormStepSignIn => 'Přihlášení';

  @override
  String get webDavFormStepVault => 'Úložiště';

  @override
  String get webDavFormSignedIn => 'přihlášeno';

  @override
  String webDavFolderPeriodFiles({required int count}) {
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
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count dalších souborů .yaml nebo .md, které se budou také synchronizovat',
      few:
          '$count další soubory .yaml nebo .md, které se budou také synchronizovat',
      one:
          '$count další soubor .yaml nebo .md, který se bude také synchronizovat',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'Tato složka je prázdná.';

  @override
  String get webDavFolderMissing => 'Tato složka zatím neexistuje.';

  @override
  String get webDavFormCreateFolder => 'Vytvořit složku';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan nemohl odstranit své testovací soubory $names. Můžete je smazat.',
      few:
          'FlatPlan nemohl odstranit své testovací soubory $names. Můžete je smazat.',
      one:
          'FlatPlan nemohl odstranit svůj testovací soubor $names. Můžete ho smazat.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'Heslo aplikace je uloženo.';

  @override
  String get webDavFormReplacePassword => 'Nahradit heslo';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'Uložené heslo nelze přečíst: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'Chcete-li použít jinou složku, vytvořte nové úložiště.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'Server stále uvádí jen nespolehlivou verzi souboru $name, často proto, že jeho hodiny jdou pozadu. FlatPlan to později zkusí znovu.';
  }

  @override
  String get webDavFormCheckFolder => 'Zkontrolovat složku';

  @override
  String get webDavFormMarkerFound =>
      'Ve složce je označovací soubor tohoto úložiště.';

  @override
  String get webDavFormMarkerMissing =>
      'Ve složce není označovací soubor tohoto úložiště.';

  @override
  String get webDavFormUseFolder => 'Použít tuto složku pro toto úložiště';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan porovná všechny soubory tohoto úložiště s touto složkou: soubory, které jsou jen na jedné straně, zkopíruje na druhou, a kde se obě strany liší, zachová obě verze.';

  @override
  String get webDavFormFolderTaken =>
      'Uložením se tato složka znovu stane složkou úložiště.';
}
