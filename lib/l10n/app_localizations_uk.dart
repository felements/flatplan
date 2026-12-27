// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get languageName => 'Українська';

  @override
  String get shellNavToday => 'Сьогодні';

  @override
  String get shellNavStats => 'Статистика';

  @override
  String get shellNextPeriod => 'Наступний період';

  @override
  String get shellNavSettings => 'Налаштування';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get settingsVaultTitle => 'Сховище';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Помилка під час відкриття сховища: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return 'Сховище: $kind';
  }

  @override
  String get settingsVaultHint =>
      'Сховище — це папка з файлами періодів. Перемикати сховища й керувати ними можна внизу бічної панелі.';

  @override
  String get settingsManageVaults => 'Керувати сховищами';

  @override
  String get settingsLanguageTitle => 'Мова';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'Системна ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan використовує мову системи, якщо ви не виберете іншу тут.';

  @override
  String get settingsAiTitle => 'Дані для ШІ-аналізу';

  @override
  String get settingsAiStatsToggle => 'Створювати статистику поточного періоду';

  @override
  String get settingsAiStatsHint =>
      'Після кожної зміни записує знімок current_stats.md поруч із файлами періодів, готовий для аналізу витрат за допомогою ШІ. Якщо вимкнути, файл буде видалено.';

  @override
  String get settingsTrackingTitle => 'Активний період обліку';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Поточний період: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Основна валюта: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Усього категорій: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'Активного періоду не знайдено.';

  @override
  String get settingsNoPeriodHint =>
      'Щоб почати облік, створіть або завантажте шаблон періоду.';

  @override
  String get settingsAboutTitle => 'Про застосунок';

  @override
  String get settingsAboutDescription =>
      'FlatPlan — застосунок для ведення бюджету, який зберігає дані передусім на вашому пристрої.';

  @override
  String settingsVersion({required String version}) {
    return 'Версія: $version';
  }

  @override
  String get settingsLicenses => 'Ліцензії відкритого програмного забезпечення';

  @override
  String get dashboardGreetingMorning => 'Доброго ранку';

  @override
  String get dashboardGreetingAfternoon => 'Доброго дня';

  @override
  String get dashboardGreetingEvening => 'Доброго вечора';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Востаннє змінено $date';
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
      other: 'залишилось $count дня',
      many: 'залишилось $count днів',
      few: 'залишилось $count дні',
      one: 'залишився $count день',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count днів',
      few: '$count дні',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Дії з періодом';

  @override
  String get dashboardEditPeriod => 'Редагувати період';

  @override
  String get dashboardManageCategories => 'Керувати категоріями';

  @override
  String get dashboardBudgetTitle => 'Загальний бюджет (план)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return 'з $amount';
  }

  @override
  String get dashboardBudgetTooltip =>
      'Ваші загальні заплановані витрати порівняно із запланованим доходом. Колір показує, наскільки великий запас має ваш запланований бюджет.';

  @override
  String get dashboardSpentTitle => 'Усього витрачено (факт)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return 'за доходу $amount';
  }

  @override
  String get dashboardSpentTooltip =>
      'Ваші фактичні витрати на цей момент порівняно з фактично отриманим доходом. Колір показує, наскільки великий запас мають ваші поточні витрати.';

  @override
  String get dashboardOverBudgetTitle => 'Перевитрата';

  @override
  String get dashboardOverBudgetNone => 'усі категорії в межах ліміту';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$over з $total категорії понад ліміт',
      many: '$over з $total категорій понад ліміт',
      few: '$over з $total категорій понад ліміт',
      one: '$over з $total категорії понад ліміт',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'Наскільки ви перевищили план: сума того, що кожна категорія витратила понад власний ліміт. Категорії, які ще не досягли свого ліміту, цього не компенсують, тож це гроші, які вам довелося знайти понад план.';

  @override
  String get dashboardFreeMoneyTitle => 'Вільні кошти';

  @override
  String get dashboardFreeMoneySubtitle => 'дохід (факт) – витрати (план)';

  @override
  String get dashboardFreeMoneyTooltip =>
      'Абсолютно вільний залишок, доступний вам саме зараз. Обчислюється як фактично отриманий дохід мінус усі заплановані на період витрати.';

  @override
  String get dashboardSectionMandatory => 'Обов’язкові витрати';

  @override
  String get dashboardSectionOptional => 'Необов’язкові витрати';

  @override
  String get dashboardSectionIncomes => 'Доходи';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'приблизно раз на $days дня',
      many: 'приблизно раз на $days днів',
      few: 'приблизно раз на $days дні',
      one: 'приблизно раз на $days день',
    );
    return 'зазвичай $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'у середньому $rate/день — очікується перевитрата $overshoot';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'у середньому $rate/день — у межах бюджету';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'у середньому $average/день із запланованих $planned/день';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'у середньому $average/день';
  }

  @override
  String get dashboardSyncAttention => 'Синхронізація потребує вашої уваги.';

  @override
  String get dashboardWelcomeTitle => 'Вітаємо у FlatPlan';

  @override
  String get dashboardNoPeriod => 'Активного періоду обліку не знайдено.';

  @override
  String get dashboardCreateFirstPeriod => 'Створити перший період';

  @override
  String get dashboardVaultUnavailable => 'Сховище недоступне';

  @override
  String get dashboardOpenVaultSettings => 'Відкрити налаштування сховища';

  @override
  String get dashboardCheckAgain => 'Перевірити ще раз';

  @override
  String get dashboardEmptyFolderHint =>
      'Якщо ви спорожнили папку навмисно, FlatPlan може почати в ній наново.';

  @override
  String get dashboardUseEmptyFolder => 'Використати цю папку як є';

  @override
  String get commonPlannedExceedsLimit =>
      'Заплановані витрати перевищують ліміт';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'Заплановані доходи перевищують очікувану суму';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return '$amount / день залишилось';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount можна на покупку';
  }

  @override
  String get categoryTilePlannedCompleted => 'Запланована витрата: виконано';

  @override
  String get categoryTilePlannedPending => 'Запланована витрата: очікується';

  @override
  String get categoryTilePlannedOverdue => 'Запланована витрата: прострочено';

  @override
  String get categoryTilePlannedIncomeReceived =>
      'Запланований дохід: отримано';

  @override
  String get categoryTilePlannedIncomePending =>
      'Запланований дохід: очікується';

  @override
  String get categoryTilePlannedIncomeOverdue =>
      'Запланований дохід: прострочено';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не вдалося прочитати $count файлу періоду',
      many: 'Не вдалося прочитати $count файлів періодів',
      few: 'Не вдалося прочитати $count файли періодів',
      one: 'Не вдалося прочитати $count файл періоду',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'Докладніше';

  @override
  String get periodLoadListHint =>
      'Ці файли є в папці періодів, але їх не вдалося прочитати. Їх залишено без змін — виправте або видаліть їх і перезапустіть застосунок.';

  @override
  String periodCopiesBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У сховищі $count копії файлів періодів',
      many: 'У сховищі $count копій файлів періодів',
      few: 'У сховищі $count копії файлів періодів',
      one: 'У сховищі $count копія файлу періоду',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'Переглянути копії';

  @override
  String get periodCopyListHintLocal =>
      'Кожен із цих файлів містить другу версію періоду: її створила програма синхронізації або сам FlatPlan, коли період змінили у двох місцях одночасно. FlatPlan показує період з його основного файлу й ніколи не видаляє копій. Порівняйте кожну копію з періодом, внесіть у FlatPlan те, чого бракує, а потім видаліть копію з папки сховища.';

  @override
  String get periodCopyListHintRemote =>
      'Кожен із цих файлів містить другу версію періоду: FlatPlan створив її, коли період змінили у двох місцях одночасно. FlatPlan показує період з його основного файлу й ніколи не видаляє копій. Порівняйте кожну копію з періодом, внесіть у FlatPlan те, чого бракує, а потім видаліть копію з папки сховища на сервері: під час наступної синхронізації FlatPlan прибере її й із цього пристрою.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Копія періоду «$period», змінена $copyChanged · FlatPlan показує файл $mainFile, змінений $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Містить ті самі дані, що й період: цю копію можна видалити.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'Зміни в періоді «$period» ще не збережено: $reason. Ці зміни залишаються у FlatPlan, і він збереже їх, щойно зможе.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'папку сховища «$path» не знайдено';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'у папці сховища «$path» більше немає файлів періодів';
  }

  @override
  String get periodSaveReasonVaultUnavailable => 'сховище не вдається відкрити';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return 'Період «$period» змінили ще й деінде. Вашу версію збережено; інша залишилася у файлі $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return 'Деінде період «$period» змінили пізніше, ніж тут, і показано ту версію. Вашу зміну збережено у файлі $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return 'Файл $mainFile не вдалося прочитати або він постійно змінювався, тому вашу зміну в періоді «$period» збережено в іншому файлі: $file.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Зміни в періоді «$period» ще не вдалося зберегти: $reason. Ці зміни залишаються у FlatPlan, і він спробує ще раз.';
  }

  @override
  String get periodSaveNotResponding =>
      'Папка сховища не відповідає. Ваші зміни залишаються у FlatPlan, і він збереже їх, коли папка відповість.';

  @override
  String periodLoadYamlInvalid({
    required int line,
    required int column,
    required String detail,
  }) {
    return 'рядок $line, стовпець $column: $detail';
  }

  @override
  String get periodLoadNotAMapping =>
      'верхній рівень — не набір рядків «ключ: значення»';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'рядок $line: відсутнє поле «$field»';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'рядок $line: недійсне поле «$field»: $detail';
  }

  @override
  String get tagChipNoComment => 'Без коментаря';

  @override
  String get topTagsTitle => 'Топ тегів';

  @override
  String get topTagsTooltip =>
      'Витрати за кожним #тегом у коментарях до платежів: у цьому періоді та загалом за всі періоди. Платіж із кількома тегами враховується повністю під кожним із них.';

  @override
  String get topTagsPeriodColumn => 'період';

  @override
  String get topTagsTotalColumn => 'усього';

  @override
  String get commonCancel => 'Скасувати';

  @override
  String get commonSave => 'Зберегти';

  @override
  String get commonAdd => 'Додати';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Введіть число, наприклад $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Помилка: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Період не знайдено.';

  @override
  String get categoryDetailCategoryNotFound => 'Категорію не знайдено.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Витрачено: $spent / Ліміт: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Отримано: $received / Очікується: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'Понад очікуване: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Залишилось: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'сплачено $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'отримано $amount';
  }

  @override
  String get categoryDetailEdit => 'Редагувати';

  @override
  String get categoryDetailRemove => 'Видалити';

  @override
  String get categoryDetailRemovePlannedTitle =>
      'Видалити заплановану витрату?';

  @override
  String get categoryDetailRemovePlannedIncomeTitle =>
      'Видалити запланований дохід?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'Буде видалено «$description» і пов’язаний фактичний запис, якщо він є.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Видалити дохід';

  @override
  String get categoryDetailRemoveExpense => 'Видалити витрату';

  @override
  String get categoryDetailAmountLabel => 'Сума';

  @override
  String get categoryDetailCommentLabel => 'Коментар / магазин (необов’язково)';

  @override
  String get categoryDetailIncomeCommentLabel =>
      'Коментар / джерело (необов’язково)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Заплановані доходи';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Заплановані витрати';

  @override
  String get categoryDetailActualIncomeTitle => 'Фактичний дохід';

  @override
  String get categoryDetailActualSpendingTitle => 'Фактичні витрати';

  @override
  String get categoryDetailNoPlannedIncomes => 'Немає запланованих доходів.';

  @override
  String get categoryDetailNoPlannedExpenses => 'Немає запланованих витрат.';

  @override
  String get categoryDetailNoActualIncome => 'Фактичного доходу ще немає.';

  @override
  String get categoryDetailNoActualSpending => 'Фактичних витрат ще немає.';

  @override
  String get budgetScalePerDayLeft => 'на день залишилось';

  @override
  String get budgetScaleAveragedPerDay => 'у середньому за день';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return '$amount / день заплановано';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount / день';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount понад ліміт';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Розраховано за ваші останні $count періоду.',
      many: 'Розраховано за ваші останні $count періодів.',
      few: 'Розраховано за ваші останні $count періоди.',
      one: 'Розраховано за ваш останній $count період.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'можна на покупку';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'звичайна покупка $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'типова покупка';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'Ліміт $amount';
  }

  @override
  String get budgetScaleBudgetRow => 'Бюджет';

  @override
  String get budgetScaleForecastRow => 'Прогноз';

  @override
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  }) {
    return 'Темпами минулого періоду: $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return 'перевитрата $amount';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return 'на $amount менше за ліміт';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Витрачено $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Дрібні витрати забирали до $share% бюджету за ваші останні $count періоду.',
      many:
          'Дрібні витрати забирали до $share% бюджету за ваші останні $count періодів.',
      few:
          'Дрібні витрати забирали до $share% бюджету за ваші останні $count періоди.',
      one:
          'Дрібні витрати забирали до $share% бюджету за ваш останній $count період.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Дрібні витрати $amount · $share% ліміту';
  }

  @override
  String get budgetScaleReserveUsedUp => 'Резерв на дрібні витрати вичерпано';

  @override
  String budgetScaleShops({
    required String amount,
    required String trips,
    required String basket,
    required String cadence,
  }) {
    return 'Покупки $amount = $trips × $basket · $cadence';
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
      other: 'раз на $daysString дня',
      many: 'раз на $daysString днів',
      few: 'раз на $daysString дні',
      one: 'раз на $daysString день',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'Залишилось $amount';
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
      other: '$purchases минулої покупки',
      many: '$purchases минулих покупок',
      few: '$purchases минулих покупок',
      one: '$purchases минулої покупки',
    );
    return 'Залишилось $amount ≈ $count × $typical · на основі $_temp0';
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
      other: '$purchases минулої покупки',
      many: '$purchases минулих покупок',
      few: '$purchases минулих покупок',
      one: '$purchases минулої покупки',
    );
    return 'Залишилось $amount < 1 × $typical · на основі $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Позначити як сплачене';

  @override
  String get plannedPaymentTitleReceived => 'Позначити як отримане';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Заплановано $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Сплачена сума';

  @override
  String get plannedPaymentAmountReceived => 'Отримана сума';

  @override
  String get plannedPaymentConfirmPaid => 'Позначити сплаченим';

  @override
  String get plannedPaymentConfirmReceived => 'Позначити отриманим';

  @override
  String get categoryEditorBackTooltip => 'Назад до періоду';

  @override
  String get categoryEditorTitle => 'Керування категоріями';

  @override
  String get categoryEditorAddCategory => 'Додати категорію';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Налаштовано $count категорії',
      many: 'Налаштовано $count категорій',
      few: 'Налаштовано $count категорії',
      one: 'Налаштовано $count категорію',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'Категорій ще немає';

  @override
  String get categoryEditorEmptyHint =>
      'Натисніть «Додати категорію», щоб почати.';

  @override
  String get categoryEditorDeleteTitle => 'Видалити категорію';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return 'Ви дійсно хочете видалити «$name»? Усі заплановані й записані витрати цієї категорії буде втрачено.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return 'Ви дійсно хочете видалити «$name»? Усі заплановані й записані доходи цієї категорії буде втрачено.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Видалити';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'Категорію «$name» видалено';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Обов’язкова';

  @override
  String get categoryEditorBadgeOptional => 'Необов’язкова';

  @override
  String get categoryEditorBadgeIncome => 'Дохід';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return 'Ліміт $amount';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return 'Очікується $amount';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'Денний бюджет увімкнено';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count запланованої витрати',
      many: '$count запланованих витрат',
      few: '$count заплановані витрати',
      one: '$count запланована витрата',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count запланованого доходу',
      many: '$count запланованих доходів',
      few: '$count заплановані доходи',
      one: '$count запланований дохід',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Видалити категорію';

  @override
  String get categoryDialogTitleEdit => 'Редагувати категорію';

  @override
  String get categoryDialogTitleNew => 'Нова категорія';

  @override
  String get categoryDialogNameLabel => 'Назва категорії';

  @override
  String get categoryDialogNameHint => 'Наприклад: Продукти, Оренда';

  @override
  String get categoryDialogDescriptionLabel => 'Опис (необов’язково)';

  @override
  String get categoryDialogLimitLabel => 'Ліміт витрат (необов’язково)';

  @override
  String get categoryDialogExpectedLabel => 'Очікувана сума (необов’язково)';

  @override
  String get categoryDialogLimitHint => 'Наприклад: 500,00';

  @override
  String get categoryDialogTypeLabel => 'Тип категорії';

  @override
  String get categoryDialogTypeMandatory => 'Обов’язкова витрата';

  @override
  String get categoryDialogTypeOptional => 'Необов’язкова витрата';

  @override
  String get categoryDialogTypeIncome => 'Дохід';

  @override
  String get categoryDialogDailyAllowance => 'Денний бюджет';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Показувати залишок бюджету на день для цієї категорії.';

  @override
  String get categoryDialogThresholdLabel => 'Поріг великої покупки';

  @override
  String get categoryDialogThresholdHelper =>
      'Суми від цього порогу й більше вважаються покупкою, менші — дрібними витратами. Залиште поле порожнім, щоб не показувати пораду щодо суми на покупку.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Пропозиція на основі вашої історії: $amount — суми від цього порогу й більше вважаються покупкою, менші — дрібними витратами. Залиште поле порожнім, щоб не показувати пораду щодо суми на покупку.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'Категорію «$name» оновлено';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'Цю категорію видалили деінде, тому зміну не застосовано';

  @override
  String categoryDialogAdded({required String name}) {
    return 'Категорію «$name» додано';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Період «$name» створено';
  }

  @override
  String periodDialogNotCreated({
    required String name,
    required String reason,
  }) {
    return 'Період «$name» не створено: $reason';
  }

  @override
  String periodDialogRolledOver({required String name}) {
    return 'Перехід до періоду «$name» виконано';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'Період «$name» оновлено.';
  }

  @override
  String get periodDialogStartDate => 'Дата початку:';

  @override
  String get periodDialogEditTitle => 'Редагувати період';

  @override
  String get periodDialogNameLabel => 'Назва періоду';

  @override
  String get periodDialogEditPreviousEnds =>
      'Попередній період закінчиться напередодні цієї дати початку.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'Період змінить місце відносно інших: $names. Періоди йдуть у порядку дат початку, тож порядок на бічній панелі й поточний період можуть змінитися.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '«$name»';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest і $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'Створити перший період';

  @override
  String get periodDialogCreateFirstNameLabel =>
      'Назва періоду (наприклад, Лютий 2026)';

  @override
  String get periodDialogCurrencyLabel =>
      'Основна валюта (наприклад, EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'Дата завершення обчислюється автоматично: 30 днів від початку або до початку наступного періоду.';

  @override
  String get periodDialogCreateConfirm => 'Створити';

  @override
  String get periodDialogGenerateTitle => 'Сформувати наступний період';

  @override
  String get periodDialogGenerateNameLabel =>
      'Назва нового періоду (наприклад, Березень 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'Категорії та регулярні заплановані платежі переносяться з «$template». Разові платежі й фактичні витрати не переносяться.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'Попередній період автоматично закінчиться напередодні цієї дати початку.';

  @override
  String get periodDialogGenerateConfirm => 'Сформувати';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': '$day-го числа щомісяця',
      'two': '$day-го числа щомісяця',
      'few': '$day-го числа щомісяця',
      'other': '$day-го числа щомісяця',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Редагувати заплановану витрату';

  @override
  String get plannedIncomeTitleEdit => 'Редагувати запланований дохід';

  @override
  String get plannedExpenseTitleNew => 'Нова запланована витрата';

  @override
  String get plannedIncomeTitleNew => 'Новий запланований дохід';

  @override
  String get plannedExpenseDescriptionLabel => 'Опис';

  @override
  String get plannedExpenseDescriptionHint => 'Наприклад: Оренда, Страхування';

  @override
  String get plannedIncomeDescriptionHint => 'Наприклад: Зарплата, Премія';

  @override
  String get plannedExpenseAmountLabel => 'Сума';

  @override
  String get plannedExpenseAmountHint => 'Наприклад: 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Термін оплати';

  @override
  String get plannedIncomeDueDateTitle => 'Очікувана дата';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'День місяця';

  @override
  String get plannedExpenseDueTypeExact => 'Точна дата';

  @override
  String get plannedExpenseDayLabel => 'День (1-31)';

  @override
  String get plannedExpenseDateLabel => 'Дата';

  @override
  String get plannedExpenseDatePlaceholder => 'Виберіть дату';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'Заплановану витрату «$description» оновлено';
  }

  @override
  String plannedIncomeUpdated({required String description}) {
    return 'Запланований дохід «$description» оновлено';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'Цю заплановану витрату видалили деінде, тому зміну не застосовано';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'Цей запланований дохід видалили деінде, тому зміну не застосовано';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Заплановану витрату «$description» додано';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'Запланований дохід «$description» додано';
  }

  @override
  String get statsTitle => 'Статистика';

  @override
  String get statsNoPeriods => 'Ще немає періодів для графіка.';

  @override
  String get statsAllPeriods => 'Усі періоди';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Діапазон періодів';

  @override
  String get statsRangeFromTo => 'Від – до';

  @override
  String get statsRangeApply => 'Застосувати';

  @override
  String get statsSubjectAll => 'Усе (витрати й доходи)';

  @override
  String get statsGroupTotals => 'ПІДСУМКИ';

  @override
  String get statsGroupExpenses => 'ВИТРАТИ';

  @override
  String get statsGroupIncome => 'ДОХОДИ';

  @override
  String get statsGroupTags => 'ТЕГИ';

  @override
  String get statsSearchHint => 'Пошук…';

  @override
  String get statsLineSpent => 'Витрачено';

  @override
  String get statsLineEarned => 'Зароблено';

  @override
  String get statsNoPeriodsInRange => 'У цьому діапазоні немає періодів.';

  @override
  String get statsNothingRecorded =>
      'Для вибраних пунктів у цьому діапазоні нічого не записано.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count платежу',
      many: '$count платежів',
      few: '$count платежі',
      one: '$count платіж',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'У цьому періоді нічого не записано.';

  @override
  String get statsPaymentsClose => 'Закрити';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'ліміт  $amount';
  }

  @override
  String statsChartTooltipExpected({required String amount}) {
    return 'очікується  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return 'Не вдалося встановити захищене з’єднання з $host: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Сервер $host не відповів за $seconds с.',
      many: 'Сервер $host не відповів за $seconds с.',
      few: 'Сервер $host не відповів за $seconds с.',
      one: 'Сервер $host не відповів за $seconds с.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return 'Не вдалося зв’язатися з $host: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return 'Сервер $host відповів кодом $status; спробу буде повторено пізніше.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub попросив FlatPlan надсилати запити рідше; спробу буде повторено пізніше.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab відхилив токен. Замініть його в налаштуваннях сховища.',
      'github': 'GitHub відхилив токен. Замініть його в налаштуваннях сховища.',
      'other': 'Сервер відхилив токен. Замініть його в налаштуваннях сховища.',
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
          'GitLab відхилив токен: $reason. Замініть його в налаштуваннях сховища.',
      'github':
          'GitHub відхилив токен: $reason. Замініть його в налаштуваннях сховища.',
      'other':
          'Сервер відхилив токен: $reason. Замініть його в налаштуваннях сховища.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return 'Сертифікат сервера $host не є довіреним або змінився. Підтвердьте довіру до нього в налаштуваннях сховища.';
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
      'gitlab': 'Неочікувана відповідь від GitLab: $detail',
      'github': 'Неочікувана відповідь від GitHub: $detail',
      'other': 'Неочікувана відповідь сервера: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab не повернув ідентифікатор blob-об’єкта для $path';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub перенаправляє на $location.',
      'other': 'Сервер перенаправляє на $location.',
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
          'GitHub відповів HTTP $status, не вказавши, куди перенаправити.',
      'other': 'Сервер відповів HTTP $status, не вказавши, куди перенаправити.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return 'Репозиторій $repository перейменовано на $newName. Створіть для нього нове сховище.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return 'Репозиторій $repository переміщено. Створіть для нього нове сховище.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Репозиторій $repository не знайдено, або токен не має до нього доступу. Можливо, його перейменовано чи видалено.',
      'other':
          'Репозиторій $repository не знайдено. Можливо, його перейменовано чи видалено.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return 'Репозиторій $repository — уже не той, з яким було створено це сховище. Створіть нове сховище.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return 'Репозиторій $repository архівовано на GitHub, тож надсилати в нього зміни неможливо.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return 'Гілку «$branch» не знайдено в репозиторії $repository.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '«$path» — це файл, а не папка.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub показав вміст папки «$folder» лише частково, тому FlatPlan не синхронізуватиме її.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab відхилив надсилання змін у гілку «$branch»: $detail. Використайте іншу гілку або токен із роллю Maintainer.',
      'github':
          'GitHub відхилив надсилання змін у гілку «$branch»: $detail. Переконайтеся, що токен має дозвіл Contents: Read and write, а гілка не захищена.',
      'other':
          'Сервер відхилив надсилання змін у гілку «$branch»: $detail. Переконайтеся, що токен має дозвіл write:repository, а гілка не захищена.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'Вміст на сервері постійно змінювався під час синхронізації; спробу буде повторено пізніше.';

  @override
  String get syncProblemUnknown => 'Щось пішло не так.';

  @override
  String get syncStatusSyncing => 'Синхронізація…';

  @override
  String get syncStatusOffline => 'Немає зв’язку';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зміни очікує надсилання',
      many: '$count змін очікують надсилання',
      few: '$count зміни очікують надсилання',
      one: '$count зміна очікує надсилання',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Синхронізація не вдалася';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Синхронізація не вдалася: $problem';
  }

  @override
  String get syncStatusNever => 'Ще не синхронізовано';

  @override
  String get syncStatusSyncedNow => 'Синхронізовано щойно';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Синхронізовано $minutes хв тому',
      many: 'Синхронізовано $minutes хв тому',
      few: 'Синхронізовано $minutes хв тому',
      one: 'Синхронізовано $minutes хв тому',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Синхронізовано $hours год тому',
      many: 'Синхронізовано $hours год тому',
      few: 'Синхронізовано $hours год тому',
      one: 'Синхронізовано $hours год тому',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Синхронізовано $days дня тому',
      many: 'Синхронізовано $days днів тому',
      few: 'Синхронізовано $days дні тому',
      one: 'Синхронізовано $days день тому',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Потребує уваги';

  @override
  String get vaultSwitcherTooltip => 'Перемкнути сховище';

  @override
  String get vaultSwitcherManage => 'Керувати сховищами…';

  @override
  String get vaultsDefaultName => 'Мій бюджет';

  @override
  String get vaultsLastNotRemovable => 'Останнє сховище не можна вилучити.';

  @override
  String get vaultAccessKindUnsupported =>
      'Цей тип сховища не підтримується в цій версії.';

  @override
  String get vaultAccessSecretMissing =>
      'Увійдіть у це сховище ще раз у його налаштуваннях.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'Папку «$path» не знайдено. Виберіть її знову в налаштуваннях сховища.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'У папці сховища «$path» більше немає файлів періодів. Якщо вона на окремому диску чи мережевому ресурсі, підключіть його знову.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan не зміг відкрити «$path»: доступ заборонено. Виберіть папку знову в налаштуваннях сховища.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan не зміг відкрити «$path» ($detail). Виберіть папку знову в налаштуваннях сховища.';
  }

  @override
  String get vaultAccessOpenFailed => 'Не вдалося відкрити це сховище.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'Не вдалося відкрити це сховище: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'Не вдалося прочитати список сховищ. Його переміщено до $file, а натомість створено новий список. Ваші файли періодів не змінено.';
  }

  @override
  String get vaultBannerDismiss => 'Приховати';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count зміни очікує синхронізації.',
      many: '$count змін очікують синхронізації.',
      few: '$count зміни очікують синхронізації.',
      one: '$count зміна очікує синхронізації.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Відкрити налаштування сховища';

  @override
  String vaultRemoveTitle({required String name}) {
    return 'Вилучити «$name»?';
  }

  @override
  String get vaultRemoveBody =>
      'FlatPlan забуде це сховище. Ваші файли не буде видалено.';

  @override
  String get vaultRemoveConfirm => 'Вилучити';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return 'Не вдалося вилучити «$name»: $detail';
  }

  @override
  String get vaultRemoveAction => 'Вилучити';

  @override
  String get vaultListTitle => 'Сховища';

  @override
  String get vaultListNewVault => 'Нове сховище';

  @override
  String get vaultListCurrent => 'Поточне';

  @override
  String get vaultListNeedsAttention => 'Потребує уваги';

  @override
  String get vaultListSyncNow => 'Синхронізувати';

  @override
  String get vaultListEdit => 'Редагувати';

  @override
  String get vaultKindLocal => 'Локальна папка';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'Непідтримуваний тип ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'Термін дії токена минув $date';
  }

  @override
  String get vaultKindTokenExpiresToday => 'Термін дії токена спливає сьогодні';

  @override
  String get vaultKindTokenExpiresTomorrow =>
      'Термін дії токена спливає завтра';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Термін дії токена спливає через $days дня',
      many: 'Термін дії токена спливає через $days днів',
      few: 'Термін дії токена спливає через $days дні',
      one: 'Термін дії токена спливає через $days день',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'Термін дії токена спливає $date';
  }

  @override
  String get vaultFormTitleNew => 'Нове сховище';

  @override
  String get vaultFormTitleEdit => 'Редагування сховища';

  @override
  String get vaultFormMissing => 'Цього сховища більше не існує.';

  @override
  String get vaultFormUnsupported =>
      'Цей тип сховища не підтримується в цій версії. Оновіть FlatPlan, щоб відкрити це сховище.';

  @override
  String get vaultFormSelectFolder => 'Вибір папки сховища';

  @override
  String get vaultFormFolderDefault =>
      'Зберігається всередині застосунку, доки ви не виберете папку.';

  @override
  String get vaultFormChooseFolder => 'Вибрати папку…';

  @override
  String get vaultFormStoredOnDevice =>
      'Це сховище зберігається всередині застосунку на цьому пристрої.';

  @override
  String get connectAddressMissing => 'Спочатку введіть адресу сервера.';

  @override
  String get connectTokenMissing => 'Спочатку введіть токен доступу.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab відхилив цей токен. Перевірте його й спробуйте ще раз.',
      'github': 'GitHub відхилив цей токен. Перевірте його й спробуйте ще раз.',
      'other': 'Сервер відхилив цей токен. Перевірте його й спробуйте ще раз.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'Ви можете читати цей репозиторій, але не можете надсилати в нього зміни.';

  @override
  String get connectRepositoryArchived =>
      'Цей репозиторій архівовано, тож надсилати в нього зміни неможливо.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Цей токен може читати, але не може записувати. Створіть токен із дозволом Contents: Read and write.',
      'other':
          'Цей токен може читати, але не може записувати. Створіть токен із дозволом Repository: Read and Write.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'Цей токен типу classic не має доступу до приватних репозиторіїв. Створіть токен типу fine-grained за допомогою кнопки нижче.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'Цьому токену типу legacy потрібна область дії «api». Створіть новий токен із цією областю дії або токен типу fine-grained із дозволами, наведеними нижче.';

  @override
  String connectNoGiteaApi({required String address}) {
    return 'За адресою $address не знайдено API Gitea чи Forgejo. Перевірте адресу.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'Сервер перенаправляє на $server. Використайте цю адресу.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'На цьому сервері працює версія $version; для FlatPlan потрібен Gitea або Forgejo версії 1.$minimumMinor чи новішої.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return 'Сервер $host відповів кодом $status. Спробуйте ще раз трохи пізніше.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub попросив FlatPlan надсилати запити рідше. Спробуйте ще раз трохи пізніше.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Неочікувана помилка: $detail';
  }

  @override
  String get connectFolderChecking => 'Перевірка папки…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Знайдено $count файлу періоду',
      many: 'Знайдено $count файлів періодів',
      few: 'Знайдено $count файли періодів',
      one: 'Знайдено $count файл періоду',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'Файлів періодів тут ще немає, їх буде створено під час першої синхронізації';

  @override
  String get connectFolderMissing =>
      'Папку не знайдено, її буде створено під час першої синхронізації';

  @override
  String get connectFolderNewRepository =>
      'Новий репозиторій, гілку буде створено під час першої синхронізації';

  @override
  String get connectFolderUnreadable => 'Не вдалося прочитати папку';

  @override
  String get connectListHintPublicRepository =>
      'Публічний репозиторій? Вставте owner/repo.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'Цей токен не має приватних репозиторіїв. Виберіть репозиторій у розділі «Repository access» під час створення токена або вставте owner/repo.';

  @override
  String get remoteFormConnect => 'Підключитися';

  @override
  String get remoteFormTokenStored => 'Токен збережено';

  @override
  String get remoteFormReplaceToken => 'Замінити токен';

  @override
  String get remoteFormConnected => 'Підключено';

  @override
  String get remoteFormTokenVerified => 'Токен перевірено';

  @override
  String get remoteFormHttpAllowed =>
      'Для внутрішніх серверів дозволено http://.';

  @override
  String get remoteFormTokenHelpTitle => 'Як створити токен';

  @override
  String get remoteFormStepToken => 'Токен';

  @override
  String get remoteFormStepRepository => 'Репозиторій';

  @override
  String get remoteFormStepLocation => 'Розташування';

  @override
  String get remoteFormLocation => 'Розташування';

  @override
  String get remoteFormChangeLocationHint =>
      'Щоб використати інший репозиторій або папку, створіть нове сховище.';

  @override
  String get remoteFormTrustedCertificate => 'Довірений сертифікат';

  @override
  String get remoteFormTrustAgain => 'Довіряти знову';

  @override
  String get remoteFormBranch => 'Гілка';

  @override
  String get remoteFormBranchWillBeCreated =>
      'Буде створено під час першої синхронізації';

  @override
  String get remoteFormRepository => 'Репозиторій';

  @override
  String get remoteFormFolder => 'Папка';

  @override
  String get remoteFormFolderHelper =>
      'Порожнє поле означає корінь репозиторію.';

  @override
  String get vaultFormName => 'Назва';

  @override
  String get vaultFormNameRequired => 'Введіть назву сховища.';

  @override
  String get vaultFormCreateVault => 'Створити сховище';

  @override
  String get remoteFormBack => 'Назад';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'Не вдалося зберегти сховище: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'Не вдалося прочитати збережений токен: $detail';
  }

  @override
  String get remoteFormTrustTitle => 'Довіряти цьому сертифікату?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return 'Сервер $host надав сертифікат, якому ваша система не довіряє.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Суб’єкт: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Буде прийнято лише цей конкретний сертифікат. Перш ніж довіряти йому, звірте відбиток із тим, що показує ваш сервер.';

  @override
  String get remoteFormTrustConfirm => 'Довіряти';

  @override
  String get gitlabFormSelfHosted => 'Власний сервер';

  @override
  String get gitlabFormInstanceUrl => 'URL сервера';

  @override
  String get gitlabFormProject => 'Проєкт';

  @override
  String get gitlabFormProjectHint =>
      'Почніть вводити для пошуку або вставте group/repo';

  @override
  String get gitlabFormAvatarsForbidden =>
      'Для логотипів проєктів токену потрібен дозвіл Avatar: Read; натомість показано ініціали.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (рекомендовано)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. У розділі «Group and project access» виберіть репозиторій сховища, потім надайте дозволи Project: Read, Branch: Read, Repository: Read і Commit: Create; додайте Avatar: Read, щоб бачити логотипи проєктів. На вкладці «User» надайте Project: Read. Доступно на всіх тарифах, починаючи з GitLab 19.2.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Область дії «api». Потрібен на серверах із GitLab, старішим за 18.10. Адміністратори можуть заблокувати токени типу legacy після встановленої ними дати; тоді GitLab відповідає переліком дозволів fine-grained, які слід використати натомість.';

  @override
  String get giteaFormServerUrl => 'URL сервера';

  @override
  String get giteaFormToken => 'Токен доступу';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'Підключено до $server';
  }

  @override
  String get giteaFormRepositoryHint =>
      'Почніть вводити для пошуку або вставте owner/repo';

  @override
  String get giteaFormPublicRepositoryHint =>
      'Публічний репозиторій? Введіть його назву або вставте owner/repo.';

  @override
  String get giteaFormTokenHelp =>
      'У User settings → Applications створіть новий токен. Дайте йому назву, для «Repository and organization access» виберіть «All» (або, якщо сервер це пропонує, репозиторії, потрібні сховищу), а для дозволу «repository» — читання й запис. Більше нічого не потрібно. Токен показується лише один раз; скопіюйте його, перш ніж залишити сторінку.';

  @override
  String get githubFormCreateToken => 'Створити токен на GitHub';

  @override
  String get githubFormConnected => 'Підключено до GitHub';

  @override
  String get githubFormRepositoryHint =>
      'Почніть вводити, щоб відфільтрувати, або вставте owner/repo';

  @override
  String get githubFormTokenHelpTitle => 'Що потрібно токену';

  @override
  String get githubFormTokenHelp =>
      'У розділі «Repository access» виберіть «Only select repositories» і вкажіть репозиторій для вашого бюджету. «Contents: Read and write» уже встановлено. Можете змінити термін дії, аж до «No expiration». Натисніть «Generate token» і вставте токен сюди: GitHub показує його лише один раз.';

  @override
  String syncProblemS3KeyUnknown({required String accessKeyId}) {
    return 'Сервер S3 не знає ключа доступу $accessKeyId. Замініть його в налаштуваннях сховища.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'Сервер S3 не прийняв підпис ключа доступу $accessKeyId: секретний ключ неправильний або проксі-сервер змінює запити. Перевірте ключ у налаштуваннях сховища.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'Ключ доступу не має дозволу на перегляд списку файлів у $location. Надайте йому цей дозвіл або перевірте ключ у налаштуваннях сховища.',
      'read':
          'Ключ доступу не має дозволу на читання $location. Надайте йому цей дозвіл або перевірте ключ у налаштуваннях сховища.',
      'write':
          'Ключ доступу не має дозволу на запис у $location. Надайте йому цей дозвіл або перевірте ключ у налаштуваннях сховища.',
      'other':
          'Ключ доступу не має дозволу на видалення $location. Надайте йому цей дозвіл або перевірте ключ у налаштуваннях сховища.',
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
          'Ключ доступу не має дозволу на перегляд списку файлів у $location ($detail). Надайте йому цей дозвіл або перевірте ключ у налаштуваннях сховища.',
      'read':
          'Ключ доступу не має дозволу на читання $location ($detail). Надайте йому цей дозвіл або перевірте ключ у налаштуваннях сховища.',
      'write':
          'Ключ доступу не має дозволу на запис у $location ($detail). Надайте йому цей дозвіл або перевірте ключ у налаштуваннях сховища.',
      'other':
          'Ключ доступу не має дозволу на видалення $location ($detail). Надайте йому цей дозвіл або перевірте ключ у налаштуваннях сховища.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'Бакет $bucket не знайдено. Можливо, його видалено або ключ доступу його не бачить.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Бакет $bucket розташований у регіоні $region. Створіть нове сховище з цим регіоном і його ендпоінтом.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'Сервер перенаправляє запити до бакета $bucket на іншу адресу. Перевірте ендпоінт і регіон та створіть нове сховище з правильними значеннями.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return 'Сервер $host відхилив запит, бо годинник на цьому пристрої показує неправильний час. Виправте дату й час, а потім синхронізуйте ще раз.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'Сервер надав список файлів у $location лише частково, тому FlatPlan не синхронізуватиме цю папку. Перевірте сервер або використайте папку, у якій менше файлів.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'У $location більше немає файлу-маркера .flatplan-vault: папку спорожнили чи замінили, її файли видалило правило життєвого циклу або ключ тепер бачить інший бакет. FlatPlan не синхронізуватиме цю папку, тож із цього пристрою нічого не буде видалено. Вимкніть усі правила життєвого циклу, які видаляють файли цієї папки, а потім створіть для неї нове сховище.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return 'Папка $location тепер належить іншому сховищу: її файл-маркер .flatplan-vault змінився. FlatPlan не синхронізуватиме її. Створіть для цієї папки нове сховище.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return 'Файл $location має розмір $megabytes МБ — це більше за будь-який файл, який записує FlatPlan. Перемістіть його з папки сховища в інше місце.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return 'Файл $location не текстовий, тож він не може бути файлом бюджету. Перемістіть його з папки сховища в інше місце.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'Замість списку файлів папки сервер повернув $value. Перевірте ендпоінт і адресацію.',
      'otherBucket':
          'Сервер повернув список файлів бакета $value, а не бакета цього сховища. Перевірте ендпоінт і адресацію.',
      'otherPrefix':
          'Сервер повернув список файлів іншої папки ($value), а не тієї, яку запитував FlatPlan.',
      'noTruncationFlag': 'Сервер не вказав, чи має список файлів продовження.',
      'entryIncomplete':
          'У списку від сервера є файл без назви, версії чи розміру.',
      'subfolderIncomplete': 'У списку від сервера є вкладена папка без назви.',
      'keyOutsideFolder':
          'У списку від сервера є файл $value, розташований поза папкою.',
      'probeObjectExists':
          'Сервер стверджує, що тестовий файл із новою випадковою назвою вже існує, тож не можна покладатися на те, що він не дасть перезаписати файл.',
      'other': 'Відповідь сервера не вдається прочитати.',
    });
    return '$_temp0 FlatPlan не синхронізує дані, якщо відповіді не можна довіряти.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Спочатку введіть ендпоінт.',
      'region': 'Спочатку введіть регіон.',
      'bucket': 'Спочатку введіть назву бакета.',
      'accessKeyId': 'Спочатку введіть ID ключа доступу.',
      'secretAccessKey': 'Спочатку введіть секретний ключ доступу.',
      'other': 'Спочатку заповніть усі поля.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Введіть ендпоінт у вигляді https://host або https://host:port і нічого не додавайте після нього.',
      'region':
          'Назва регіону може містити лише літери, цифри, крапки, дефіси та знаки підкреслення, наприклад eu-west-3.',
      'bucket':
          'Назва бакета може містити лише літери, цифри, крапки, дефіси та знаки підкреслення і не може бути просто «.» або «..».',
      'folder': 'Жодна папка в шляху не може мати назву «.» або «..».',
      'accessKeyId': 'ID ключа доступу не містить пробілів і скісних рисок.',
      'other': 'Перевірте це поле.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'За адресації «Бакет в імені хоста» назва бакета стоїть перед іменем хоста сервера, а з IP-адресою чи localhost це неможливо. Виберіть «Бакет у шляху».',
      'capitals':
          'За адресації «Бакет в імені хоста» назва бакета стає частиною імені хоста, а в ньому не може бути великих літер і знаків підкреслення. Виберіть «Бакет у шляху».',
      'other':
          'Якщо в назві бакета є крапки, адресація «Бакет в імені хоста» не відповідає https-сертифікату сервера. Виберіть «Бакет у шляху».',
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
          'Сервер не знає ID ключа доступу $accessKeyId. Перевірте його й спробуйте ще раз.',
      'other':
          'Сервер не прийняв підпис: секретний ключ доступу не відповідає $accessKeyId або проксі-сервер змінює запити. Перевірте ключ і спробуйте ще раз.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'Не вдалося встановити захищене з’єднання з $host ($detail). Якщо сервер не використовує https, введіть ендпоінт із http:// на початку.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'Цей ключ може читати папку, але не може записувати в неї. Надайте йому дозвіл на запис і видалення об’єктів у цій папці або використайте інший ключ.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'Цей ключ може читати папку, але не може записувати в неї ($detail). Надайте йому дозвіл на запис і видалення об’єктів у цій папці або використайте інший ключ.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'Цей ключ може записувати файли в папку, але не може видаляти їх із неї, а FlatPlan потрібні обидва дозволи. Після перевірки в папці залишився файл, назва якого починається з .flatplan-probe; FlatPlan не зважає на нього, і ви можете його видалити.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'Цей ключ може записувати файли в папку, але не може видаляти їх із неї ($detail), а FlatPlan потрібні обидва дозволи. Після перевірки в папці залишився файл, назва якого починається з .flatplan-probe; FlatPlan не зважає на нього, і ви можете його видалити.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'У цій папці є файл .flatplan-vault, який записав не FlatPlan (він починається з «$detail»). Використайте іншу папку.';
  }

  @override
  String get connectS3OtherVault =>
      'Цей ключ веде не до папки сховища, а до іншої: файлу .flatplan-vault у ній немає або він належить іншому сховищу. Використайте ключ для бакета цього сховища.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Бакет $bucket розташований у регіоні $region. Введіть цей регіон, а також його ендпоінт, якщо провайдер має окремий ендпоінт для кожного регіону.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'Сервер перенаправляє запити до бакета $bucket на іншу адресу. Перевірте ендпоінт і регіон.';
  }

  @override
  String get vaultKindS3 => 'S3-сумісне сховище';

  @override
  String get s3FormEndpoint => 'Ендпоінт';

  @override
  String get s3FormRegion => 'Регіон';

  @override
  String get s3FormAddressing => 'Адресація';

  @override
  String get s3FormAddressingPath => 'Бакет у шляху (ендпоінт/бакет)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Бакет в імені хоста (бакет.ендпоінт)';

  @override
  String get s3FormBucket => 'Бакет';

  @override
  String get s3FormFolderHelper => 'Порожнє поле означає весь бакет.';

  @override
  String get s3FormAccessKeyId => 'ID ключа доступу';

  @override
  String get s3FormSecretAccessKey => 'Секретний ключ доступу';

  @override
  String get s3FormHelpTitle => 'Де знайти ці дані';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: ендпоінт регіону, у якому розташований бакет, наприклад https://s3.eu-central-1.amazonaws.com. Використайте ключ доступу користувача IAM із політикою, яка дозволяє s3:ListBucket для цього бакета з префіксом папки, а також s3:GetObject, s3:PutObject і s3:DeleteObject для об’єктів у папці. Більше нічого не потрібно.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: ендпоінт — https://<ID облікового запису>.r2.cloudflarestorage.com, регіон — auto. Створіть API-токен R2 із дозволом «Object Read & Write», обмежений цим бакетом.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: ендпоінт — https://s3.<регіон>.backblazeb2.com, його вказано на сторінці бакета. Створіть ключ застосунку, обмежений цим бакетом. B2 зберігає кожну перезаписану версію файлу, доки її не видалить правило життєвого циклу.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO та інші власні сервери: зазвичай «Бакет у шляху» і регіон, заданий у налаштуваннях сервера.';

  @override
  String get s3FormHelpLifecycle =>
      'Ніколи не дозволяйте правилу життєвого циклу видаляти файли цієї папки: це видалить файли бюджету на всіх пристроях, а FlatPlan помітить це лише тоді, коли зникне файл-маркер .flatplan-vault.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'У папці також є $count іншого файлу, які теж буде синхронізовано.',
      many: 'У папці також є $count інших файлів, які теж буде синхронізовано.',
      few: 'У папці також є $count інші файли, які теж буде синхронізовано.',
      one: 'У папці також є $count інший файл, який теж буде синхронізовано.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'Цей сервер не розпізнає змін, зроблених тієї самої миті. Уникайте редагування одного й того самого періоду на двох пристроях одночасно.';

  @override
  String get s3FormKeyStored => 'Ключ збережено';

  @override
  String get s3FormReplaceKey => 'Замінити ключ';

  @override
  String get s3FormChangeLocationHint =>
      'Щоб використати інший бакет або папку, створіть нове сховище.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'бакет у шляху',
      'other': 'бакет в імені хоста',
    });
    return 'Регіон $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Не вдалося прочитати збережений ключ: $detail';
  }

  @override
  String wizardStepOf({
    required int number,
    required int count,
    required String label,
  }) {
    return 'Крок $number з $count: $label';
  }

  @override
  String get syncProblemWebDavAuthRejected =>
      'Сервер відхилив ім’я користувача або пароль застосунку. Замініть їх у налаштуваннях сховища.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'Папки $folder немає на сервері. Якщо вона на диску, який зараз не підключено, підключіть цей диск.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'У папці більше немає файлу-маркера цього сховища ($marker). Якщо папка на диску, який зараз не підключено, підключіть цей диск. Якщо ні, відкрийте налаштування сховища й перевірте папку; не вилучайте сховище: у ньому містяться ще не синхронізовані зміни.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'Сервер не надав версії (ETag) файлу $name, тому FlatPlan не може безпечно його синхронізувати.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          'Файл $name не текстовий. Перемістіть його з папки сховища в інше місце.',
      'tooLarge':
          'Файл $name більший за 4 МБ. Перемістіть його з папки сховища в інше місце.',
      'other':
          'FlatPlan не може зберігати файл із назвою $name. Перейменуйте його на сервері.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'Сервер відмовився змінювати файли в цій папці (HTTP $status). Перевірте, чи має обліковий запис дозвіл на запис у неї.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'На сервері не залишилося місця для цієї папки.';

  @override
  String get connectWebDavAddressMissing => 'Спочатку введіть адресу папки.';

  @override
  String get connectWebDavUserMissing => 'Введіть ім’я користувача.';

  @override
  String get connectWebDavPasswordMissing => 'Введіть пароль застосунку.';

  @override
  String get connectWebDavAddressInvalid =>
      'Це не адреса папки. Адреса має починатися з https:// та імені сервера.';

  @override
  String get connectWebDavCredentialsRejected =>
      'Сервер відхилив це ім’я користувача або пароль застосунку. Перевірте їх і спробуйте ще раз.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'За адресою $address не знайдено папки WebDAV. Перевірте адресу.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'Ця адреса перенаправляє на $location.';
  }

  @override
  String get connectWebDavUseAddress => 'Використати цю адресу';

  @override
  String get connectWebDavReadOnly =>
      'Цей обліковий запис може читати папку, але не може змінювати файли в ній.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'Сервер перезаписує файл, який уже існує. FlatPlan не може безпечно синхронізуватися з цим сервером.',
      'ignoresIfMatch':
          'Сервер не враховує версій файлів, коли змінює файл. FlatPlan не може безпечно синхронізуватися з цим сервером.',
      'hidesDotFiles':
          'Сервер не показує файлів, назви яких починаються з крапки. FlatPlan не може безпечно синхронізуватися з цим сервером.',
      'noVersions':
          'Сервер не надає версій файлів (ETag). FlatPlan не може безпечно синхронізуватися з цим сервером.',
      'weakVersions':
          'Сервер надає лише ненадійні версії файлів, часто через те, що його годинник відстає. FlatPlan не може безпечно синхронізуватися з цим сервером.',
      'tagsDiffer':
          'Сервер надає різні версії того самого файлу. FlatPlan не може безпечно синхронізуватися з цим сервером.',
      'other':
          'Сервер відхиляє зміни файлу, хоча вказано його поточну версію. FlatPlan не може безпечно синхронізуватися з цим сервером.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'Папки $parent теж не існує. Перевірте адресу.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'У цій папці немає файлу-маркера цього сховища. Використайте обліковий запис, з яким було створено сховище.';

  @override
  String get webDavFormAddress => 'Адреса папки';

  @override
  String get webDavFormAddressHelpTitle => 'Де знайти адресу';

  @override
  String get webDavFormAddressHelp =>
      'У Nextcloud відкрийте «Files» і виберіть «Files settings» унизу ліворуч. Скопіюйте «WebDAV URL» і додайте в кінець назву папки, наприклад …/remote.php/dav/files/alice/Budget. На інших серверах використайте повну WebDAV-адресу папки.';

  @override
  String get webDavFormUserName => 'Ім’я користувача';

  @override
  String get webDavFormPassword => 'Пароль застосунку';

  @override
  String get webDavFormPasswordHelpTitle => 'Як створити пароль застосунку';

  @override
  String get webDavFormPasswordHelp =>
      'У Nextcloud відкрийте «Personal settings», а потім «Security». У розділі «Devices & sessions» введіть назву застосунку й виберіть «Create new app password»; використайте логін і пароль, які з’являться. На інших серверах використайте свій пароль або пароль застосунку, якщо сервер дає змогу його створити.';

  @override
  String get webDavFormStepSignIn => 'Вхід';

  @override
  String get webDavFormStepVault => 'Сховище';

  @override
  String get webDavFormSignedIn => 'вхід виконано';

  @override
  String webDavFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Знайдено $count файлу періоду',
      many: 'Знайдено $count файлів періодів',
      few: 'Знайдено $count файли періодів',
      one: 'Знайдено $count файл періоду',
    );
    return '$_temp0';
  }

  @override
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count іншого файлу .yaml або .md, які теж буде синхронізовано',
      many: '$count інших файлів .yaml або .md, які теж буде синхронізовано',
      few: '$count інші файли .yaml або .md, які теж буде синхронізовано',
      one: '$count інший файл .yaml або .md, який теж буде синхронізовано',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'Ця папка порожня.';

  @override
  String get webDavFolderMissing => 'Цієї папки ще не існує.';

  @override
  String get webDavFormCreateFolder => 'Створити папку';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan не зміг видалити за собою $count тестового файлу: $names. Ви можете видалити їх самі.',
      many:
          'FlatPlan не зміг видалити за собою $count тестових файлів: $names. Ви можете видалити їх самі.',
      few:
          'FlatPlan не зміг видалити за собою $count тестові файли: $names. Ви можете видалити їх самі.',
      one:
          'FlatPlan не зміг видалити за собою $count тестовий файл: $names. Ви можете видалити його самі.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'Пароль застосунку збережено.';

  @override
  String get webDavFormReplacePassword => 'Замінити пароль';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'Не вдалося прочитати збережений пароль: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'Щоб використати іншу папку, створіть нове сховище.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'Сервер і далі надає ненадійну версію файлу $name, часто через те, що годинник сервера відстає. FlatPlan спробує ще раз пізніше.';
  }

  @override
  String get webDavFormCheckFolder => 'Перевірити папку';

  @override
  String get webDavFormMarkerFound => 'У папці є файл-маркер цього сховища.';

  @override
  String get webDavFormMarkerMissing =>
      'У папці немає файлу-маркера цього сховища.';

  @override
  String get webDavFormUseFolder => 'Використати цю папку для цього сховища';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan порівняє кожен файл цього сховища з цією папкою: файли, які є лише з одного боку, буде скопійовано на інший, а там, де файли відрізняються, буде збережено обидві версії.';

  @override
  String get webDavFormFolderTaken =>
      'Після збереження ця папка знову стане папкою сховища.';
}
