// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get languageName => 'Slovenčina';

  @override
  String get shellNavToday => 'Dnes';

  @override
  String get shellNavStats => 'Štatistiky';

  @override
  String get shellNextPeriod => 'Ďalšie obdobie';

  @override
  String get shellNavSettings => 'Nastavenia';

  @override
  String get settingsTitle => 'Nastavenia';

  @override
  String get settingsVaultTitle => 'Úložisko';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Chyba pri otváraní úložiska: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return 'Úložisko: $kind';
  }

  @override
  String get settingsVaultHint =>
      'Úložisko je priečinok so súbormi období. Úložiská môžete prepnúť alebo spravovať v dolnej časti bočného panela.';

  @override
  String get settingsManageVaults => 'Spravovať úložiská';

  @override
  String get settingsLanguageTitle => 'Jazyk';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'Podľa systému ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan používa jazyk systému, kým si tu nevyberiete iný.';

  @override
  String get settingsAiTitle => 'Údaje na analýzy pomocou AI';

  @override
  String get settingsAiStatsToggle => 'Generovať štatistiky aktuálneho obdobia';

  @override
  String get settingsAiStatsHint =>
      'Pri každej zmene zapíše vedľa vašich súborov období snímku current_stats.md pripravenú na analýzu výdavkov pomocou AI. Vypnutím sa súbor odstráni.';

  @override
  String get settingsTrackingTitle => 'Aktívne sledovanie';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Aktuálne obdobie: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Základná mena: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Počet kategórií: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'Nenašlo sa žiadne aktívne obdobie.';

  @override
  String get settingsNoPeriodHint =>
      'Ak chcete začať sledovať rozpočet, vygenerujte alebo načítajte šablónu obdobia.';

  @override
  String get settingsAboutTitle => 'O aplikácii';

  @override
  String get settingsAboutDescription =>
      'FlatPlan je aplikácia na správu rozpočtu, ktorá pracuje predovšetkým lokálne.';

  @override
  String settingsVersion({required String version}) {
    return 'Verzia: $version';
  }

  @override
  String get settingsLicenses => 'Licencie open source';

  @override
  String get dashboardGreetingMorning => 'Dobré ráno';

  @override
  String get dashboardGreetingAfternoon => 'Dobré popoludnie';

  @override
  String get dashboardGreetingEvening => 'Dobrý večer';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Naposledy upravené $date';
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
      other: 'zostáva $count dní',
      few: 'zostávajú $count dni',
      one: 'zostáva $count deň',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      few: '$count dni',
      one: '$count deň',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Akcie obdobia';

  @override
  String get dashboardEditPeriod => 'Upraviť obdobie';

  @override
  String get dashboardManageCategories => 'Spravovať kategórie';

  @override
  String get dashboardBudgetTitle => 'Celkový rozpočet (plán)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return 'z $amount';
  }

  @override
  String get dashboardBudgetTooltip =>
      'Vaše celkové plánované výdavky v porovnaní s plánovaným príjmom. Farby ukazujú bezpečnostnú rezervu vášho plánovaného rozpočtu.';

  @override
  String get dashboardSpentTitle => 'Celkovo minuté (skutočnosť)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return 'oproti príjmu $amount';
  }

  @override
  String get dashboardSpentTooltip =>
      'Vaše doterajšie skutočné celkové výdavky v porovnaní so skutočne prijatým príjmom. Farby ukazujú vašu aktuálnu bezpečnostnú rezervu vo výdavkoch.';

  @override
  String get dashboardOverBudgetTitle => 'Prečerpané';

  @override
  String get dashboardOverBudgetNone => 'všetky kategórie v rámci limitu';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$over z $total kategórií nad limitom',
      few: '$over z $total kategórií nad limitom',
      one: '$over z $total kategórie nad limitom',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'O koľko ste prekročili plán: súčet toho, čo každá kategória minula nad svoj vlastný limit. Kategórie, ktoré sú stále pod svojím limitom, to nevyrovnávajú, takže ide o peniaze, ktoré ste museli nájsť nad rámec plánu.';

  @override
  String get dashboardFreeMoneyTitle => 'Voľné peniaze';

  @override
  String get dashboardFreeMoneySubtitle =>
      'skutočný príjem – plánované výdavky';

  @override
  String get dashboardFreeMoneyTooltip =>
      'Absolútne voľný zostatok, ktorý máte práve teraz k dispozícii. Vypočíta sa ako skutočne prijatý príjem mínus celkové plánované výdavky potrebné na obdobie.';

  @override
  String get dashboardSectionMandatory => 'Povinné výdavky';

  @override
  String get dashboardSectionOptional => 'Nepovinné výdavky';

  @override
  String get dashboardSectionIncomes => 'Príjmy';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'približne raz za $days dní',
      few: 'približne raz za $days dni',
      one: 'približne raz denne',
    );
    return 'zvyčajne $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'priemerne $rate/deň – smeruje k prečerpaniu o $overshoot';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'priemerne $rate/deň – v rámci rozpočtu';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'priemerne $average/deň z plánovaných $planned/deň';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'priemerne $average/deň';
  }

  @override
  String get dashboardSyncAttention =>
      'Synchronizácia vyžaduje vašu pozornosť.';

  @override
  String get dashboardWelcomeTitle => 'Vitajte v aplikácii FlatPlan';

  @override
  String get dashboardNoPeriod =>
      'Nenašlo sa žiadne aktívne sledované obdobie.';

  @override
  String get dashboardCreateFirstPeriod => 'Vytvoriť prvé obdobie';

  @override
  String get dashboardVaultUnavailable => 'Úložisko nie je dostupné';

  @override
  String get dashboardOpenVaultSettings => 'Otvoriť nastavenia úložiska';

  @override
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit => 'Plánované výdavky prekračujú limit';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return 'zostáva $amount / deň';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount bezpečne na nákup';
  }

  @override
  String get categoryTilePlannedCompleted => 'Plánovaný výdavok: vybavený';

  @override
  String get categoryTilePlannedPending => 'Plánovaný výdavok: čakajúci';

  @override
  String get categoryTilePlannedOverdue => 'Plánovaný výdavok: po splatnosti';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nepodarilo sa načítať $count súborov období',
      few: 'Nepodarilo sa načítať $count súbory období',
      one: 'Nepodarilo sa načítať $count súbor obdobia',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'Zobraziť podrobnosti';

  @override
  String get periodLoadListHint =>
      'Tieto súbory sú v priečinku období, ale nepodarilo sa ich načítať. Zostali nedotknuté – opravte ich alebo odstráňte a reštartujte aplikáciu.';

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
    return 'riadok $line, stĺpec $column: $detail';
  }

  @override
  String get periodLoadNotAMapping =>
      'najvyššia úroveň nie je mapovanie (kľúč: hodnota)';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'riadok $line: chýba pole „$field“';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'riadok $line: neplatné pole „$field“: $detail';
  }

  @override
  String get tagChipNoComment => 'Bez komentára';

  @override
  String get topTagsTitle => 'Top štítky';

  @override
  String get topTagsTooltip =>
      'Výdavky podľa #štítkov v komentároch k platbám: v tomto období a celkovo vo všetkých obdobiach. Platba s viacerými štítkami sa započíta v plnej výške pod každým z nich.';

  @override
  String get topTagsPeriodColumn => 'obdobie';

  @override
  String get topTagsTotalColumn => 'spolu';

  @override
  String get commonCancel => 'Zrušiť';

  @override
  String get commonSave => 'Uložiť';

  @override
  String get commonAdd => 'Pridať';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Zadajte číslo, napr. $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Chyba: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Obdobie sa nenašlo.';

  @override
  String get categoryDetailCategoryNotFound => 'Kategória sa nenašla.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Minuté: $spent / Limit: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Prijaté: $received / Očakávané: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'Navyše: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Zostáva: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'zaplatené $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'prijaté $amount';
  }

  @override
  String get categoryDetailEdit => 'Upraviť';

  @override
  String get categoryDetailRemove => 'Odstrániť';

  @override
  String get categoryDetailRemovePlannedTitle => 'Odstrániť plánovaný výdavok?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'Týmto sa odstráni „$description“ aj prípadný prepojený skutočný záznam.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Odstrániť príjem';

  @override
  String get categoryDetailRemoveExpense => 'Odstrániť výdavok';

  @override
  String get categoryDetailAmountLabel => 'Suma';

  @override
  String get categoryDetailCommentLabel => 'Komentár / obchodník (nepovinné)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Plánované príjmy';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Plánované výdavky';

  @override
  String get categoryDetailActualIncomeTitle => 'Skutočné príjmy';

  @override
  String get categoryDetailActualSpendingTitle => 'Skutočné výdavky';

  @override
  String get categoryDetailNoPlannedIncomes => 'Žiadne plánované príjmy.';

  @override
  String get categoryDetailNoPlannedExpenses => 'Žiadne plánované výdavky.';

  @override
  String get categoryDetailNoActualIncome => 'Zatiaľ žiadne skutočné príjmy.';

  @override
  String get categoryDetailNoActualSpending =>
      'Zatiaľ žiadne skutočné výdavky.';

  @override
  String get budgetScalePerDayLeft => 'zostáva na deň';

  @override
  String get budgetScaleAveragedPerDay => 'priemerne na deň';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return 'plánované $amount / deň';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount / deň';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount nad limitom';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Na základe vašich posledných $count období.',
      few: 'Na základe vašich posledných $count období.',
      one: 'Na základe vášho posledného $count obdobia.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'bezpečne na nákup';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'zvyčajný nákup $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'typická platba';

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
    return 'Pri tempe minulého obdobia $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return 'prečerpané o $amount';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return '$amount pod limitom';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Minuté $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'V posledných $count obdobiach zabrali drobné výdavky až $share % rozpočtu.',
      few:
          'V posledných $count obdobiach zabrali drobné výdavky až $share % rozpočtu.',
      one:
          'V poslednom $count období zabrali drobné výdavky až $share % rozpočtu.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Drobné výdavky $amount · $share % limitu';
  }

  @override
  String get budgetScaleReserveUsedUp =>
      'Rezerva na drobné výdavky je vyčerpaná';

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
      other: 'raz za $daysString dní',
      many: 'raz za $daysString dňa',
      few: 'raz za $daysString dni',
      one: 'raz denne',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'Zostáva $amount';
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
      other: '$purchases minulých platieb',
      few: '$purchases minulých platieb',
      one: '$purchases minulej platby',
    );
    return 'Zostáva $amount ≈ $count × $typical · z $_temp0';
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
      other: '$purchases minulých platieb',
      few: '$purchases minulých platieb',
      one: '$purchases minulej platby',
    );
    return 'Zostáva $amount < 1 × $typical · z $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Označiť ako zaplatené';

  @override
  String get plannedPaymentTitleReceived => 'Označiť ako prijaté';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Plánované $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Zaplatená suma';

  @override
  String get plannedPaymentAmountReceived => 'Prijatá suma';

  @override
  String get plannedPaymentConfirmPaid => 'Označiť ako zaplatené';

  @override
  String get plannedPaymentConfirmReceived => 'Označiť ako prijaté';

  @override
  String get categoryEditorBackTooltip => 'Späť na obdobie';

  @override
  String get categoryEditorTitle => 'Správa kategórií';

  @override
  String get categoryEditorAddCategory => 'Pridať kategóriu';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nastavených kategórií',
      few: '$count nastavené kategórie',
      one: '$count nastavená kategória',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'Zatiaľ žiadne kategórie';

  @override
  String get categoryEditorEmptyHint => 'Začnite tlačidlom „Pridať kategóriu“.';

  @override
  String get categoryEditorDeleteTitle => 'Vymazať kategóriu';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return 'Naozaj chcete vymazať „$name“? Všetky plánované a zaznamenané výdavky v tejto kategórii sa stratia.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return 'Naozaj chcete vymazať „$name“? Všetky plánované a zaznamenané príjmy v tejto kategórii sa stratia.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Vymazať';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'Kategória „$name“ bola vymazaná';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Povinné';

  @override
  String get categoryEditorBadgeOptional => 'Nepovinné';

  @override
  String get categoryEditorBadgeIncome => 'Príjem';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return 'limit $amount';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return 'očakávané $amount';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'Denný rozpočet je zapnutý';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plánovaných výdavkov',
      few: '$count plánované výdavky',
      one: '$count plánovaný výdavok',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plánovaných príjmov',
      few: '$count plánované príjmy',
      one: '$count plánovaný príjem',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Vymazať kategóriu';

  @override
  String get categoryDialogTitleEdit => 'Upraviť kategóriu';

  @override
  String get categoryDialogTitleNew => 'Nová kategória';

  @override
  String get categoryDialogNameLabel => 'Názov kategórie';

  @override
  String get categoryDialogNameHint => 'napr. Potraviny, Nájom';

  @override
  String get categoryDialogDescriptionLabel => 'Popis (nepovinné)';

  @override
  String get categoryDialogLimitLabel => 'Limit výdavkov (nepovinné)';

  @override
  String get categoryDialogExpectedLabel => 'Očakávaná suma (nepovinné)';

  @override
  String get categoryDialogLimitHint => 'napr. 500,00';

  @override
  String get categoryDialogTypeLabel => 'Typ kategórie';

  @override
  String get categoryDialogTypeMandatory => 'Povinný výdavok';

  @override
  String get categoryDialogTypeOptional => 'Nepovinný výdavok';

  @override
  String get categoryDialogTypeIncome => 'Príjem';

  @override
  String get categoryDialogDailyAllowance => 'Denný rozpočet';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Zobrazí zostávajúci rozpočet na deň pre túto kategóriu.';

  @override
  String get categoryDialogThresholdLabel => 'Hranica veľkého nákupu';

  @override
  String get categoryDialogThresholdHelper =>
      'Sumy od tejto hranice vyššie sa počítajú ako nákup, nižšie sumy ako drobné výdavky. Ak pole necháte prázdne, bezpečná suma na nákup sa nezobrazí.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Navrhnuté podľa vašej histórie: $amount – sumy od tejto hranice vyššie sa počítajú ako nákup, nižšie sumy ako drobné výdavky. Ak pole necháte prázdne, bezpečná suma na nákup sa nezobrazí.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'Kategória „$name“ bola aktualizovaná';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'This category was removed elsewhere, so the change was not applied';

  @override
  String categoryDialogAdded({required String name}) {
    return 'Kategória „$name“ bola pridaná';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Obdobie „$name“ bolo vytvorené.';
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
    return 'Prechod na obdobie $name prebehol úspešne.';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'Obdobie „$name“ bolo aktualizované.';
  }

  @override
  String get periodDialogStartDate => 'Dátum začiatku:';

  @override
  String get periodDialogEditTitle => 'Upraviť obdobie';

  @override
  String get periodDialogNameLabel => 'Názov obdobia';

  @override
  String get periodDialogEditPreviousEnds =>
      'Predchádzajúce obdobie sa skončí deň pred týmto dátumom začiatku.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'Obdobie tým zmení svoje miesto voči iným: $names. Obdobia nasledujú v poradí podľa dátumu začiatku, takže poradie v bočnom paneli aj aktuálne obdobie sa môžu zmeniť.';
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
  String get periodDialogCreateFirstTitle => 'Vytvoriť prvé obdobie';

  @override
  String get periodDialogCreateFirstNameLabel =>
      'Názov obdobia (napr. február 2026)';

  @override
  String get periodDialogCurrencyLabel => 'Základná mena (napr. EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'Dátum konca sa vypočíta automaticky: 30 dní od začiatku alebo do začiatku ďalšieho obdobia.';

  @override
  String get periodDialogCreateConfirm => 'Vytvoriť';

  @override
  String get periodDialogGenerateTitle => 'Vygenerovať ďalšie obdobie';

  @override
  String get periodDialogGenerateNameLabel =>
      'Názov nového obdobia (napr. marec 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'Kategórie a opakované plánované platby sa prenesú z obdobia „$template“. Jednorazové platby a zaznamenané výdavky sa neprenášajú.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'Predchádzajúce obdobie sa automaticky skončí deň pred týmto dátumom začiatku.';

  @override
  String get periodDialogGenerateConfirm => 'Vygenerovať';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': '$day. deň v mesiaci',
      'two': '$day. deň v mesiaci',
      'few': '$day. deň v mesiaci',
      'other': '$day. deň v mesiaci',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Upraviť plánovaný výdavok';

  @override
  String get plannedExpenseTitleNew => 'Nový plánovaný výdavok';

  @override
  String get plannedExpenseDescriptionLabel => 'Popis';

  @override
  String get plannedExpenseDescriptionHint => 'napr. Nájom, Poistenie';

  @override
  String get plannedExpenseAmountLabel => 'Suma';

  @override
  String get plannedExpenseAmountHint => 'napr. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Dátum splatnosti';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'Deň v mesiaci';

  @override
  String get plannedExpenseDueTypeExact => 'Presný dátum';

  @override
  String get plannedExpenseDayLabel => 'Deň (1 – 31)';

  @override
  String get plannedExpenseDateLabel => 'Dátum';

  @override
  String get plannedExpenseDatePlaceholder => 'Vyberte dátum';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'Plánovaný výdavok „$description“ bol aktualizovaný';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Plánovaný výdavok „$description“ bol pridaný';
  }

  @override
  String get statsTitle => 'Štatistiky';

  @override
  String get statsNoPeriods =>
      'Zatiaľ nie sú žiadne obdobia na zobrazenie v grafe.';

  @override
  String get statsAllPeriods => 'Všetky obdobia';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Rozsah období';

  @override
  String get statsRangeFromTo => 'Od – do';

  @override
  String get statsRangeApply => 'Použiť';

  @override
  String get statsSubjectAll => 'Všetko (minuté a zarobené)';

  @override
  String get statsGroupTotals => 'CELKOVO';

  @override
  String get statsGroupExpenses => 'VÝDAVKY';

  @override
  String get statsGroupIncome => 'PRÍJMY';

  @override
  String get statsGroupTags => 'ŠTÍTKY';

  @override
  String get statsSearchHint => 'Hľadať…';

  @override
  String get statsLineSpent => 'Minuté';

  @override
  String get statsLineEarned => 'Zarobené';

  @override
  String get statsNoPeriodsInRange => 'V tomto rozsahu nie sú žiadne obdobia.';

  @override
  String get statsNothingRecorded =>
      'Pre tieto položky nie je v tomto rozsahu nič zaznamenané.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count platieb',
      few: '$count platby',
      one: '$count platba',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'V tomto období nie je nič zaznamenané.';

  @override
  String get statsPaymentsClose => 'Zavrieť';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'limit  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return 'Nepodarilo sa nadviazať zabezpečené pripojenie k serveru $host: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Server $host neodpovedal do $seconds s.',
      few: 'Server $host neodpovedal do $seconds s.',
      one: 'Server $host neodpovedal do $seconds s.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return 'Nepodarilo sa spojiť so serverom $host: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return 'Server $host odpovedal kódom $status; pokus sa zopakuje neskôr.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub požiadal FlatPlan o spomalenie; pokus sa zopakuje neskôr.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab odmietol token. Nahraďte ho v nastaveniach úložiska.',
      'github': 'GitHub odmietol token. Nahraďte ho v nastaveniach úložiska.',
      'other': 'Server odmietol token. Nahraďte ho v nastaveniach úložiska.',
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
          'GitLab odmietol token: $reason. Nahraďte ho v nastaveniach úložiska.',
      'github':
          'GitHub odmietol token: $reason. Nahraďte ho v nastaveniach úložiska.',
      'other':
          'Server odmietol token: $reason. Nahraďte ho v nastaveniach úložiska.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return 'Certifikát servera $host nie je dôveryhodný alebo sa zmenil. Označte ho za dôveryhodný v nastaveniach úložiska.';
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
      'gitlab': 'Neočakávaná odpoveď z GitLabu: $detail',
      'github': 'Neočakávaná odpoveď z GitHubu: $detail',
      'other': 'Neočakávaná odpoveď zo servera: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab nevrátil ID blobu pre $path';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub presmerováva na $location.',
      'other': 'Server presmerováva na $location.',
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
          'GitHub odpovedal kódom HTTP $status bez uvedenia cieľa presmerovania.',
      'other':
          'Server odpovedal kódom HTTP $status bez uvedenia cieľa presmerovania.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return 'Repozitár $repository bol premenovaný na $newName. Vytvorte preň nové úložisko.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return 'Repozitár $repository sa presunul. Vytvorte preň nové úložisko.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Repozitár $repository sa nenašiel alebo ho token nevidí. Mohol byť premenovaný alebo vymazaný.',
      'other':
          'Repozitár $repository sa nenašiel. Mohol byť premenovaný alebo vymazaný.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return 'Repozitár $repository už nie je ten, s ktorým bolo toto úložisko vytvorené. Vytvorte nové úložisko.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return 'Repozitár $repository je na GitHube archivovaný, takže doň nemožno odosielať zmeny.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return 'Vetva „$branch“ sa v repozitári $repository nenašla.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '„$path“ je súbor, nie priečinok.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub vrátil obsah priečinka „$folder“ len čiastočne, preto ho FlatPlan nebude synchronizovať.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab odmietol odoslanie zmien do vetvy „$branch“: $detail. Použite inú vetvu alebo token s rolou Maintainer.',
      'github':
          'GitHub odmietol odoslanie zmien do vetvy „$branch“: $detail. Skontrolujte, či má token oprávnenie Contents: Read and write a či vetva nie je chránená.',
      'other':
          'Server odmietol odoslanie zmien do vetvy „$branch“: $detail. Skontrolujte, či má token oprávnenie write:repository a či vetva nie je chránená.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'Súbory na serveri sa počas synchronizácie neustále menili; pokus sa zopakuje neskôr.';

  @override
  String get syncProblemUnknown => 'Niečo sa pokazilo.';

  @override
  String get syncStatusSyncing => 'Synchronizuje sa…';

  @override
  String get syncStatusOffline => 'Bez pripojenia';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmien čaká na odoslanie',
      few: '$count zmeny čakajú na odoslanie',
      one: '$count zmena čaká na odoslanie',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Synchronizácia zlyhala';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Synchronizácia zlyhala: $problem';
  }

  @override
  String get syncStatusNever => 'Zatiaľ nesynchronizované';

  @override
  String get syncStatusSyncedNow => 'Synchronizované práve teraz';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Synchronizované pred $minutes min',
      few: 'Synchronizované pred $minutes min',
      one: 'Synchronizované pred $minutes min',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Synchronizované pred $hours h',
      few: 'Synchronizované pred $hours h',
      one: 'Synchronizované pred $hours h',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Synchronizované pred $days dňami',
      few: 'Synchronizované pred $days dňami',
      one: 'Synchronizované pred $days dňom',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Vyžaduje pozornosť';

  @override
  String get vaultSwitcherTooltip => 'Prepnúť úložisko';

  @override
  String get vaultSwitcherManage => 'Spravovať úložiská…';

  @override
  String get vaultsDefaultName => 'Môj rozpočet';

  @override
  String get vaultsLastNotRemovable => 'Posledné úložisko nemožno odstrániť.';

  @override
  String get vaultAccessKindUnsupported =>
      'Tento typ úložiska nie je v tejto verzii podporovaný.';

  @override
  String get vaultAccessSecretMissing =>
      'Prihláste sa do tohto úložiska znova v jeho nastaveniach.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'Priečinok „$path“ sa nenašiel. Vyberte ho znova v nastaveniach úložiska.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan nemohol otvoriť „$path“: prístup bol zamietnutý. Vyberte priečinok znova v nastaveniach úložiska.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan nemohol otvoriť „$path“ ($detail). Vyberte priečinok znova v nastaveniach úložiska.';
  }

  @override
  String get vaultAccessOpenFailed => 'Toto úložisko sa nepodarilo otvoriť.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'Toto úložisko sa nepodarilo otvoriť: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'Zoznam vašich úložísk sa nepodarilo načítať. Bol presunutý do $file a vytvoril sa nový zoznam. Vaše súbory období zostali nedotknuté.';
  }

  @override
  String get vaultBannerDismiss => 'Zavrieť';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmien čaká na synchronizáciu.',
      few: '$count zmeny čakajú na synchronizáciu.',
      one: '$count zmena čaká na synchronizáciu.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Otvoriť nastavenia úložiska';

  @override
  String vaultRemoveTitle({required String name}) {
    return 'Odstrániť „$name“?';
  }

  @override
  String get vaultRemoveBody =>
      'FlatPlan na toto úložisko zabudne. Vaše súbory sa nevymažú.';

  @override
  String get vaultRemoveConfirm => 'Odstrániť';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return 'Úložisko „$name“ sa nepodarilo odstrániť: $detail';
  }

  @override
  String get vaultRemoveAction => 'Odstrániť';

  @override
  String get vaultListTitle => 'Úložiská';

  @override
  String get vaultListNewVault => 'Nové úložisko';

  @override
  String get vaultListCurrent => 'Aktuálne';

  @override
  String get vaultListNeedsAttention => 'Vyžaduje pozornosť';

  @override
  String get vaultListSyncNow => 'Synchronizovať';

  @override
  String get vaultListEdit => 'Upraviť';

  @override
  String get vaultKindLocal => 'Lokálny priečinok';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'Nepodporované ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'Platnosť tokenu vypršala $date';
  }

  @override
  String get vaultKindTokenExpiresToday => 'Platnosť tokenu vyprší dnes';

  @override
  String get vaultKindTokenExpiresTomorrow => 'Platnosť tokenu vyprší zajtra';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Platnosť tokenu vyprší o $days dní',
      few: 'Platnosť tokenu vyprší o $days dni',
      one: 'Platnosť tokenu vyprší o $days deň',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'Platnosť tokenu vyprší $date';
  }

  @override
  String get vaultFormTitleNew => 'Nové úložisko';

  @override
  String get vaultFormTitleEdit => 'Upraviť úložisko';

  @override
  String get vaultFormMissing => 'Toto úložisko už neexistuje.';

  @override
  String get vaultFormUnsupported =>
      'Tento typ úložiska nie je v tejto verzii podporovaný. Ak ho chcete otvoriť, aktualizujte FlatPlan.';

  @override
  String get vaultFormSelectFolder => 'Vybrať priečinok úložiska';

  @override
  String get vaultFormFolderDefault =>
      'Uložené v aplikácii, kým nevyberiete priečinok.';

  @override
  String get vaultFormChooseFolder => 'Vybrať priečinok…';

  @override
  String get vaultFormStoredOnDevice =>
      'Toto úložisko je uložené v aplikácii na tomto zariadení.';

  @override
  String get connectAddressMissing => 'Najprv zadajte adresu servera.';

  @override
  String get connectTokenMissing => 'Najprv zadajte prístupový token.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab tento token odmietol. Skontrolujte ho a skúste to znova.',
      'github':
          'GitHub tento token odmietol. Skontrolujte ho a skúste to znova.',
      'other':
          'Server tento token odmietol. Skontrolujte ho a skúste to znova.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'Tento repozitár môžete čítať, ale nemôžete doň odosielať zmeny.';

  @override
  String get connectRepositoryArchived =>
      'Tento repozitár je archivovaný, takže doň nemožno odosielať zmeny.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Tento token môže čítať, ale nie zapisovať. Vytvorte token s oprávnením Contents: Read and write.',
      'other':
          'Tento token môže čítať, ale nie zapisovať. Vytvorte token s oprávnením Repository: Read and Write.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'Tento token typu classic nemá prístup k súkromným repozitárom. Tlačidlom nižšie vytvorte token typu fine-grained.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'Tento token typu legacy potrebuje rozsah „api“. Vytvorte nový token s týmto rozsahom alebo token typu fine-grained s oprávneniami uvedenými nižšie.';

  @override
  String connectNoGiteaApi({required String address}) {
    return 'Na adrese $address sa nenašlo API Gitea ani Forgejo. Skontrolujte adresu.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'Server presmerováva na $server. Použite namiesto toho túto adresu.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'Tento server beží na verzii $version; FlatPlan potrebuje Gitea alebo Forgejo 1.$minimumMinor alebo novšie.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return 'Server $host odpovedal kódom $status. Skúste to o chvíľu znova.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub požiadal FlatPlan o spomalenie. Skúste to o chvíľu znova.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Neočakávaná chyba: $detail';
  }

  @override
  String get connectFolderChecking => 'Kontroluje sa priečinok…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Našlo sa $count súborov období',
      few: 'Našli sa $count súbory období',
      one: 'Našiel sa $count súbor obdobia',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'Zatiaľ tu nie sú žiadne súbory období, vytvoria sa pri prvej synchronizácii';

  @override
  String get connectFolderMissing =>
      'Priečinok sa nenašiel, vytvorí sa pri prvej synchronizácii';

  @override
  String get connectFolderNewRepository =>
      'Nový repozitár, vetva sa vytvorí pri prvej synchronizácii';

  @override
  String get connectFolderUnreadable => 'Priečinok sa nepodarilo načítať';

  @override
  String get connectListHintPublicRepository =>
      'Verejný repozitár? Vložte owner/repo.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'Tento token nemá žiadne súkromné repozitáre. Pri vytváraní tokenu nejaký vyberte v časti „Repository access“ alebo vložte owner/repo.';

  @override
  String get remoteFormConnect => 'Pripojiť';

  @override
  String get remoteFormTokenStored => 'Token je uložený';

  @override
  String get remoteFormReplaceToken => 'Nahradiť token';

  @override
  String get remoteFormConnected => 'Pripojené';

  @override
  String get remoteFormTokenVerified => 'Token overený';

  @override
  String get remoteFormHttpAllowed =>
      'Pre interné servery je povolené http://.';

  @override
  String get remoteFormTokenHelpTitle => 'Ako vytvoriť token';

  @override
  String get remoteFormStepToken => 'Token';

  @override
  String get remoteFormStepRepository => 'Repozitár';

  @override
  String get remoteFormStepLocation => 'Umiestnenie';

  @override
  String get remoteFormLocation => 'Umiestnenie';

  @override
  String get remoteFormChangeLocationHint =>
      'Ak chcete použiť iný repozitár alebo priečinok, vytvorte nové úložisko.';

  @override
  String get remoteFormTrustedCertificate => 'Dôveryhodný certifikát';

  @override
  String get remoteFormTrustAgain => 'Znova dôverovať';

  @override
  String get remoteFormBranch => 'Vetva';

  @override
  String get remoteFormBranchWillBeCreated =>
      'Vytvorí sa pri prvej synchronizácii';

  @override
  String get remoteFormRepository => 'Repozitár';

  @override
  String get remoteFormFolder => 'Priečinok';

  @override
  String get remoteFormFolderHelper => 'Prázdne pole znamená koreň repozitára.';

  @override
  String get vaultFormName => 'Názov';

  @override
  String get vaultFormNameRequired => 'Zadajte názov úložiska.';

  @override
  String get vaultFormCreateVault => 'Vytvoriť úložisko';

  @override
  String get remoteFormBack => 'Späť';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'Úložisko sa nepodarilo uložiť: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'Uložený token sa nepodarilo načítať: $detail';
  }

  @override
  String get remoteFormTrustTitle => 'Dôverovať tomuto certifikátu?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return 'Server $host predložil certifikát, ktorému váš systém nedôveruje.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Predmet: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Prijatý bude iba presne tento certifikát. Skôr ako mu budete dôverovať, porovnajte odtlačok s odtlačkom na svojom serveri.';

  @override
  String get remoteFormTrustConfirm => 'Dôverovať';

  @override
  String get gitlabFormSelfHosted => 'Vlastná inštancia';

  @override
  String get gitlabFormInstanceUrl => 'URL inštancie';

  @override
  String get gitlabFormProject => 'Projekt';

  @override
  String get gitlabFormProjectHint => 'Vyhľadajte alebo vložte group/repo';

  @override
  String get gitlabFormAvatarsForbidden =>
      'Logá projektov vyžadujú, aby mal token oprávnenie Avatar: Read; namiesto nich sa zobrazujú iniciály.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (odporúčané)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. V časti „Group and project access“ vyberte repozitár úložiska a potom udeľte Project: Read, Branch: Read, Repository: Read a Commit: Create; ak chcete vidieť logá projektov, pridajte Avatar: Read. Na karte User udeľte Project: Read. Dostupné vo všetkých plánoch od verzie GitLab 19.2.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Rozsah „api“. Potrebný na inštanciách starších ako GitLab 18.10. Správcovia môžu tokeny typu legacy od nimi stanoveného dátumu zablokovať; GitLab potom v odpovedi uvedie fine-grained oprávnenia, ktoré treba použiť namiesto nich.';

  @override
  String get giteaFormServerUrl => 'URL servera';

  @override
  String get giteaFormToken => 'Prístupový token';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'Pripojené k serveru $server';
  }

  @override
  String get giteaFormRepositoryHint => 'Vyhľadajte alebo vložte owner/repo';

  @override
  String get giteaFormPublicRepositoryHint =>
      'Verejný repozitár? Zadajte jeho názov alebo vložte owner/repo.';

  @override
  String get giteaFormTokenHelp =>
      'V User settings → Applications vygenerujte nový token. Pomenujte ho, nastavte „Repository and organization access“ na „All“ (alebo, ak to server ponúka, na repozitáre, ktoré úložisko potrebuje) a oprávnenie „repository“ nastavte na čítanie a zápis. Nič iné netreba. Token sa zobrazí iba raz; skopírujte si ho skôr, ako stránku opustíte.';

  @override
  String get githubFormCreateToken => 'Vytvoriť token na GitHube';

  @override
  String get githubFormConnected => 'Pripojené ku GitHubu';

  @override
  String get githubFormRepositoryHint => 'Filtrujte alebo vložte owner/repo';

  @override
  String get githubFormTokenHelpTitle => 'Čo token potrebuje';

  @override
  String get githubFormTokenHelp =>
      'V časti „Repository access“ zvoľte „Only select repositories“ a vyberte repozitár pre svoj rozpočet. „Contents: Read and write“ je už nastavené. Platnosť môžete zmeniť, a to až na „No expiration“. Stlačte „Generate token“ a vložte token sem: GitHub ho zobrazí iba raz.';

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
