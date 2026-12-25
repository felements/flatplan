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
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit =>
      'Заплановані витрати перевищують ліміт';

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
      'This category was removed elsewhere, so the change was not applied';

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
    return 'Period \"$name\" was not created: $reason';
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
  String get plannedExpenseTitleNew => 'Нова запланована витрата';

  @override
  String get plannedExpenseDescriptionLabel => 'Опис';

  @override
  String get plannedExpenseDescriptionHint => 'Наприклад: Оренда, Страхування';

  @override
  String get plannedExpenseAmountLabel => 'Сума';

  @override
  String get plannedExpenseAmountHint => 'Наприклад: 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Термін оплати';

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
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Заплановану витрату «$description» додано';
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
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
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
    return 'Крок $number з $count: $label';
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
