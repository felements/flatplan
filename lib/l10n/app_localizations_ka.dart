// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Georgian (`ka`).
class AppLocalizationsKa extends AppLocalizations {
  AppLocalizationsKa([String locale = 'ka']) : super(locale);

  @override
  String get languageName => 'ქართული';

  @override
  String get shellNavToday => 'დღეს';

  @override
  String get shellNavStats => 'სტატისტიკა';

  @override
  String get shellNextPeriod => 'შემდეგი პერიოდი';

  @override
  String get shellNavSettings => 'პარამეტრები';

  @override
  String get settingsTitle => 'პარამეტრები';

  @override
  String get settingsVaultTitle => 'საცავი';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'საცავის გახსნის შეცდომა: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return '$kind საცავი';
  }

  @override
  String get settingsVaultHint =>
      'საცავი არის საქაღალდე, სადაც პერიოდების ფაილები ინახება. საცავების გადართვა და მართვა შეგიძლიათ გვერდითი პანელის ქვედა ნაწილიდან.';

  @override
  String get settingsManageVaults => 'საცავების მართვა';

  @override
  String get settingsLanguageTitle => 'ენა';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'სისტემის ენა ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan იყენებს სისტემის ენას, თუ აქ სხვა ენას არ აირჩევთ.';

  @override
  String get settingsAiTitle => 'მონაცემები AI ანალიზისთვის';

  @override
  String get settingsAiStatsToggle => 'მიმდინარე პერიოდის სტატისტიკის შექმნა';

  @override
  String get settingsAiStatsHint =>
      'ყოველი ცვლილებისას პერიოდების ფაილების გვერდით ინახავს მიმდინარე მდგომარეობის ამსახველ ფაილს current_stats.md, რომელიც მზადაა ხარჯების AI ანალიზისთვის. გამორთვისას ფაილი წაიშლება.';

  @override
  String get settingsTrackingTitle => 'მიმდინარე აღრიცხვა';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'მიმდინარე პერიოდი: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'ძირითადი ვალუტა: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'კატეგორიების რაოდენობა: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'აქტიური პერიოდი ვერ მოიძებნა.';

  @override
  String get settingsNoPeriodHint =>
      'აღრიცხვის დასაწყებად შექმენით ან ჩატვირთეთ პერიოდის შაბლონი.';

  @override
  String get settingsAboutTitle => 'აპლიკაციის შესახებ';

  @override
  String get settingsAboutDescription =>
      'FlatPlan ბიუჯეტის დაგეგმვის აპლიკაციაა, რომელიც მონაცემებს პირველ რიგში თქვენს მოწყობილობაზე ინახავს.';

  @override
  String settingsVersion({required String version}) {
    return 'ვერსია: $version';
  }

  @override
  String get settingsLicenses => 'ღია კოდის ლიცენზიები';

  @override
  String get dashboardGreetingMorning => 'დილა მშვიდობისა';

  @override
  String get dashboardGreetingAfternoon => 'დღე მშვიდობისა';

  @override
  String get dashboardGreetingEvening => 'საღამო მშვიდობისა';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • ბოლო ცვლილება: $date';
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
      other: 'დარჩენილია $count დღე',
      one: 'დარჩენილია $count დღე',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count დღე',
      one: '$count დღე',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'პერიოდის მოქმედებები';

  @override
  String get dashboardEditPeriod => 'პერიოდის რედაქტირება';

  @override
  String get dashboardManageCategories => 'კატეგორიების მართვა';

  @override
  String get dashboardBudgetTitle => 'ჯამური ბიუჯეტი (გეგმა)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return '$amount შემოსავლიდან';
  }

  @override
  String get dashboardBudgetTooltip =>
      'დაგეგმილი ხარჯების ჯამი დაგეგმილ შემოსავალთან შედარებით. ფერები მიუთითებს დაგეგმილი ბიუჯეტის უსაფრთხოების მარაგზე.';

  @override
  String get dashboardSpentTitle => 'სულ დახარჯული (ფაქტი)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return '$amount შემოსავალთან შედარებით';
  }

  @override
  String get dashboardSpentTooltip =>
      'აქამდე ფაქტობრივად დახარჯული თანხა ფაქტობრივად მიღებულ შემოსავალთან შედარებით. ფერები მიუთითებს ხარჯვის უსაფრთხოების მიმდინარე მარაგზე.';

  @override
  String get dashboardOverBudgetTitle => 'ბიუჯეტის გადაჭარბება';

  @override
  String get dashboardOverBudgetNone => 'ყველა კატეგორია ლიმიტის ფარგლებშია';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total კატეგორიიდან $over ლიმიტს აჭარბებს',
      one: '$total კატეგორიიდან $over ლიმიტს აჭარბებს',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'რამდენით აჭარბებთ გეგმას: თითოეულ კატეგორიაში მის ლიმიტს ზემოთ დახარჯული თანხების ჯამი. ლიმიტის ფარგლებში დარჩენილი კატეგორიები ამ თანხას არ აბალანსებს, ამიტომ ეს არის თანხა, რომლის მოძებნაც გეგმის მიღმა დამატებით მოგიწიათ.';

  @override
  String get dashboardFreeMoneyTitle => 'თავისუფალი თანხა';

  @override
  String get dashboardFreeMoneySubtitle =>
      'შემოსავალი (ფაქტი) – ხარჯები (გეგმა)';

  @override
  String get dashboardFreeMoneyTooltip =>
      'აბსოლუტურად თავისუფალი ნაშთი, რომელიც ამ მომენტში მთლიანად თქვენს განკარგულებაშია. გამოითვლება ასე: ფაქტობრივად მიღებულ შემოსავალს გამოკლებული პერიოდისთვის საჭირო დაგეგმილი ხარჯების ჯამი.';

  @override
  String get dashboardSectionMandatory => 'სავალდებულო ხარჯები';

  @override
  String get dashboardSectionOptional => 'არასავალდებულო ხარჯები';

  @override
  String get dashboardSectionIncomes => 'შემოსავლები';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'დაახლოებით ყოველ $days დღეში ერთხელ',
      one: 'დაახლოებით დღეში ერთხელ',
    );
    return 'ჩვეულებრივ $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'საშუალოდ $rate/დღე — მოსალოდნელი გადაჭარბება $overshoot';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'საშუალოდ $rate/დღე — ბიუჯეტის ფარგლებში';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'საშუალოდ $average/დღე, გეგმით $planned/დღე';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'საშუალოდ $average/დღე';
  }

  @override
  String get dashboardSyncAttention =>
      'სინქრონიზაციას თქვენი ყურადღება სჭირდება.';

  @override
  String get dashboardWelcomeTitle => 'მოგესალმებათ FlatPlan';

  @override
  String get dashboardNoPeriod => 'აქტიური აღრიცხვის პერიოდი ვერ მოიძებნა.';

  @override
  String get dashboardCreateFirstPeriod => 'პირველი პერიოდის შექმნა';

  @override
  String get dashboardVaultUnavailable => 'საცავი მიუწვდომელია';

  @override
  String get dashboardOpenVaultSettings => 'საცავის პარამეტრების გახსნა';

  @override
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit => 'დაგეგმილი ხარჯები ლიმიტს აჭარბებს';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return 'დარჩენილია $amount / დღე';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount უსაფრთხოდ ერთ შენაძენზე';
  }

  @override
  String get categoryTilePlannedCompleted => 'დაგეგმილი ხარჯი: შესრულებულია';

  @override
  String get categoryTilePlannedPending => 'დაგეგმილი ხარჯი: მოლოდინში';

  @override
  String get categoryTilePlannedOverdue => 'დაგეგმილი ხარჯი: ვადაგადაცილებული';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'პერიოდების $count ფაილის წაკითხვა ვერ მოხერხდა',
      one: 'პერიოდების $count ფაილის წაკითხვა ვერ მოხერხდა',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'დეტალების ნახვა';

  @override
  String get periodLoadListHint =>
      'ეს ფაილები პერიოდების საქაღალდეშია, მაგრამ მათი წაკითხვა ვერ მოხერხდა. ისინი ხელუხლებლად რჩება — გამოასწორეთ ან წაშალეთ ისინი და ხელახლა გაუშვით აპლიკაცია.';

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
    return 'სტრიქონი $line, სვეტი $column: $detail';
  }

  @override
  String get periodLoadNotAMapping =>
      'ზედა დონე არ არის „გასაღები: მნიშვნელობა“ წყვილების ნაკრები';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'სტრიქონი $line: აკლია ველი „$field“';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'სტრიქონი $line: არასწორი ველი „$field“: $detail';
  }

  @override
  String get tagChipNoComment => 'კომენტარის გარეშე';

  @override
  String get topTagsTitle => 'ტოპ ტეგები';

  @override
  String get topTagsTooltip =>
      'ხარჯები გადახდების კომენტარებში მითითებული თითოეული #ტეგის მიხედვით: ამ პერიოდში და ჯამში ყველა პერიოდში. რამდენიმე ტეგის მქონე გადახდა თითოეულ მათგანში სრული თანხით ითვლება.';

  @override
  String get topTagsPeriodColumn => 'პერიოდი';

  @override
  String get topTagsTotalColumn => 'სულ';

  @override
  String get commonCancel => 'გაუქმება';

  @override
  String get commonSave => 'შენახვა';

  @override
  String get commonAdd => 'დამატება';

  @override
  String commonAmountInvalid({required String example}) {
    return 'შეიყვანეთ რიცხვი, მაგ.: $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'შეცდომა: $detail';
  }

  @override
  String get commonPeriodNotFound => 'პერიოდი ვერ მოიძებნა.';

  @override
  String get categoryDetailCategoryNotFound => 'კატეგორია ვერ მოიძებნა.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'დახარჯული: $spent / ლიმიტი: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'მიღებული: $received / მოსალოდნელი: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'მოსალოდნელზე მეტი: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'დარჩენილი: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'გადახდილია $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'მიღებულია $amount';
  }

  @override
  String get categoryDetailEdit => 'რედაქტირება';

  @override
  String get categoryDetailRemove => 'წაშლა';

  @override
  String get categoryDetailRemovePlannedTitle => 'წაიშალოს დაგეგმილი ხარჯი?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'წაიშლება „$description“ და მასთან დაკავშირებული ფაქტობრივი ჩანაწერიც.';
  }

  @override
  String get categoryDetailRemoveIncome => 'შემოსავლის წაშლა';

  @override
  String get categoryDetailRemoveExpense => 'ხარჯის წაშლა';

  @override
  String get categoryDetailAmountLabel => 'თანხა';

  @override
  String get categoryDetailCommentLabel =>
      'კომენტარი / სავაჭრო ობიექტი (არასავალდებულო)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'დაგეგმილი შემოსავლები';

  @override
  String get categoryDetailPlannedExpensesTitle => 'დაგეგმილი ხარჯები';

  @override
  String get categoryDetailActualIncomeTitle => 'ფაქტობრივი შემოსავალი';

  @override
  String get categoryDetailActualSpendingTitle => 'ფაქტობრივი ხარჯები';

  @override
  String get categoryDetailNoPlannedIncomes => 'დაგეგმილი შემოსავლები არ არის.';

  @override
  String get categoryDetailNoPlannedExpenses => 'დაგეგმილი ხარჯები არ არის.';

  @override
  String get categoryDetailNoActualIncome =>
      'ფაქტობრივი შემოსავალი ჯერ არ არის.';

  @override
  String get categoryDetailNoActualSpending =>
      'ფაქტობრივი ხარჯები ჯერ არ არის.';

  @override
  String get budgetScalePerDayLeft => 'დარჩენილია დღეში';

  @override
  String get budgetScaleAveragedPerDay => 'საშუალოდ დღეში';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return 'გეგმით $amount / დღე';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount / დღე';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount ლიმიტს ზემოთ';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ეფუძნება თქვენს ბოლო $count პერიოდს.',
      one: 'ეფუძნება თქვენს ბოლო $count პერიოდს.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'უსაფრთხოდ ერთ შენაძენზე';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'ჩვეული შენაძენი $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'ტიპური შესყიდვა';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'ლიმიტი $amount';
  }

  @override
  String get budgetScaleBudgetRow => 'ბიუჯეტი';

  @override
  String get budgetScaleForecastRow => 'პროგნოზი';

  @override
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  }) {
    return 'წინა პერიოდის ტემპით, $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return 'ბიუჯეტის გადაჭარბება $amount';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return '$amount ლიმიტს ქვემოთ';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'დახარჯული $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'თქვენს ბოლო $count პერიოდში წვრილმანი ხარჯების წილი ბიუჯეტის მაქსიმუმ $share% იყო.',
      one:
          'თქვენს ბოლო $count პერიოდში წვრილმანი ხარჯების წილი ბიუჯეტის მაქსიმუმ $share% იყო.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'წვრილმანი ხარჯები $amount · ლიმიტის $share%';
  }

  @override
  String get budgetScaleReserveUsedUp => 'წვრილმანი ხარჯების რეზერვი ამოიწურა';

  @override
  String budgetScaleShops({
    required String amount,
    required String trips,
    required String basket,
    required String cadence,
  }) {
    return 'შენაძენები $amount = $trips × $basket · $cadence';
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
      other: 'ყოველ $daysString დღეში ერთხელ',
      one: 'დღეში ერთხელ',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'დარჩენილი $amount';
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
      other: '$purchases წინა შესყიდვის მიხედვით',
      one: '$purchases წინა შესყიდვის მიხედვით',
    );
    return 'დარჩენილი $amount ≈ $count × $typical · $_temp0';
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
      other: '$purchases წინა შესყიდვის მიხედვით',
      one: '$purchases წინა შესყიდვის მიხედვით',
    );
    return 'დარჩენილი $amount < 1 × $typical · $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'გადახდილად მონიშვნა';

  @override
  String get plannedPaymentTitleReceived => 'მიღებულად მონიშვნა';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'დაგეგმილი $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'გადახდილი თანხა';

  @override
  String get plannedPaymentAmountReceived => 'მიღებული თანხა';

  @override
  String get plannedPaymentConfirmPaid => 'გადახდილად მონიშვნა';

  @override
  String get plannedPaymentConfirmReceived => 'მიღებულად მონიშვნა';

  @override
  String get categoryEditorBackTooltip => 'პერიოდზე დაბრუნება';

  @override
  String get categoryEditorTitle => 'კატეგორიების მართვა';

  @override
  String get categoryEditorAddCategory => 'კატეგორიის დამატება';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'დამატებულია $count კატეგორია',
      one: 'დამატებულია $count კატეგორია',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'კატეგორიები ჯერ არ არის';

  @override
  String get categoryEditorEmptyHint =>
      'დასაწყებად დააჭირეთ ღილაკს „კატეგორიის დამატება“.';

  @override
  String get categoryEditorDeleteTitle => 'კატეგორიის წაშლა';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return 'ნამდვილად გსურთ „$name“ კატეგორიის წაშლა? ამ კატეგორიის ყველა დაგეგმილი და აღრიცხული ხარჯი დაიკარგება.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return 'ნამდვილად გსურთ „$name“ კატეგორიის წაშლა? ამ კატეგორიის ყველა დაგეგმილი და აღრიცხული შემოსავალი დაიკარგება.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'წაშლა';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'კატეგორია „$name“ წაიშალა';
  }

  @override
  String get categoryEditorBadgeMandatory => 'სავალდებულო';

  @override
  String get categoryEditorBadgeOptional => 'არასავალდებულო';

  @override
  String get categoryEditorBadgeIncome => 'შემოსავალი';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return 'ლიმიტი $amount';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return 'მოსალოდნელი $amount';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'დღიური ბიუჯეტი ჩართულია';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count დაგეგმილი ხარჯი',
      one: '$count დაგეგმილი ხარჯი',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count დაგეგმილი შემოსავალი',
      one: '$count დაგეგმილი შემოსავალი',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'კატეგორიის წაშლა';

  @override
  String get categoryDialogTitleEdit => 'კატეგორიის რედაქტირება';

  @override
  String get categoryDialogTitleNew => 'ახალი კატეგორია';

  @override
  String get categoryDialogNameLabel => 'კატეგორიის დასახელება';

  @override
  String get categoryDialogNameHint => 'მაგ.: პროდუქტები, ქირა';

  @override
  String get categoryDialogDescriptionLabel => 'აღწერა (არასავალდებულო)';

  @override
  String get categoryDialogLimitLabel => 'ხარჯვის ლიმიტი (არასავალდებულო)';

  @override
  String get categoryDialogExpectedLabel =>
      'მოსალოდნელი თანხა (არასავალდებულო)';

  @override
  String get categoryDialogLimitHint => 'მაგ.: 500,00';

  @override
  String get categoryDialogTypeLabel => 'კატეგორიის ტიპი';

  @override
  String get categoryDialogTypeMandatory => 'სავალდებულო ხარჯი';

  @override
  String get categoryDialogTypeOptional => 'არასავალდებულო ხარჯი';

  @override
  String get categoryDialogTypeIncome => 'შემოსავალი';

  @override
  String get categoryDialogDailyAllowance => 'დღიური ბიუჯეტი';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'ამ კატეგორიისთვის დღეში დარჩენილი ბიუჯეტის ჩვენება.';

  @override
  String get categoryDialogThresholdLabel => 'მსხვილი შენაძენის ზღვარი';

  @override
  String get categoryDialogThresholdHelper =>
      'ამ ზღვრის ტოლი ან მეტი თანხა შენაძენად ითვლება; ნაკლები — წვრილმან ხარჯად. დატოვეთ ცარიელი, რომ ერთ შენაძენზე რჩევა არ გამოჩნდეს.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'თქვენი ისტორიის მიხედვით შემოთავაზებულია: $amount — ამ ზღვრის ტოლი ან მეტი თანხა შენაძენად ითვლება; ნაკლები — წვრილმან ხარჯად. დატოვეთ ცარიელი, რომ ერთ შენაძენზე რჩევა არ გამოჩნდეს.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'კატეგორია „$name“ განახლდა';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'This category was removed elsewhere, so the change was not applied';

  @override
  String categoryDialogAdded({required String name}) {
    return 'კატეგორია „$name“ დაემატა';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'პერიოდი „$name“ შეიქმნა';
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
    return 'წარმატებით გადახვედით ახალ პერიოდზე: $name';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'პერიოდი „$name“ განახლდა.';
  }

  @override
  String get periodDialogStartDate => 'დაწყების თარიღი:';

  @override
  String get periodDialogEditTitle => 'პერიოდის რედაქტირება';

  @override
  String get periodDialogNameLabel => 'პერიოდის დასახელება';

  @override
  String get periodDialogEditPreviousEnds =>
      'წინა პერიოდი დასრულდება ამ დაწყების თარიღის წინა დღეს.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'ამით შეიცვლება პერიოდის ადგილი სხვა პერიოდების მიმართ: $names. პერიოდები დაწყების თარიღის მიხედვით ლაგდება, ამიტომ შეიძლება შეიცვალოს გვერდითი პანელის თანმიმდევრობა და მიმდინარე პერიოდი.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '„$name“';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest და $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'პირველი პერიოდის შექმნა';

  @override
  String get periodDialogCreateFirstNameLabel =>
      'პერიოდის დასახელება (მაგ.: თებერვალი 2026)';

  @override
  String get periodDialogCurrencyLabel => 'ძირითადი ვალუტა (მაგ.: GEL, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'დასრულების თარიღი ავტომატურად გამოითვლება: დაწყებიდან 30 დღე ან შემდეგი პერიოდის დაწყებამდე.';

  @override
  String get periodDialogCreateConfirm => 'შექმნა';

  @override
  String get periodDialogGenerateTitle => 'შემდეგი პერიოდის შექმნა';

  @override
  String get periodDialogGenerateNameLabel =>
      'ახალი პერიოდის დასახელება (მაგ.: მარტი 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'კატეგორიები და განმეორებადი დაგეგმილი გადახდები გადაიტანება „$template“ პერიოდიდან. ერთჯერადი გადახდები და ფაქტობრივი ხარჯები არ გადაიტანება.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'წინა პერიოდი ავტომატურად დასრულდება ამ დაწყების თარიღის წინა დღეს.';

  @override
  String get periodDialogGenerateConfirm => 'შექმნა';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': 'თვის $day რიცხვი',
      'two': 'თვის $day რიცხვი',
      'few': 'თვის $day რიცხვი',
      'other': 'თვის $day რიცხვი',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'დაგეგმილი ხარჯის რედაქტირება';

  @override
  String get plannedExpenseTitleNew => 'ახალი დაგეგმილი ხარჯი';

  @override
  String get plannedExpenseDescriptionLabel => 'აღწერა';

  @override
  String get plannedExpenseDescriptionHint => 'მაგ.: ქირა, დაზღვევა';

  @override
  String get plannedExpenseAmountLabel => 'თანხა';

  @override
  String get plannedExpenseAmountHint => 'მაგ.: 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'გადახდის ვადა';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'თვის რიცხვი';

  @override
  String get plannedExpenseDueTypeExact => 'ზუსტი თარიღი';

  @override
  String get plannedExpenseDayLabel => 'რიცხვი (1-31)';

  @override
  String get plannedExpenseDateLabel => 'თარიღი';

  @override
  String get plannedExpenseDatePlaceholder => 'აირჩიეთ თარიღი';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'დაგეგმილი ხარჯი „$description“ განახლდა';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'დაგეგმილი ხარჯი „$description“ დაემატა';
  }

  @override
  String get statsTitle => 'სტატისტიკა';

  @override
  String get statsNoPeriods => 'გრაფიკისთვის პერიოდები ჯერ არ არის.';

  @override
  String get statsAllPeriods => 'ყველა პერიოდი';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'პერიოდების დიაპაზონი';

  @override
  String get statsRangeFromTo => 'თვიდან თვემდე';

  @override
  String get statsRangeApply => 'გამოყენება';

  @override
  String get statsSubjectAll => 'ყველა (დახარჯული და შემოსული)';

  @override
  String get statsGroupTotals => 'ჯამები';

  @override
  String get statsGroupExpenses => 'ხარჯები';

  @override
  String get statsGroupIncome => 'შემოსავლები';

  @override
  String get statsGroupTags => 'ტეგები';

  @override
  String get statsSearchHint => 'ძიება…';

  @override
  String get statsLineSpent => 'დახარჯული';

  @override
  String get statsLineEarned => 'შემოსული';

  @override
  String get statsNoPeriodsInRange => 'ამ დიაპაზონში პერიოდები არ არის.';

  @override
  String get statsNothingRecorded =>
      'ამ დიაპაზონში მონიშნული პუნქტებისთვის არაფერია აღრიცხული.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count გადახდა',
      one: '$count გადახდა',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'ამ პერიოდში არაფერია აღრიცხული.';

  @override
  String get statsPaymentsClose => 'დახურვა';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'ლიმიტი  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return '$host სერვერთან დაცული კავშირი ვერ დამყარდა: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$host სერვერმა $seconds წმ-ში არ უპასუხა.',
      one: '$host სერვერმა $seconds წმ-ში არ უპასუხა.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return '$host სერვერთან დაკავშირება ვერ მოხერხდა: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return '$host სერვერმა უპასუხა $status კოდით; მცდელობა მოგვიანებით განმეორდება.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub ზღუდავს FlatPlan-ის მოთხოვნების სიხშირეს; მცდელობა მოგვიანებით განმეორდება.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab-მა უარყო ტოკენი. შეცვალეთ ის საცავის პარამეტრებში.',
      'github': 'GitHub-მა უარყო ტოკენი. შეცვალეთ ის საცავის პარამეტრებში.',
      'other': 'სერვერმა უარყო ტოკენი. შეცვალეთ ის საცავის პარამეტრებში.',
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
          'GitLab-მა უარყო ტოკენი: $reason. შეცვალეთ ის საცავის პარამეტრებში.',
      'github':
          'GitHub-მა უარყო ტოკენი: $reason. შეცვალეთ ის საცავის პარამეტრებში.',
      'other':
          'სერვერმა უარყო ტოკენი: $reason. შეცვალეთ ის საცავის პარამეტრებში.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return '$host სერვერის სერტიფიკატი არ არის სანდო ან შეიცვალა. ნდობა დაადასტურეთ საცავის პარამეტრებში.';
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
      'gitlab': 'GitLab სერვერის მოულოდნელი პასუხი: $detail',
      'github': 'GitHub სერვერის მოულოდნელი პასუხი: $detail',
      'other': 'სერვერის მოულოდნელი პასუხი: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab სერვერმა $path ფაილის blob id არ დააბრუნა';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub მოთხოვნას ამისამართებს $location მისამართზე.',
      'other': 'სერვერი მოთხოვნას ამისამართებს $location მისამართზე.',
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
          'GitHub პასუხობს HTTP $status კოდით და არ უთითებს გადამისამართების მისამართს.',
      'other':
          'სერვერი პასუხობს HTTP $status კოდით და არ უთითებს გადამისამართების მისამართს.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return '$repository რეპოზიტორის ახალი სახელია $newName. მისთვის შექმენით ახალი საცავი.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return '$repository რეპოზიტორი სხვა მისამართზე გადავიდა. მისთვის შექმენით ახალი საცავი.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          '$repository რეპოზიტორი ვერ მოიძებნა ან ტოკენს მასზე წვდომა არ აქვს. შესაძლოა, მას სახელი შეეცვალა ან წაიშალა.',
      'other':
          '$repository რეპოზიტორი ვერ მოიძებნა. შესაძლოა, მას სახელი შეეცვალა ან წაიშალა.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return '$repository აღარ არის ის რეპოზიტორი, რომლითაც ეს საცავი შეიქმნა. შექმენით ახალი საცავი.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return '$repository რეპოზიტორი GitHub-ზე დაარქივებულია, ამიტომ მასში ცვლილებების გაგზავნა შეუძლებელია.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return '„$branch“ ბრენჩი ვერ მოიძებნა $repository რეპოზიტორში.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '„$path“ ფაილია და არა საქაღალდე.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub „$folder“ საქაღალდის შიგთავსს მხოლოდ ნაწილობრივ აბრუნებს, ამიტომ FlatPlan მის სინქრონიზაციას არ შეასრულებს.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab არ იღებს ცვლილებებს „$branch“ ბრენჩში: $detail. გამოიყენეთ სხვა ბრენჩი ან Maintainer როლის მქონე ტოკენი.',
      'github':
          'GitHub არ იღებს ცვლილებებს „$branch“ ბრენჩში: $detail. შეამოწმეთ, აქვს თუ არა ტოკენს Contents: Read and write უფლება და ხომ არ არის ბრენჩი დაცული.',
      'other':
          'სერვერი არ იღებს ცვლილებებს „$branch“ ბრენჩში: $detail. შეამოწმეთ, აქვს თუ არა ტოკენს write:repository უფლება და ხომ არ არის ბრენჩი დაცული.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'სინქრონიზაციისას სერვერზე მონაცემები გამუდმებით იცვლებოდა; მცდელობა მოგვიანებით განმეორდება.';

  @override
  String get syncProblemUnknown => 'რაღაც შეცდომა მოხდა.';

  @override
  String get syncStatusSyncing => 'სინქრონიზაცია…';

  @override
  String get syncStatusOffline => 'კავშირი არ არის';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ცვლილება მოლოდინში',
      one: '$count ცვლილება მოლოდინში',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'სინქრონიზაცია ვერ მოხერხდა';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'სინქრონიზაცია ვერ მოხერხდა: $problem';
  }

  @override
  String get syncStatusNever => 'ჯერ არ არის სინქრონიზებული';

  @override
  String get syncStatusSyncedNow => 'სინქრონიზებულია ახლახან';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'სინქრონიზებულია $minutes წთ-ის წინ',
      one: 'სინქრონიზებულია $minutes წთ-ის წინ',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'სინქრონიზებულია $hours სთ-ის წინ',
      one: 'სინქრონიზებულია $hours სთ-ის წინ',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'სინქრონიზებულია $days დღის წინ',
      one: 'სინქრონიზებულია $days დღის წინ',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'საჭიროებს ყურადღებას';

  @override
  String get vaultSwitcherTooltip => 'საცავის გადართვა';

  @override
  String get vaultSwitcherManage => 'საცავების მართვა…';

  @override
  String get vaultsDefaultName => 'ჩემი ბიუჯეტი';

  @override
  String get vaultsLastNotRemovable => 'ბოლო საცავის ამოშლა შეუძლებელია.';

  @override
  String get vaultAccessKindUnsupported =>
      'საცავის ეს ტიპი ამ ვერსიაში არ არის მხარდაჭერილი.';

  @override
  String get vaultAccessSecretMissing =>
      'ხელახლა გაიარეთ ავტორიზაცია ამ საცავის პარამეტრებში.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'საქაღალდე „$path“ ვერ მოიძებნა. ხელახლა აირჩიეთ ის საცავის პარამეტრებში.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan-მა ვერ გახსნა „$path“ საქაღალდე: წვდომა უარყოფილია. ხელახლა აირჩიეთ საქაღალდე საცავის პარამეტრებში.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan-მა ვერ გახსნა „$path“ საქაღალდე ($detail). ხელახლა აირჩიეთ საქაღალდე საცავის პარამეტრებში.';
  }

  @override
  String get vaultAccessOpenFailed => 'ამ საცავის გახსნა ვერ მოხერხდა.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'ამ საცავის გახსნა ვერ მოხერხდა: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'საცავების სიის წაკითხვა ვერ მოხერხდა. ის გადატანილია ფაილში $file და შეიქმნა ახალი სია. თქვენი პერიოდების ფაილები ხელუხლებელია.';
  }

  @override
  String get vaultBannerDismiss => 'დახურვა';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ცვლილება სინქრონიზაციას ელოდება.',
      one: '$count ცვლილება სინქრონიზაციას ელოდება.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'საცავის პარამეტრების გახსნა';

  @override
  String vaultRemoveTitle({required String name}) {
    return 'ამოიშალოს „$name“ სიიდან?';
  }

  @override
  String get vaultRemoveBody =>
      'FlatPlan ამ საცავს დაივიწყებს. თქვენი ფაილები არ წაიშლება.';

  @override
  String get vaultRemoveConfirm => 'ამოშლა';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return '„$name“ საცავის ამოშლა ვერ მოხერხდა: $detail';
  }

  @override
  String get vaultRemoveAction => 'ამოშლა';

  @override
  String get vaultListTitle => 'საცავები';

  @override
  String get vaultListNewVault => 'ახალი საცავი';

  @override
  String get vaultListCurrent => 'მიმდინარე';

  @override
  String get vaultListNeedsAttention => 'საჭიროებს ყურადღებას';

  @override
  String get vaultListSyncNow => 'ახლავე სინქრონიზაცია';

  @override
  String get vaultListEdit => 'რედაქტირება';

  @override
  String get vaultKindLocal => 'ლოკალური საქაღალდე';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'მხარდაუჭერელი ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'ტოკენის ვადა ამოიწურა: $date';
  }

  @override
  String get vaultKindTokenExpiresToday => 'ტოკენის ვადა დღეს იწურება';

  @override
  String get vaultKindTokenExpiresTomorrow => 'ტოკენის ვადა ხვალ იწურება';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ტოკენის ვადა $days დღეში იწურება',
      one: 'ტოკენის ვადა $days დღეში იწურება',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'ტოკენის ვადა იწურება: $date';
  }

  @override
  String get vaultFormTitleNew => 'ახალი საცავი';

  @override
  String get vaultFormTitleEdit => 'საცავის რედაქტირება';

  @override
  String get vaultFormMissing => 'ეს საცავი აღარ არსებობს.';

  @override
  String get vaultFormUnsupported =>
      'საცავის ეს ტიპი ამ ვერსიაში არ არის მხარდაჭერილი. მის გასახსნელად განაახლეთ FlatPlan.';

  @override
  String get vaultFormSelectFolder => 'აირჩიეთ საცავის საქაღალდე';

  @override
  String get vaultFormFolderDefault =>
      'საქაღალდის არჩევამდე საცავი აპლიკაციის შიგნით ინახება.';

  @override
  String get vaultFormChooseFolder => 'საქაღალდის არჩევა…';

  @override
  String get vaultFormStoredOnDevice =>
      'ეს საცავი ინახება აპლიკაციის შიგნით, ამ მოწყობილობაზე.';

  @override
  String get connectAddressMissing => 'ჯერ შეიყვანეთ სერვერის მისამართი.';

  @override
  String get connectTokenMissing => 'ჯერ შეიყვანეთ წვდომის ტოკენი.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab-მა უარყო ეს ტოკენი. შეამოწმეთ და სცადეთ ხელახლა.',
      'github': 'GitHub-მა უარყო ეს ტოკენი. შეამოწმეთ და სცადეთ ხელახლა.',
      'other': 'სერვერმა უარყო ეს ტოკენი. შეამოწმეთ და სცადეთ ხელახლა.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'ამ რეპოზიტორის წაკითხვა შეგიძლიათ, მაგრამ მასში ცვლილებების გაგზავნა — არა.';

  @override
  String get connectRepositoryArchived =>
      'ეს რეპოზიტორი დაარქივებულია, ამიტომ მასში ცვლილებების გაგზავნა შეუძლებელია.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'ამ ტოკენს წაკითხვა შეუძლია, ჩაწერა — არა. შექმენით ტოკენი Contents: Read and write უფლებით.',
      'other':
          'ამ ტოკენს წაკითხვა შეუძლია, ჩაწერა — არა. შექმენით ტოკენი Repository: Read and Write უფლებით.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'ამ classic ტოკენს პრივატულ რეპოზიტორებზე წვდომა არ აქვს. შექმენით fine-grained ტოკენი ქვემოთ მოცემული ღილაკით.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'ამ legacy ტოკენს „api“ scope სჭირდება. შექმენით ახალი ტოკენი ამ scope-ით ან fine-grained ტოკენი ქვემოთ ჩამოთვლილი უფლებებით.';

  @override
  String connectNoGiteaApi({required String address}) {
    return '$address მისამართზე Gitea ან Forgejo API ვერ მოიძებნა. შეამოწმეთ მისამართი.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'სერვერი მოთხოვნას ამისამართებს $server მისამართზე. გამოიყენეთ ეს მისამართი.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'ამ სერვერზე გაშვებულია ვერსია $version; FlatPlan საჭიროებს Gitea ან Forgejo 1.$minimumMinor ან უფრო ახალ ვერსიას.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return '$host სერვერმა უპასუხა $status კოდით. ცოტა ხანში სცადეთ ხელახლა.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub ზღუდავს FlatPlan-ის მოთხოვნების სიხშირეს. ცოტა ხანში სცადეთ ხელახლა.';

  @override
  String connectUnexpected({required String detail}) {
    return 'მოულოდნელი შეცდომა: $detail';
  }

  @override
  String get connectFolderChecking => 'საქაღალდის შემოწმება…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ნაპოვნია პერიოდების $count ფაილი',
      one: 'ნაპოვნია პერიოდების $count ფაილი',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'აქ პერიოდების ფაილები ჯერ არ არის, ისინი პირველი სინქრონიზაციისას შეიქმნება';

  @override
  String get connectFolderMissing =>
      'საქაღალდე ვერ მოიძებნა, ის პირველი სინქრონიზაციისას შეიქმნება';

  @override
  String get connectFolderNewRepository =>
      'ახალი რეპოზიტორი, ბრენჩი პირველი სინქრონიზაციისას შეიქმნება';

  @override
  String get connectFolderUnreadable => 'საქაღალდის წაკითხვა ვერ მოხერხდა';

  @override
  String get connectListHintPublicRepository =>
      'საჯარო რეპოზიტორი? ჩასვით owner/repo.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'ამ ტოკენს არც ერთი პრივატული რეპოზიტორი არ აქვს მინიჭებული. ტოკენის შექმნისას აირჩიეთ რეპოზიტორი Repository access განყოფილებაში ან ჩასვით owner/repo.';

  @override
  String get remoteFormConnect => 'დაკავშირება';

  @override
  String get remoteFormTokenStored => 'ტოკენი შენახულია';

  @override
  String get remoteFormReplaceToken => 'ტოკენის შეცვლა';

  @override
  String get remoteFormConnected => 'დაკავშირებულია';

  @override
  String get remoteFormTokenVerified => 'ტოკენი დადასტურებულია';

  @override
  String get remoteFormHttpAllowed => 'შიდა სერვერებისთვის დაშვებულია http://.';

  @override
  String get remoteFormTokenHelpTitle => 'როგორ შევქმნათ ტოკენი';

  @override
  String get remoteFormStepToken => 'ტოკენი';

  @override
  String get remoteFormStepRepository => 'რეპოზიტორი';

  @override
  String get remoteFormStepLocation => 'მდებარეობა';

  @override
  String get remoteFormLocation => 'მდებარეობა';

  @override
  String get remoteFormChangeLocationHint =>
      'სხვა რეპოზიტორის ან საქაღალდის გამოსაყენებლად შექმენით ახალი საცავი.';

  @override
  String get remoteFormTrustedCertificate => 'სანდო სერტიფიკატი';

  @override
  String get remoteFormTrustAgain => 'ხელახლა ნდობა';

  @override
  String get remoteFormBranch => 'ბრენჩი';

  @override
  String get remoteFormBranchWillBeCreated =>
      'შეიქმნება პირველი სინქრონიზაციისას';

  @override
  String get remoteFormRepository => 'რეპოზიტორი';

  @override
  String get remoteFormFolder => 'საქაღალდე';

  @override
  String get remoteFormFolderHelper =>
      'ცარიელი ველი ნიშნავს რეპოზიტორის ძირეულ საქაღალდეს.';

  @override
  String get vaultFormName => 'დასახელება';

  @override
  String get vaultFormNameRequired => 'მიუთითეთ საცავის დასახელება.';

  @override
  String get vaultFormCreateVault => 'საცავის შექმნა';

  @override
  String get remoteFormBack => 'უკან';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'საცავის შენახვა ვერ მოხერხდა: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'შენახული ტოკენის წაკითხვა ვერ მოხერხდა: $detail';
  }

  @override
  String get remoteFormTrustTitle => 'ენდობით ამ სერტიფიკატს?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return '$host სერვერმა წარმოადგინა სერტიფიკატი, რომელსაც თქვენი სისტემა არ ენდობა.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'სუბიექტი: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'მიღებული იქნება მხოლოდ ზუსტად ეს სერტიფიკატი. სანამ ენდობით, შეადარეთ მისი ანაბეჭდი თქვენი სერვერის ანაბეჭდს.';

  @override
  String get remoteFormTrustConfirm => 'ნდობა';

  @override
  String get gitlabFormSelfHosted => 'საკუთარ სერვერზე განთავსებული ინსტანცია';

  @override
  String get gitlabFormInstanceUrl => 'ინსტანციის URL';

  @override
  String get gitlabFormProject => 'პროექტი';

  @override
  String get gitlabFormProjectHint =>
      'ძიებისთვის აკრიფეთ ტექსტი ან ჩასვით group/repo';

  @override
  String get gitlabFormAvatarsForbidden =>
      'პროექტების ლოგოებისთვის ტოკენს Avatar: Read უფლება სჭირდება; მათ ნაცვლად ნაჩვენებია ინიციალები.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (რეკომენდებული)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. „Group and project access“ განყოფილებაში აირჩიეთ საცავის რეპოზიტორი და მიანიჭეთ უფლებები Project: Read, Branch: Read, Repository: Read და Commit: Create; პროექტების ლოგოების სანახავად დაამატეთ Avatar: Read. User ჩანართზე მიანიჭეთ Project: Read. ხელმისაწვდომია ყველა ტარიფზე, GitLab 19.2 ვერსიიდან.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Scope „api“. საჭიროა GitLab 18.10 ვერსიაზე ძველ ინსტანციებზე. ადმინისტრატორებს შეუძლიათ legacy ტოკენების დაბლოკვა მათ მიერ დადგენილი თარიღის შემდეგ; ამ შემთხვევაში GitLab პასუხში მიუთითებს fine-grained უფლებებს, რომლებიც მათ ნაცვლად უნდა გამოიყენოთ.';

  @override
  String get giteaFormServerUrl => 'სერვერის URL';

  @override
  String get giteaFormToken => 'წვდომის ტოკენი';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'დაკავშირებულია: $server';
  }

  @override
  String get giteaFormRepositoryHint =>
      'ძიებისთვის აკრიფეთ ტექსტი ან ჩასვით owner/repo';

  @override
  String get giteaFormPublicRepositoryHint =>
      'საჯარო რეპოზიტორი? აკრიფეთ მისი სახელი ან ჩასვით owner/repo.';

  @override
  String get giteaFormTokenHelp =>
      'User settings → Applications განყოფილებაში შექმენით ახალი ტოკენი. მიეცით მას სახელი, „Repository and organization access“ პარამეტრში აირჩიეთ „All“ (ან, თუ სერვერი ამის საშუალებას იძლევა, ის რეპოზიტორები, რომლებიც საცავს სჭირდება), ხოლო „repository“ უფლებისთვის აირჩიეთ წაკითხვა და ჩაწერა. სხვა არაფერია საჭირო. ტოკენი მხოლოდ ერთხელ გამოჩნდება; დააკოპირეთ ის, სანამ გვერდს დატოვებთ.';

  @override
  String get githubFormCreateToken => 'ტოკენის შექმნა GitHub-ზე';

  @override
  String get githubFormConnected => 'დაკავშირებულია GitHub-თან';

  @override
  String get githubFormRepositoryHint => 'გაფილტრეთ სია ან ჩასვით owner/repo';

  @override
  String get githubFormTokenHelpTitle => 'რა სჭირდება ტოკენს';

  @override
  String get githubFormTokenHelp =>
      '„Repository access“ განყოფილებაში აირჩიეთ „Only select repositories“ და მონიშნეთ თქვენი ბიუჯეტის რეპოზიტორი. „Contents: Read and write“ უკვე დაყენებულია. მოქმედების ვადა შეგიძლიათ შეცვალოთ, „No expiration“ ვარიანტის ჩათვლით. დააჭირეთ „Generate token“ ღილაკს და ჩასვით ტოკენი აქ: GitHub მას მხოლოდ ერთხელ აჩვენებს.';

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
    return 'ნაბიჯი $number, სულ $count: $label';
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
