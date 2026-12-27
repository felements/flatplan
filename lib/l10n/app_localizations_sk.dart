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
  String get dashboardCheckAgain => 'Skontrolovať znova';

  @override
  String get dashboardEmptyFolderHint =>
      'Ak ste priečinok vyprázdnili zámerne, FlatPlan v ňom môže začať odznova.';

  @override
  String get dashboardUseEmptyFolder => 'Použiť tento priečinok tak, ako je';

  @override
  String get commonPlannedExceedsLimit => 'Plánované výdavky prekračujú limit';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'Plánované príjmy prekračujú očakávanú sumu';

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
  String get categoryTilePlannedIncomeReceived => 'Plánovaný príjem: prijatý';

  @override
  String get categoryTilePlannedIncomePending => 'Plánovaný príjem: čakajúci';

  @override
  String get categoryTilePlannedIncomeOverdue =>
      'Plánovaný príjem: po splatnosti';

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
      other: 'V úložisku je $count kópií súborov období',
      few: 'V úložisku sú $count kópie súborov období',
      one: 'V úložisku je $count kópia súboru obdobia',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'Zobraziť kópie';

  @override
  String get periodCopyListHintLocal =>
      'Každý z týchto súborov obsahuje druhú verziu niektorého obdobia: vytvoril ho synchronizačný program alebo FlatPlan, keď sa obdobie zmenilo na dvoch miestach naraz. FlatPlan zobrazuje obdobie z jeho hlavného súboru a kópie nikdy nevymazáva. Porovnajte každú kópiu s obdobím, doplňte v aplikácii FlatPlan všetko, čo v ňom chýba, a potom kópiu vymažte z priečinka úložiska.';

  @override
  String get periodCopyListHintRemote =>
      'Každý z týchto súborov obsahuje druhú verziu niektorého obdobia: FlatPlan ho vytvoril, keď sa obdobie zmenilo na dvoch miestach naraz. FlatPlan zobrazuje obdobie z jeho hlavného súboru a kópie nikdy nevymazáva. Porovnajte každú kópiu s obdobím, doplňte v aplikácii FlatPlan všetko, čo v ňom chýba, a potom kópiu vymažte z priečinka úložiska na serveri: z tohto zariadenia ju FlatPlan odstráni pri najbližšej synchronizácii.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Kópia obdobia „$period“, zmenená $copyChanged · FlatPlan zobrazuje súbor $mainFile, zmenený $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Kópia obsahuje rovnaké údaje ako obdobie: môžete ju vymazať.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'Zmeny obdobia „$period“ ešte nie sú uložené: $reason. FlatPlan zmeny uchováva a uloží ich, keď to bude možné.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'priečinok úložiska „$path“ sa nedá nájsť';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'v priečinku úložiska „$path“ už nie sú žiadne súbory období';
  }

  @override
  String get periodSaveReasonVaultUnavailable => 'úložisko sa nedá otvoriť';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return 'Obdobie „$period“ bolo zmenené aj inde. Vaša verzia je uložená, tá druhá je uchovaná v súbore $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return 'Obdobie „$period“ bolo inde zmenené neskôr ako tu a zobrazuje sa táto novšia verzia. Vaša zmena je uchovaná v súbore $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return 'Súbor $mainFile sa nepodarilo načítať alebo sa neustále menil, preto bola vaša zmena obdobia „$period“ uložená namiesto neho do súboru $file.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Zmeny obdobia „$period“ sa zatiaľ nepodarilo uložiť: $reason. FlatPlan zmeny uchováva a skúsi to znova.';
  }

  @override
  String get periodSaveNotResponding =>
      'Priečinok úložiska neodpovedá. FlatPlan vaše zmeny uchováva a uloží ich, keď priečinok odpovie.';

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
  String get categoryDetailRemovePlannedIncomeTitle =>
      'Odstrániť plánovaný príjem?';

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
  String get categoryDetailIncomeCommentLabel => 'Komentár / zdroj (nepovinné)';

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
      'Táto kategória bola odstránená inde, takže zmena sa nevykonala';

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
    return 'Obdobie „$name“ nebolo vytvorené: $reason';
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
  String get plannedIncomeTitleEdit => 'Upraviť plánovaný príjem';

  @override
  String get plannedExpenseTitleNew => 'Nový plánovaný výdavok';

  @override
  String get plannedIncomeTitleNew => 'Nový plánovaný príjem';

  @override
  String get plannedExpenseDescriptionLabel => 'Popis';

  @override
  String get plannedExpenseDescriptionHint => 'napr. Nájom, Poistenie';

  @override
  String get plannedIncomeDescriptionHint => 'napr. Výplata, Prémia';

  @override
  String get plannedExpenseAmountLabel => 'Suma';

  @override
  String get plannedExpenseAmountHint => 'napr. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Dátum splatnosti';

  @override
  String get plannedIncomeDueDateTitle => 'Očakávaný dátum';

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
  String plannedIncomeUpdated({required String description}) {
    return 'Plánovaný príjem „$description“ bol aktualizovaný';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'Tento plánovaný výdavok bol odstránený inde, takže zmena sa nevykonala';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'Tento plánovaný príjem bol odstránený inde, takže zmena sa nevykonala';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Plánovaný výdavok „$description“ bol pridaný';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'Plánovaný príjem „$description“ bol pridaný';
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
  String statsChartTooltipExpected({required String amount}) {
    return 'očakávané  $amount';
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
    return 'V priečinku úložiska „$path“ už nie sú žiadne súbory období. Ak je priečinok na disku alebo sieťovej jednotke, znova tento disk alebo jednotku pripojte.';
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
    return 'Server S3 nepozná prístupový kľúč $accessKeyId. Nahraďte ho v nastaveniach úložiska.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'Server S3 neprijal podpis prístupového kľúča $accessKeyId: tajný kľúč je nesprávny alebo požiadavky mení proxy server. Skontrolujte kľúč v nastaveniach úložiska.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'Prístupový kľúč nemá oprávnenie vypísať obsah $location. Udeľte mu toto oprávnenie alebo kľúč skontrolujte v nastaveniach úložiska.',
      'read':
          'Prístupový kľúč nemá oprávnenie čítať $location. Udeľte mu toto oprávnenie alebo kľúč skontrolujte v nastaveniach úložiska.',
      'write':
          'Prístupový kľúč nemá oprávnenie zapisovať do $location. Udeľte mu toto oprávnenie alebo kľúč skontrolujte v nastaveniach úložiska.',
      'other':
          'Prístupový kľúč nemá oprávnenie vymazať $location. Udeľte mu toto oprávnenie alebo kľúč skontrolujte v nastaveniach úložiska.',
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
          'Prístupový kľúč nemá oprávnenie vypísať obsah $location ($detail). Udeľte mu toto oprávnenie alebo kľúč skontrolujte v nastaveniach úložiska.',
      'read':
          'Prístupový kľúč nemá oprávnenie čítať $location ($detail). Udeľte mu toto oprávnenie alebo kľúč skontrolujte v nastaveniach úložiska.',
      'write':
          'Prístupový kľúč nemá oprávnenie zapisovať do $location ($detail). Udeľte mu toto oprávnenie alebo kľúč skontrolujte v nastaveniach úložiska.',
      'other':
          'Prístupový kľúč nemá oprávnenie vymazať $location ($detail). Udeľte mu toto oprávnenie alebo kľúč skontrolujte v nastaveniach úložiska.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'Bucket $bucket sa nenašiel. Mohol byť vymazaný alebo ho prístupový kľúč nevidí.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Bucket $bucket je v regióne $region. Vytvorte nové úložisko s týmto regiónom a jeho koncovým bodom.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'Server presmerováva bucket $bucket na inú adresu. Skontrolujte koncový bod a región a vytvorte nové úložisko so správnymi údajmi.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return 'Server $host odmietol požiadavku, pretože hodiny tohto zariadenia nejdú správne. Opravte dátum a čas a potom spustite synchronizáciu znova.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'Server vypísal obsah umiestnenia $location len čiastočne, preto ho FlatPlan nebude synchronizovať. Skontrolujte server alebo použite priečinok s menším počtom súborov.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'V umiestnení $location už nie je označovací súbor .flatplan-vault: priečinok bol vyprázdnený alebo nahradený, jeho súbory vymazalo pravidlo životného cyklu alebo kľúč teraz vidí iný bucket. FlatPlan tento priečinok nebude synchronizovať, takže z tohto zariadenia sa nič neodstráni. Vypnite všetky pravidlá životného cyklu, ktoré vymazávajú súbory v tomto priečinku, a potom preň vytvorte nové úložisko.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return 'Umiestnenie $location teraz patrí inému úložisku: označovací súbor .flatplan-vault sa v ňom zmenil. FlatPlan toto umiestnenie nebude synchronizovať. Vytvorte pre tento priečinok nové úložisko.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return 'Súbor $location má $megabytes MB, čo je viac než ktorýkoľvek súbor, ktorý FlatPlan zapisuje. Presuňte ho z priečinka úložiska inam.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return 'Súbor $location nie je textový, takže nemôže byť súborom rozpočtu. Presuňte ho z priečinka úložiska inam.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'Server namiesto výpisu priečinka vrátil $value. Skontrolujte koncový bod a adresovanie.',
      'otherBucket':
          'Server vypísal bucket $value namiesto bucketu tohto úložiska. Skontrolujte koncový bod a adresovanie.',
      'otherPrefix':
          'Server vypísal iný priečinok ($value), než o aký FlatPlan požiadal.',
      'noTruncationFlag':
          'Výpis zo servera neuvádza, či nasleduje jeho ďalšia časť.',
      'entryIncomplete':
          'Vo výpise zo servera je súbor bez názvu, verzie alebo veľkosti.',
      'subfolderIncomplete': 'Vo výpise zo servera je podpriečinok bez názvu.',
      'keyOutsideFolder':
          'Vo výpise zo servera je $value, teda položka mimo daného priečinka.',
      'probeObjectExists':
          'Server tvrdí, že testovací súbor s novým náhodným názvom už existuje, takže sa nedá spoľahnúť na to, že odmietne prepísanie súboru.',
      'other': 'Odpoveď servera sa nedá prečítať.',
    });
    return '$_temp0 FlatPlan nesynchronizuje na základe odpovede, ktorej nemôže dôverovať.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Najprv zadajte koncový bod.',
      'region': 'Najprv zadajte región.',
      'bucket': 'Najprv zadajte názov bucketu.',
      'accessKeyId': 'Najprv zadajte ID prístupového kľúča.',
      'secretAccessKey': 'Najprv zadajte tajný prístupový kľúč.',
      'other': 'Najprv vyplňte všetky polia.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Zadajte koncový bod v tvare https://host alebo https://host:port a nič ďalšie zaň nepridávajte.',
      'region':
          'Región obsahuje iba písmená, číslice, bodky, pomlčky a podčiarkovníky, napríklad eu-west-3.',
      'bucket':
          'Názov bucketu obsahuje iba písmená, číslice, bodky, pomlčky a podčiarkovníky; samotné . alebo .. sa použiť nedá.',
      'folder': 'Názov . alebo .. nesmie mať žiadny priečinok v ceste.',
      'accessKeyId': 'ID prístupového kľúča neobsahuje medzery ani lomky.',
      'other': 'Skontrolujte toto pole.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'Pri možnosti „Bucket v názve hostiteľa“ stojí názov bucketu pred názvom hostiteľa servera, čo pri IP adrese ani pri názve localhost nie je možné. Vyberte „Bucket v ceste“.',
      'capitals':
          'Pri možnosti „Bucket v názve hostiteľa“ je názov bucketu súčasťou názvu hostiteľa, ktorý nemôže obsahovať veľké písmená ani podčiarkovníky. Vyberte „Bucket v ceste“.',
      'other':
          'Ak sú v názve bucketu bodky, adresa pri možnosti „Bucket v názve hostiteľa“ nezodpovedá https certifikátu servera. Vyberte „Bucket v ceste“.',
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
          'Server nepozná ID prístupového kľúča $accessKeyId. Skontrolujte ho a skúste to znova.',
      'other':
          'Server neprijal podpis: tajný prístupový kľúč nepatrí k ID $accessKeyId alebo požiadavky mení proxy server. Skontrolujte kľúč a skúste to znova.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'Zabezpečené pripojenie k serveru $host zlyhalo ($detail). Ak server nepoužíva https, zadajte koncový bod s http:// na začiatku.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'Tento kľúč môže priečinok čítať, ale nie doň zapisovať. Udeľte mu oprávnenie zapisovať a vymazávať objekty v tomto priečinku alebo použite iný kľúč.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'Tento kľúč môže priečinok čítať, ale nie doň zapisovať ($detail). Udeľte mu oprávnenie zapisovať a vymazávať objekty v tomto priečinku alebo použite iný kľúč.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'Tento kľúč môže do priečinka zapisovať, ale nie z neho vymazávať, a FlatPlan potrebuje oboje. Po teste zostal v priečinku súbor, ktorého názov sa začína na .flatplan-probe; FlatPlan ho ignoruje a môžete ho vymazať.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'Tento kľúč môže do priečinka zapisovať, ale nie z neho vymazávať ($detail), a FlatPlan potrebuje oboje. Po teste zostal v priečinku súbor, ktorého názov sa začína na .flatplan-probe; FlatPlan ho ignoruje a môžete ho vymazať.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'V tomto priečinku je súbor .flatplan-vault, ktorý nezapísal FlatPlan (začína sa na „$detail“). Použite iný priečinok.';
  }

  @override
  String get connectS3OtherVault =>
      'Tento kľúč vedie do iného priečinka, než je priečinok úložiska: súbor .flatplan-vault v ňom chýba alebo patrí inému úložisku. Použite kľúč pre bucket tohto úložiska.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Bucket $bucket je v regióne $region. Zadajte tento región, a ak má poskytovateľ pre každý región vlastný koncový bod, aj koncový bod tohto regiónu.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'Server presmerováva bucket $bucket na inú adresu. Skontrolujte koncový bod a región.';
  }

  @override
  String get vaultKindS3 => 'Úložisko kompatibilné s S3';

  @override
  String get s3FormEndpoint => 'Koncový bod';

  @override
  String get s3FormRegion => 'Región';

  @override
  String get s3FormAddressing => 'Adresovanie';

  @override
  String get s3FormAddressingPath => 'Bucket v ceste (koncový bod/bucket)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Bucket v názve hostiteľa (bucket.koncový bod)';

  @override
  String get s3FormBucket => 'Bucket';

  @override
  String get s3FormFolderHelper => 'Prázdne pole znamená celý bucket.';

  @override
  String get s3FormAccessKeyId => 'ID prístupového kľúča';

  @override
  String get s3FormSecretAccessKey => 'Tajný prístupový kľúč';

  @override
  String get s3FormHelpTitle => 'Kde nájdete tieto údaje';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: koncový bod regiónu, v ktorom je bucket, napríklad https://s3.eu-central-1.amazonaws.com. Použite prístupový kľúč používateľa IAM, ktorého pravidlá povoľujú s3:ListBucket na buckete pre prefix priečinka a s3:GetObject, s3:PutObject a s3:DeleteObject na objektoch v priečinku. Nič iné netreba.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: koncový bod je https://<ID účtu>.r2.cloudflarestorage.com a región je auto. Vytvorte token R2 API s oprávnením Object Read & Write, obmedzený na tento bucket.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: koncový bod je https://s3.<región>.backblazeb2.com, ako ho uvádza stránka bucketu. Vytvorte aplikačný kľúč obmedzený na tento bucket. B2 uchováva každú prepísanú verziu súboru, kým ju neodstráni pravidlo životného cyklu.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO a ďalšie vlastné servery: zvyčajne „Bucket v ceste“ a región, s ktorým je server nastavený.';

  @override
  String get s3FormHelpLifecycle =>
      'Nikdy nenechajte pravidlo životného cyklu vymazávať súbory v tomto priečinku: vymazalo by súbory rozpočtu na všetkých zariadeniach a FlatPlan si to všimne, až keď zmizne označovací súbor .flatplan-vault.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'V priečinku je aj $count ďalších súborov, ktoré sa budú tiež synchronizovať.',
      few:
          'V priečinku sú aj $count ďalšie súbory, ktoré sa budú tiež synchronizovať.',
      one:
          'V priečinku je aj $count ďalší súbor, ktorý sa bude tiež synchronizovať.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'Tento server nekontroluje zmeny vykonané v tom istom okamihu. Vyhnite sa úpravám toho istého obdobia na dvoch zariadeniach naraz.';

  @override
  String get s3FormKeyStored => 'Kľúč je uložený';

  @override
  String get s3FormReplaceKey => 'Nahradiť kľúč';

  @override
  String get s3FormChangeLocationHint =>
      'Ak chcete použiť iný bucket alebo priečinok, vytvorte nové úložisko.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'bucket v ceste',
      'other': 'bucket v názve hostiteľa',
    });
    return 'Región $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Uložený kľúč sa nepodarilo načítať: $detail';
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
      'Server odmietol používateľské meno alebo heslo aplikácie. Nahraďte ich v nastaveniach úložiska.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'Priečinok $folder na serveri nie je. Ak je na disku, ktorý nie je pripojený, disk pripojte.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'V priečinku už nie je označovací súbor tohto úložiska $marker. Ak je priečinok na disku, ktorý nie je pripojený, disk pripojte. Inak otvorte nastavenia úložiska a priečinok skontrolujte; úložisko neodstraňujte, sú v ňom zmeny, ktoré ešte neboli synchronizované.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'Server neuviedol verziu (ETag) súboru $name, takže ho FlatPlan nemôže bezpečne synchronizovať.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          'Súbor $name nie je textový. Presuňte ho z priečinka úložiska inam.',
      'tooLarge':
          'Súbor $name je väčší ako 4 MB. Presuňte ho z priečinka úložiska inam.',
      'other':
          'FlatPlan nemôže uložiť súbor s názvom $name. Premenujte ho na serveri.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'Server odmietol zmeniť súbory v tomto priečinku (HTTP $status). Skontrolujte, či doň účet smie zapisovať.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'Na serveri už pre tento priečinok nie je miesto.';

  @override
  String get connectWebDavAddressMissing => 'Najprv zadajte adresu priečinka.';

  @override
  String get connectWebDavUserMissing => 'Zadajte používateľské meno.';

  @override
  String get connectWebDavPasswordMissing => 'Zadajte heslo aplikácie.';

  @override
  String get connectWebDavAddressInvalid =>
      'Toto nie je adresa priečinka. Na začiatok napíšte https:// a názov servera.';

  @override
  String get connectWebDavCredentialsRejected =>
      'Server toto používateľské meno alebo heslo aplikácie odmietol. Skontrolujte ich a skúste to znova.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'Na adrese $address neodpovedá žiadny priečinok WebDAV. Skontrolujte adresu.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'Táto adresa presmerováva na $location.';
  }

  @override
  String get connectWebDavUseAddress => 'Použiť túto adresu';

  @override
  String get connectWebDavReadOnly =>
      'Tento účet môže priečinok čítať, ale nemôže v ňom meniť súbory.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'Server prepíše aj súbor, ktorý už existuje. FlatPlan sa s týmto serverom nemôže bezpečne synchronizovať.',
      'ignoresIfMatch':
          'Server pri zmene súboru neberie ohľad na verzie súborov. FlatPlan sa s týmto serverom nemôže bezpečne synchronizovať.',
      'hidesDotFiles':
          'Server nevypisuje súbory, ktorých názov sa začína bodkou. FlatPlan sa s týmto serverom nemôže bezpečne synchronizovať.',
      'noVersions':
          'Server neuvádza verzie súborov (ETags). FlatPlan sa s týmto serverom nemôže bezpečne synchronizovať.',
      'weakVersions':
          'Server uvádza iba nespoľahlivé verzie súborov, často preto, že jeho hodiny meškajú. FlatPlan sa s týmto serverom nemôže bezpečne synchronizovať.',
      'tagsDiffer':
          'Server uvádza pre ten istý súbor rôzne verzie. FlatPlan sa s týmto serverom nemôže bezpečne synchronizovať.',
      'other':
          'Server odmieta zmeniť súbor, aj keď ide o jeho aktuálnu verziu. FlatPlan sa s týmto serverom nemôže bezpečne synchronizovať.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'Neexistuje ani priečinok $parent. Skontrolujte adresu.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'V tomto priečinku nie je označovací súbor tohto úložiska. Použite účet, s ktorým bolo úložisko vytvorené.';

  @override
  String get webDavFormAddress => 'Adresa priečinka';

  @override
  String get webDavFormAddressHelpTitle => 'Kde nájdete adresu';

  @override
  String get webDavFormAddressHelp =>
      'V Nextcloude otvorte „Files“ a vľavo dole vyberte „Files settings“. Skopírujte „WebDAV URL“ a na koniec pridajte názov priečinka, napríklad …/remote.php/dav/files/alice/Budget. Na iných serveroch použite úplnú adresu WebDAV daného priečinka.';

  @override
  String get webDavFormUserName => 'Používateľské meno';

  @override
  String get webDavFormPassword => 'Heslo aplikácie';

  @override
  String get webDavFormPasswordHelpTitle => 'Ako vytvoriť heslo aplikácie';

  @override
  String get webDavFormPasswordHelp =>
      'V Nextcloude otvorte „Personal settings“ a potom „Security“. V časti „Devices & sessions“ zadajte názov aplikácie a vyberte „Create new app password“; použite prihlasovacie meno a heslo, ktoré sa zobrazia. Na iných serveroch použite svoje heslo alebo heslo aplikácie, ak ho server ponúka.';

  @override
  String get webDavFormStepSignIn => 'Prihlásenie';

  @override
  String get webDavFormStepVault => 'Úložisko';

  @override
  String get webDavFormSignedIn => 'prihlásené';

  @override
  String webDavFolderPeriodFiles({required int count}) {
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
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ďalších súborov .yaml alebo .md, ktoré sa budú tiež synchronizovať',
      few:
          '$count ďalšie súbory .yaml alebo .md, ktoré sa budú tiež synchronizovať',
      one:
          '$count ďalší súbor .yaml alebo .md, ktorý sa bude tiež synchronizovať',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'Tento priečinok je prázdny.';

  @override
  String get webDavFolderMissing => 'Tento priečinok zatiaľ neexistuje.';

  @override
  String get webDavFormCreateFolder => 'Vytvoriť priečinok';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan nemohol odstrániť svoje testovacie súbory $names. Môžete ich vymazať.',
      few:
          'FlatPlan nemohol odstrániť svoje testovacie súbory $names. Môžete ich vymazať.',
      one:
          'FlatPlan nemohol odstrániť svoj testovací súbor $names. Môžete ho vymazať.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'Heslo aplikácie je uložené.';

  @override
  String get webDavFormReplacePassword => 'Nahradiť heslo';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'Uložené heslo sa nepodarilo načítať: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'Ak chcete použiť iný priečinok, vytvorte nové úložisko.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'Server stále uvádza iba nespoľahlivú verziu súboru $name, často preto, že jeho hodiny meškajú. FlatPlan to neskôr skúsi znova.';
  }

  @override
  String get webDavFormCheckFolder => 'Skontrolovať priečinok';

  @override
  String get webDavFormMarkerFound =>
      'V priečinku je označovací súbor tohto úložiska.';

  @override
  String get webDavFormMarkerMissing =>
      'V priečinku nie je označovací súbor tohto úložiska.';

  @override
  String get webDavFormUseFolder => 'Použiť tento priečinok pre toto úložisko';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan porovná všetky súbory tohto úložiska s týmto priečinkom: súbory, ktoré sú iba na jednej strane, skopíruje na druhú, a kde sa obe strany líšia, zachová obe verzie.';

  @override
  String get webDavFormFolderTaken =>
      'Uložením sa tento priečinok znova stane priečinkom úložiska.';
}
