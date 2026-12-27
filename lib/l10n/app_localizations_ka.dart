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
    return 'საცავი: $kind';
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
  String get dashboardCheckAgain => 'ხელახლა შემოწმება';

  @override
  String get dashboardEmptyFolderHint =>
      'თუ საქაღალდე განზრახ დაცალეთ, FlatPlan-ს შეუძლია მასში მუშაობა თავიდან დაიწყოს.';

  @override
  String get dashboardUseEmptyFolder =>
      'ამ საქაღალდის არსებული სახით გამოყენება';

  @override
  String get commonPlannedExceedsLimit => 'დაგეგმილი ხარჯები ლიმიტს აჭარბებს';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'დაგეგმილი შემოსავლები მოსალოდნელ თანხას აჭარბებს';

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
  String get categoryTilePlannedIncomeReceived =>
      'დაგეგმილი შემოსავალი: მიღებულია';

  @override
  String get categoryTilePlannedIncomePending =>
      'დაგეგმილი შემოსავალი: მოლოდინში';

  @override
  String get categoryTilePlannedIncomeOverdue =>
      'დაგეგმილი შემოსავალი: ვადაგადაცილებული';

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
      other: 'საცავში პერიოდების ფაილების $count ასლია',
      one: 'საცავში პერიოდის ფაილის $count ასლია',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'ასლების ნახვა';

  @override
  String get periodCopyListHintLocal =>
      'თითოეულ ამ ფაილში პერიოდის მეორე ვერსიაა: ის ან სინქრონიზაციის პროგრამამ შექმნა, ან FlatPlan-მა, როცა პერიოდი ერთდროულად ორ ადგილას შეიცვალა. FlatPlan პერიოდს მისი ძირითადი ფაილიდან აჩვენებს და ასლებს არასოდეს შლის. შეადარეთ თითოეული ასლი პერიოდს, FlatPlan-ში შეიყვანეთ ის, რაც აკლია, შემდეგ კი წაშალეთ ასლი საცავის საქაღალდიდან.';

  @override
  String get periodCopyListHintRemote =>
      'თითოეულ ამ ფაილში პერიოდის მეორე ვერსიაა: ის FlatPlan-მა შექმნა, როცა პერიოდი ერთდროულად ორ ადგილას შეიცვალა. FlatPlan პერიოდს მისი ძირითადი ფაილიდან აჩვენებს და ასლებს არასოდეს შლის. შეადარეთ თითოეული ასლი პერიოდს, FlatPlan-ში შეიყვანეთ ის, რაც აკლია, შემდეგ კი წაშალეთ ასლი სერვერზე, საცავის საქაღალდიდან: ამ მოწყობილობიდან მას FlatPlan შემდეგი სინქრონიზაციისას ამოშლის.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return '„$period“ პერიოდის ასლი, შეცვლილია: $copyChanged · FlatPlan აჩვენებს $mainFile ფაილს, შეცვლილია: $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'შეიცავს იმავე მონაცემებს, რასაც პერიოდი: შეგიძლიათ წაშალოთ.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return '„$period“ პერიოდის ცვლილებები ჯერ არ არის შენახული: $reason. FlatPlan ამ ცვლილებებს ინარჩუნებს და შეინახავს, როცა შეძლებს.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'საცავის საქაღალდე „$path“ ვერ მოიძებნა';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'საცავის საქაღალდეში „$path“ პერიოდების ფაილები აღარ არის';
  }

  @override
  String get periodSaveReasonVaultUnavailable => 'საცავის გახსნა ვერ ხერხდება';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return '„$period“ პერიოდი სხვაგანაც შეიცვალა. შენახულია თქვენი ვერსია; მეორე ვერსია ინახება ფაილში $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return '„$period“ პერიოდი სხვაგან უფრო გვიან შეიცვალა და ნაჩვენებია ის ვერსია. თქვენი ცვლილება ინახება ფაილში $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return '$mainFile ფაილის წაკითხვა ვერ მოხერხდა ან ის გამუდმებით იცვლებოდა, ამიტომ „$period“ პერიოდში შეტანილი თქვენი ცვლილება სხვა ფაილშია შენახული: $file.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return '„$period“ პერიოდის ცვლილებების შენახვა ჯერ ვერ მოხერხდა: $reason. FlatPlan ამ ცვლილებებს ინარჩუნებს და შენახვას ხელახლა ეცდება.';
  }

  @override
  String get periodSaveNotResponding =>
      'საცავის საქაღალდე არ პასუხობს. FlatPlan თქვენს ცვლილებებს ინარჩუნებს და შეინახავს, როცა საქაღალდე უპასუხებს.';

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
  String get categoryDetailRemovePlannedIncomeTitle =>
      'წაიშალოს დაგეგმილი შემოსავალი?';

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
  String get categoryDetailIncomeCommentLabel =>
      'კომენტარი / წყარო (არასავალდებულო)';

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
      'ეს კატეგორია სხვაგან წაიშალა, ამიტომ ცვლილება არ განხორციელდა';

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
    return 'პერიოდი „$name“ არ შეიქმნა: $reason';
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
  String get plannedIncomeTitleEdit => 'დაგეგმილი შემოსავლის რედაქტირება';

  @override
  String get plannedExpenseTitleNew => 'ახალი დაგეგმილი ხარჯი';

  @override
  String get plannedIncomeTitleNew => 'ახალი დაგეგმილი შემოსავალი';

  @override
  String get plannedExpenseDescriptionLabel => 'აღწერა';

  @override
  String get plannedExpenseDescriptionHint => 'მაგ.: ქირა, დაზღვევა';

  @override
  String get plannedIncomeDescriptionHint => 'მაგ.: ხელფასი, პრემია';

  @override
  String get plannedExpenseAmountLabel => 'თანხა';

  @override
  String get plannedExpenseAmountHint => 'მაგ.: 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'გადახდის ვადა';

  @override
  String get plannedIncomeDueDateTitle => 'მოსალოდნელი თარიღი';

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
  String plannedIncomeUpdated({required String description}) {
    return 'დაგეგმილი შემოსავალი „$description“ განახლდა';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'ეს დაგეგმილი ხარჯი სხვაგან წაიშალა, ამიტომ ცვლილება არ განხორციელდა';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'ეს დაგეგმილი შემოსავალი სხვაგან წაიშალა, ამიტომ ცვლილება არ განხორციელდა';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'დაგეგმილი ხარჯი „$description“ დაემატა';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'დაგეგმილი შემოსავალი „$description“ დაემატა';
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
  String statsChartTooltipExpected({required String amount}) {
    return 'მოსალოდნელი  $amount';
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
    return 'საცავის საქაღალდეში „$path“ პერიოდების ფაილები აღარ არის. თუ საქაღალდე დისკზე ან საერთო ქსელურ რესურსზეა, ხელახლა დააკავშირეთ ეს დისკი ან რესურსი.';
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
    return 'S3 სერვერისთვის უცნობია წვდომის გასაღები $accessKeyId. შეცვალეთ ის საცავის პარამეტრებში.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'S3 სერვერმა არ მიიღო წვდომის გასაღების ($accessKeyId) ხელმოწერა: საიდუმლო გასაღები არასწორია ან პროქსი ცვლის მოთხოვნებს. შეამოწმეთ გასაღები საცავის პარამეტრებში.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'წვდომის გასაღებს არ აქვს ფაილების სიის ნახვის უფლება მდებარეობაზე $location. მიანიჭეთ მას ეს უფლება ან შეამოწმეთ გასაღები საცავის პარამეტრებში.',
      'read':
          'წვდომის გასაღებს არ აქვს წაკითხვის უფლება მდებარეობაზე $location. მიანიჭეთ მას ეს უფლება ან შეამოწმეთ გასაღები საცავის პარამეტრებში.',
      'write':
          'წვდომის გასაღებს არ აქვს ჩაწერის უფლება მდებარეობაზე $location. მიანიჭეთ მას ეს უფლება ან შეამოწმეთ გასაღები საცავის პარამეტრებში.',
      'other':
          'წვდომის გასაღებს არ აქვს წაშლის უფლება მდებარეობაზე $location. მიანიჭეთ მას ეს უფლება ან შეამოწმეთ გასაღები საცავის პარამეტრებში.',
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
          'წვდომის გასაღებს არ აქვს ფაილების სიის ნახვის უფლება მდებარეობაზე $location ($detail). მიანიჭეთ მას ეს უფლება ან შეამოწმეთ გასაღები საცავის პარამეტრებში.',
      'read':
          'წვდომის გასაღებს არ აქვს წაკითხვის უფლება მდებარეობაზე $location ($detail). მიანიჭეთ მას ეს უფლება ან შეამოწმეთ გასაღები საცავის პარამეტრებში.',
      'write':
          'წვდომის გასაღებს არ აქვს ჩაწერის უფლება მდებარეობაზე $location ($detail). მიანიჭეთ მას ეს უფლება ან შეამოწმეთ გასაღები საცავის პარამეტრებში.',
      'other':
          'წვდომის გასაღებს არ აქვს წაშლის უფლება მდებარეობაზე $location ($detail). მიანიჭეთ მას ეს უფლება ან შეამოწმეთ გასაღები საცავის პარამეტრებში.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return '$bucket ბაკეტი ვერ მოიძებნა. შესაძლოა, ის წაშლილია ან წვდომის გასაღები მას ვერ ხედავს.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return '$bucket ბაკეტი მდებარეობს რეგიონში $region. შექმენით ახალი საცავი ამ რეგიონითა და მისი ენდპოინტით.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'სერვერი $bucket ბაკეტის მოთხოვნებს სხვა მისამართზე ამისამართებს. შეამოწმეთ ენდპოინტი და რეგიონი და შექმენით ახალი საცავი სწორი მონაცემებით.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return '$host სერვერმა უარყო მოთხოვნა, რადგან ამ მოწყობილობის საათი არასწორია. გაასწორეთ თარიღი და დრო, შემდეგ კი ხელახლა შეასრულეთ სინქრონიზაცია.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'სერვერმა $location საქაღალდის შიგთავსი მხოლოდ ნაწილობრივ დააბრუნა, ამიტომ FlatPlan მის სინქრონიზაციას არ შეასრულებს. შეამოწმეთ სერვერი ან გამოიყენეთ საქაღალდე, რომელშიც ნაკლები ფაილია.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return '$location საქაღალდეში მარკერის ფაილი .flatplan-vault აღარ არის: საქაღალდე დაცალეს ან სხვა საქაღალდით შეცვალეს, მისი ფაილები სასიცოცხლო ციკლის წესმა წაშალა ან გასაღები ახლა სხვა ბაკეტს ხედავს. FlatPlan მის სინქრონიზაციას არ შეასრულებს, ამიტომ ამ მოწყობილობიდან არაფერი წაიშლება. გამორთეთ სასიცოცხლო ციკლის ყველა წესი, რომელიც ამ საქაღალდის ფაილებს შლის, შემდეგ კი შექმენით ახალი საცავი ამ საქაღალდისთვის.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return '$location საქაღალდე ახლა სხვა საცავს ეკუთვნის: მისი მარკერის ფაილი .flatplan-vault შეიცვალა. FlatPlan მის სინქრონიზაციას არ შეასრულებს. შექმენით ახალი საცავი ამ საქაღალდისთვის.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return '$location ფაილის ზომაა $megabytes მბ — ის უფრო დიდია, ვიდრე ნებისმიერი ფაილი, რომელსაც FlatPlan წერს. გადაიტანეთ ის საცავის საქაღალდიდან სხვა ადგილას.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return '$location ტექსტური ფაილი არ არის, ამიტომ ის ბიუჯეტის ფაილი ვერ იქნება. გადაიტანეთ ის საცავის საქაღალდიდან სხვა ადგილას.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'სერვერმა საქაღალდის ფაილების სიის ნაცვლად დააბრუნა $value. შეამოწმეთ ენდპოინტი და დამისამართება.',
      'otherBucket':
          'სერვერმა ამ საცავის ბაკეტის ნაცვლად სხვა ბაკეტის ფაილების სია დააბრუნა: $value. შეამოწმეთ ენდპოინტი და დამისამართება.',
      'otherPrefix':
          'სერვერმა მოთხოვნილი საქაღალდის ნაცვლად სხვა საქაღალდის ფაილების სია დააბრუნა ($value).',
      'noTruncationFlag':
          'სერვერის დაბრუნებულ სიაში არ არის მითითებული, აქვს თუ არა მას გაგრძელება.',
      'entryIncomplete':
          'სერვერის დაბრუნებულ სიაში არის ფაილი, რომლის სახელი, ვერსია ან ზომა მითითებული არ არის.',
      'subfolderIncomplete':
          'სერვერის დაბრუნებულ სიაში არის ქვესაქაღალდე, რომლის სახელი მითითებული არ არის.',
      'keyOutsideFolder':
          'სერვერის დაბრუნებულ სიაში არის ელემენტი, რომელიც ამ საქაღალდის გარეთაა: $value.',
      'probeObjectExists':
          'სერვერი იუწყება, რომ ახალი, შემთხვევითი სახელის მქონე სატესტო ფაილი უკვე არსებობს, ამიტომ გარანტია არ არის, რომ ის არსებულ ფაილზე გადაწერას არ დაუშვებს.',
      'other': 'სერვერის პასუხის წაკითხვა შეუძლებელია.',
    });
    return '$_temp0 FlatPlan არ ასრულებს სინქრონიზაციას, თუ სერვერის პასუხს ვერ ენდობა.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'ჯერ შეიყვანეთ ენდპოინტი.',
      'region': 'ჯერ შეიყვანეთ რეგიონი.',
      'bucket': 'ჯერ შეიყვანეთ ბაკეტის სახელი.',
      'accessKeyId': 'ჯერ შეიყვანეთ წვდომის გასაღების ID.',
      'secretAccessKey': 'ჯერ შეიყვანეთ წვდომის საიდუმლო გასაღები.',
      'other': 'ჯერ ყველა ველი შეავსეთ.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'შეიყვანეთ ენდპოინტი https://host ან https://host:port ფორმატით და ბოლოში არაფერი დაამატოთ.',
      'region':
          'რეგიონი შეიძლება შეიცავდეს მხოლოდ ასოებს, ციფრებს, წერტილებს, დეფისებსა და ქვედა ტირეებს, მაგალითად: eu-west-3.',
      'bucket':
          'ბაკეტის სახელი შეიძლება შეიცავდეს მხოლოდ ასოებს, ციფრებს, წერტილებს, დეფისებსა და ქვედა ტირეებს და არ შეიძლება იყოს მხოლოდ „.“ ან „..“.',
      'folder':
          'საქაღალდის მისამართში არც ერთი სახელი არ შეიძლება იყოს „.“ ან „..“.',
      'accessKeyId':
          'წვდომის გასაღების ID არ შეიცავს ჰარებსა და დახრილ ხაზებს.',
      'other': 'შეამოწმეთ ეს ველი.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'ვარიანტი „ბაკეტი ჰოსტის სახელში“ ბაკეტის სახელს სერვერის ჰოსტის სახელის წინ წერს, რაც IP მისამართის ან localhost-ის შემთხვევაში შეუძლებელია. აირჩიეთ „ბაკეტი ენდპოინტის შემდეგ“.',
      'capitals':
          'ვარიანტი „ბაკეტი ჰოსტის სახელში“ ბაკეტის სახელს ჰოსტის სახელში წერს, ჰოსტის სახელი კი დიდ ასოებსა და ქვედა ტირეებს ვერ შეიცავს. აირჩიეთ „ბაკეტი ენდპოინტის შემდეგ“.',
      'other':
          'როცა ბაკეტის სახელში წერტილებია, „ბაკეტი ჰოსტის სახელში“ ვარიანტით მიღებული მისამართი სერვერის https სერტიფიკატს არ შეესაბამება. აირჩიეთ „ბაკეტი ენდპოინტის შემდეგ“.',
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
          'სერვერისთვის უცნობია წვდომის გასაღების ID $accessKeyId. შეამოწმეთ და სცადეთ ხელახლა.',
      'other':
          'სერვერმა არ მიიღო ხელმოწერა: წვდომის საიდუმლო გასაღები არ შეესაბამება ID-ს $accessKeyId ან პროქსი ცვლის მოთხოვნებს. შეამოწმეთ და სცადეთ ხელახლა.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return '$host სერვერთან დაცული კავშირი ვერ დამყარდა ($detail). თუ სერვერი https-ს არ იყენებს, ენდპოინტს წინ მიუწერეთ http://.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'ამ გასაღებს საქაღალდის წაკითხვა შეუძლია, მასში ჩაწერა — არა. მიანიჭეთ მას საქაღალდეში ობიექტების ჩაწერისა და წაშლის უფლება ან გამოიყენეთ სხვა გასაღები.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'ამ გასაღებს საქაღალდის წაკითხვა შეუძლია, მასში ჩაწერა — არა ($detail). მიანიჭეთ მას საქაღალდეში ობიექტების ჩაწერისა და წაშლის უფლება ან გამოიყენეთ სხვა გასაღები.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'ამ გასაღებს საქაღალდეში ჩაწერა შეუძლია, იქიდან წაშლა — არა, FlatPlan-ს კი ორივე სჭირდება. შემოწმების შემდეგ საქაღალდეში დარჩა ფაილი, რომლის სახელის დასაწყისია .flatplan-probe; FlatPlan მას არ ითვალისწინებს და შეგიძლიათ წაშალოთ.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'ამ გასაღებს საქაღალდეში ჩაწერა შეუძლია, იქიდან წაშლა — არა ($detail), FlatPlan-ს კი ორივე სჭირდება. შემოწმების შემდეგ საქაღალდეში დარჩა ფაილი, რომლის სახელის დასაწყისია .flatplan-probe; FlatPlan მას არ ითვალისწინებს და შეგიძლიათ წაშალოთ.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'ამ საქაღალდეში არის .flatplan-vault ფაილი, რომელიც FlatPlan-ს არ ჩაუწერია (მისი დასაწყისია „$detail“). გამოიყენეთ სხვა საქაღალდე.';
  }

  @override
  String get connectS3OtherVault =>
      'ამ გასაღებით საცავის საქაღალდის ნაცვლად სხვა საქაღალდე იხსნება: .flatplan-vault ფაილი იქ არ არის ან სხვა საცავს ეკუთვნის. გამოიყენეთ ამ საცავის ბაკეტის გასაღები.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return '$bucket ბაკეტი მდებარეობს რეგიონში $region. შეიყვანეთ ეს რეგიონი და, თუ პროვაიდერს თითოეული რეგიონისთვის ცალკე ენდპოინტი აქვს, ამ რეგიონის ენდპოინტიც.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'სერვერი $bucket ბაკეტის მოთხოვნებს სხვა მისამართზე ამისამართებს. შეამოწმეთ ენდპოინტი და რეგიონი.';
  }

  @override
  String get vaultKindS3 => 'S3-თან თავსებადი საცავი';

  @override
  String get s3FormEndpoint => 'ენდპოინტი';

  @override
  String get s3FormRegion => 'რეგიონი';

  @override
  String get s3FormAddressing => 'დამისამართება';

  @override
  String get s3FormAddressingPath =>
      'ბაკეტი ენდპოინტის შემდეგ (ენდპოინტი/ბაკეტი)';

  @override
  String get s3FormAddressingVirtualHost =>
      'ბაკეტი ჰოსტის სახელში (ბაკეტი.ენდპოინტი)';

  @override
  String get s3FormBucket => 'ბაკეტი';

  @override
  String get s3FormFolderHelper => 'ცარიელი ველი ნიშნავს მთელ ბაკეტს.';

  @override
  String get s3FormAccessKeyId => 'წვდომის გასაღების ID';

  @override
  String get s3FormSecretAccessKey => 'წვდომის საიდუმლო გასაღები';

  @override
  String get s3FormHelpTitle => 'სად მოვძებნოთ ეს მონაცემები';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: ბაკეტის რეგიონის ენდპოინტი, მაგალითად: https://s3.eu-central-1.amazonaws.com. გამოიყენეთ IAM მომხმარებლის წვდომის გასაღები, რომლის პოლიტიკა ბაკეტზე საქაღალდის პრეფიქსისთვის უშვებს s3:ListBucket მოქმედებას, საქაღალდის ობიექტებზე კი — s3:GetObject, s3:PutObject და s3:DeleteObject მოქმედებებს. სხვა არაფერია საჭირო.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: ენდპოინტია https://<ანგარიშის ID>.r2.cloudflarestorage.com, რეგიონი კი — auto. შექმენით R2 API ტოკენი Object Read & Write უფლებით, მხოლოდ ამ ბაკეტისთვის.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: ენდპოინტია https://s3.<რეგიონი>.backblazeb2.com, როგორც ბაკეტის გვერდზეა ნაჩვენები. შექმენით აპლიკაციის გასაღები მხოლოდ ამ ბაკეტისთვის. B2 ინახავს ფაილის ყველა გადაწერილ ვერსიას, სანამ მათ სასიცოცხლო ციკლის წესი არ წაშლის.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO და სხვა სერვერები, რომლებსაც თავად მართავთ: ჩვეულებრივ, „ბაკეტი ენდპოინტის შემდეგ“ და ის რეგიონი, რომელიც სერვერის პარამეტრებშია მითითებული.';

  @override
  String get s3FormHelpLifecycle =>
      'არასოდეს დაუშვათ, რომ სასიცოცხლო ციკლის წესმა საქაღალდის ფაილები წაშალოს: ბიუჯეტის ფაილები ყველა მოწყობილობაზე წაიშლება, FlatPlan კი ამას მხოლოდ მაშინ შეამჩნევს, როცა მარკერის ფაილი .flatplan-vault უკვე აღარ იქნება.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'საქაღალდეში არის კიდევ $count სხვა ფაილი, მათი სინქრონიზაციაც მოხდება.',
      one:
          'საქაღალდეში არის კიდევ $count სხვა ფაილი, მისი სინქრონიზაციაც მოხდება.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'ეს სერვერი არ ამოწმებს, ხომ არ შევიდა ცვლილებები ერთსა და იმავე მომენტში. ერიდეთ ერთი და იმავე პერიოდის ორ მოწყობილობაზე ერთდროულად რედაქტირებას.';

  @override
  String get s3FormKeyStored => 'გასაღები შენახულია';

  @override
  String get s3FormReplaceKey => 'გასაღების შეცვლა';

  @override
  String get s3FormChangeLocationHint =>
      'სხვა ბაკეტის ან საქაღალდის გამოსაყენებლად შექმენით ახალი საცავი.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'ბაკეტი ენდპოინტის შემდეგ',
      'other': 'ბაკეტი ჰოსტის სახელში',
    });
    return 'რეგიონი: $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'შენახული გასაღების წაკითხვა ვერ მოხერხდა: $detail';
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
      'სერვერმა უარყო მომხმარებლის სახელი ან აპის პაროლი. შეცვალეთ ისინი საცავის პარამეტრებში.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'საქაღალდე $folder სერვერზე არ არის. თუ ის დისკზეა, რომელიც მიერთებული არ არის, მიაერთეთ დისკი.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'საქაღალდეში ამ საცავის მარკერის ფაილი $marker აღარ არის. თუ საქაღალდე დისკზეა, რომელიც მიერთებული არ არის, მიაერთეთ დისკი. სხვა შემთხვევაში გახსენით საცავის პარამეტრები და შეამოწმეთ საქაღალდე; ნუ ამოშლით საცავს: მასშია ცვლილებები, რომლებიც ჯერ არ არის სინქრონიზებული.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'სერვერმა $name ფაილის ვერსია (ETag) არ მიუთითა, ამიტომ FlatPlan-ს მისი უსაფრთხო სინქრონიზაცია არ შეუძლია.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          '$name ტექსტური ფაილი არ არის. გადაიტანეთ ის საცავის საქაღალდიდან სხვა ადგილას.',
      'tooLarge':
          '$name ფაილი 4 მბ-ზე დიდია. გადაიტანეთ ის საცავის საქაღალდიდან სხვა ადგილას.',
      'other':
          'FlatPlan-ს არ შეუძლია შეინახოს ფაილი სახელით $name. შეუცვალეთ მას სახელი სერვერზე.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'სერვერმა ამ საქაღალდეში ფაილების შეცვლა არ დაუშვა (HTTP $status). შეამოწმეთ, აქვს თუ არა ანგარიშს იქ ჩაწერის უფლება.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'სერვერზე ამ საქაღალდისთვის ადგილი აღარ არის.';

  @override
  String get connectWebDavAddressMissing =>
      'ჯერ შეიყვანეთ საქაღალდის მისამართი.';

  @override
  String get connectWebDavUserMissing => 'შეიყვანეთ მომხმარებლის სახელი.';

  @override
  String get connectWebDavPasswordMissing => 'შეიყვანეთ აპის პაროლი.';

  @override
  String get connectWebDavAddressInvalid =>
      'ეს საქაღალდის მისამართი არ არის. მისამართის დასაწყისში მიუთითეთ https:// და სერვერის სახელი.';

  @override
  String get connectWebDavCredentialsRejected =>
      'სერვერმა უარყო ეს მომხმარებლის სახელი ან აპის პაროლი. შეამოწმეთ და სცადეთ ხელახლა.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return '$address მისამართზე WebDAV საქაღალდე არ პასუხობს. შეამოწმეთ მისამართი.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'ამ მისამართიდან ხდება გადამისამართება $location მისამართზე.';
  }

  @override
  String get connectWebDavUseAddress => 'ამ მისამართის გამოყენება';

  @override
  String get connectWebDavReadOnly =>
      'ამ ანგარიშს საქაღალდის წაკითხვა შეუძლია, მასში ფაილების შეცვლა — არა.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'სერვერი უკვე არსებულ ფაილს ახალი ფაილით ცვლის. FlatPlan-ს ამ სერვერთან უსაფრთხო სინქრონიზაცია არ შეუძლია.',
      'ignoresIfMatch':
          'ფაილის შეცვლისას სერვერი ფაილების ვერსიებს არ ითვალისწინებს. FlatPlan-ს ამ სერვერთან უსაფრთხო სინქრონიზაცია არ შეუძლია.',
      'hidesDotFiles':
          'სერვერი სიაში არ აჩვენებს ფაილებს, რომელთა სახელი წერტილით იწყება. FlatPlan-ს ამ სერვერთან უსაფრთხო სინქრონიზაცია არ შეუძლია.',
      'noVersions':
          'სერვერი ფაილების ვერსიებს (ETags) არ უთითებს. FlatPlan-ს ამ სერვერთან უსაფრთხო სინქრონიზაცია არ შეუძლია.',
      'weakVersions':
          'სერვერი ფაილების მხოლოდ არასაიმედო ვერსიებს უთითებს; ხშირად ამის მიზეზი სერვერის ჩამორჩენილი საათია. FlatPlan-ს ამ სერვერთან უსაფრთხო სინქრონიზაცია არ შეუძლია.',
      'tagsDiffer':
          'სერვერი ერთსა და იმავე ფაილს სხვადასხვა ვერსიას უთითებს. FlatPlan-ს ამ სერვერთან უსაფრთხო სინქრონიზაცია არ შეუძლია.',
      'other':
          'სერვერი ფაილის შეცვლას არ უშვებს მაშინაც, როცა მისი მიმდინარე ვერსიაა მითითებული. FlatPlan-ს ამ სერვერთან უსაფრთხო სინქრონიზაცია არ შეუძლია.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'არც საქაღალდე $parent არსებობს. შეამოწმეთ მისამართი.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'ამ საქაღალდეში ამ საცავის მარკერის ფაილი არ არის. გამოიყენეთ ანგარიში, რომლითაც საცავი შეიქმნა.';

  @override
  String get webDavFormAddress => 'საქაღალდის მისამართი';

  @override
  String get webDavFormAddressHelpTitle => 'სად მოვძებნოთ მისამართი';

  @override
  String get webDavFormAddressHelp =>
      'Nextcloud-ში გახსენით „Files“ და ქვედა მარცხენა კუთხეში აირჩიეთ „Files settings“. დააკოპირეთ „WebDAV URL“ და ბოლოში დაამატეთ საქაღალდის სახელი, მაგალითად: …/remote.php/dav/files/alice/Budget. სხვა სერვერებზე გამოიყენეთ საქაღალდის სრული WebDAV მისამართი.';

  @override
  String get webDavFormUserName => 'მომხმარებლის სახელი';

  @override
  String get webDavFormPassword => 'აპის პაროლი';

  @override
  String get webDavFormPasswordHelpTitle => 'როგორ შევქმნათ აპის პაროლი';

  @override
  String get webDavFormPasswordHelp =>
      'Nextcloud-ში გახსენით „Personal settings“, შემდეგ — „Security“. „Devices & sessions“ განყოფილებაში შეიყვანეთ აპის სახელი და აირჩიეთ „Create new app password“; გამოიყენეთ იქ ნაჩვენები მომხმარებლის სახელი და პაროლი. სხვა სერვერებზე გამოიყენეთ თქვენი პაროლი ან აპის პაროლი, თუ სერვერი ამის საშუალებას იძლევა.';

  @override
  String get webDavFormStepSignIn => 'ავტორიზაცია';

  @override
  String get webDavFormStepVault => 'საცავი';

  @override
  String get webDavFormSignedIn => 'ავტორიზაცია გავლილია';

  @override
  String webDavFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ნაპოვნია პერიოდების $count ფაილი',
      one: 'ნაპოვნია პერიოდების $count ფაილი',
    );
    return '$_temp0';
  }

  @override
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count სხვა .yaml ან .md ფაილი, მათი სინქრონიზაციაც მოხდება',
      one: '$count სხვა .yaml ან .md ფაილი, მისი სინქრონიზაციაც მოხდება',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'ეს საქაღალდე ცარიელია.';

  @override
  String get webDavFolderMissing => 'ეს საქაღალდე ჯერ არ არსებობს.';

  @override
  String get webDavFormCreateFolder => 'საქაღალდის შექმნა';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan-მა ვერ წაშალა თავისი სატესტო ფაილები: $names. შეგიძლიათ თავად წაშალოთ ისინი.',
      one:
          'FlatPlan-მა ვერ წაშალა თავისი სატესტო ფაილი $names. შეგიძლიათ თავად წაშალოთ ის.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'აპის პაროლი შენახულია.';

  @override
  String get webDavFormReplacePassword => 'პაროლის შეცვლა';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'შენახული პაროლის წაკითხვა ვერ მოხერხდა: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'სხვა საქაღალდის გამოსაყენებლად შექმენით ახალი საცავი.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'სერვერი $name ფაილისთვის კვლავ არასაიმედო ვერსიას უთითებს; ხშირად ამის მიზეზი სერვერის ჩამორჩენილი საათია. FlatPlan მოგვიანებით ხელახლა ეცდება.';
  }

  @override
  String get webDavFormCheckFolder => 'საქაღალდის შემოწმება';

  @override
  String get webDavFormMarkerFound => 'ამ საცავის მარკერის ფაილი საქაღალდეშია.';

  @override
  String get webDavFormMarkerMissing =>
      'ამ საცავის მარკერის ფაილი საქაღალდეში არ არის.';

  @override
  String get webDavFormUseFolder => 'ამ საქაღალდის გამოყენება ამ საცავისთვის';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan ამ საცავის ყველა ფაილს ამ საქაღალდეს შეადარებს: ფაილები, რომლებიც მხოლოდ ერთ მხარესაა, მეორე მხარეს დაკოპირდება, ხოლო სადაც ისინი განსხვავდება, ორივე ვერსია შენარჩუნდება.';

  @override
  String get webDavFormFolderTaken =>
      'შენახვის შემდეგ ეს საქაღალდე ისევ საცავის საქაღალდე გახდება.';
}
