// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get languageName => 'Русский';

  @override
  String get shellNavToday => 'Сегодня';

  @override
  String get shellNavStats => 'Статистика';

  @override
  String get shellNextPeriod => 'Следующий период';

  @override
  String get shellNavSettings => 'Настройки';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsVaultTitle => 'Хранилище';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Ошибка открытия хранилища: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return 'Хранилище: $kind';
  }

  @override
  String get settingsVaultHint =>
      'Хранилище — это папка с файлами периодов. Переключать хранилища и управлять ими можно внизу боковой панели.';

  @override
  String get settingsManageVaults => 'Управление хранилищами';

  @override
  String get settingsLanguageTitle => 'Язык';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'Язык системы ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan использует язык системы, если здесь не выбран другой.';

  @override
  String get settingsAiTitle => 'Данные для ИИ-аналитики';

  @override
  String get settingsAiStatsToggle => 'Создавать статистику текущего периода';

  @override
  String get settingsAiStatsHint =>
      'При каждом изменении записывает снимок current_stats.md рядом с файлами периодов, готовый для анализа расходов с помощью ИИ. При отключении файл удаляется.';

  @override
  String get settingsTrackingTitle => 'Активный период учёта';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Текущий период: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Основная валюта: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Всего категорий: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'Активный период не найден.';

  @override
  String get settingsNoPeriodHint =>
      'Чтобы начать учёт, создайте или загрузите шаблон периода.';

  @override
  String get settingsAboutTitle => 'О приложении';

  @override
  String get settingsAboutDescription =>
      'FlatPlan — приложение для планирования бюджета, которое хранит данные прежде всего локально.';

  @override
  String settingsVersion({required String version}) {
    return 'Версия: $version';
  }

  @override
  String get settingsLicenses => 'Лицензии открытого ПО';

  @override
  String get dashboardGreetingMorning => 'Доброе утро';

  @override
  String get dashboardGreetingAfternoon => 'Добрый день';

  @override
  String get dashboardGreetingEvening => 'Добрый вечер';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Последнее изменение: $date';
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
      other: 'осталось $count дня',
      many: 'осталось $count дней',
      few: 'осталось $count дня',
      one: 'остался $count день',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Действия с периодом';

  @override
  String get dashboardEditPeriod => 'Изменить период';

  @override
  String get dashboardManageCategories => 'Управление категориями';

  @override
  String get dashboardBudgetTitle => 'Общий бюджет (план)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return 'из $amount';
  }

  @override
  String get dashboardBudgetTooltip =>
      'Сумма ваших плановых расходов в сравнении с плановым доходом. Цвет показывает запас прочности бюджета по плану.';

  @override
  String get dashboardSpentTitle => 'Всего потрачено (факт)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return 'при доходе $amount';
  }

  @override
  String get dashboardSpentTooltip =>
      'Ваши фактические расходы на текущий момент в сравнении с фактически полученным доходом. Цвет показывает текущий запас прочности по расходам.';

  @override
  String get dashboardOverBudgetTitle => 'Перерасход';

  @override
  String get dashboardOverBudgetNone => 'все категории в пределах лимита';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$over из $total категории сверх лимита',
      many: '$over из $total категорий сверх лимита',
      few: '$over из $total категорий сверх лимита',
      one: '$over из $total категории сверх лимита',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'Насколько вы вышли за план: сумма того, что каждая категория потратила сверх своего лимита. Категории, которые ещё не достигли лимита, этого не компенсируют, так что это деньги, которые пришлось найти сверх плана.';

  @override
  String get dashboardFreeMoneyTitle => 'Свободные деньги';

  @override
  String get dashboardFreeMoneySubtitle =>
      'фактический доход – плановые расходы';

  @override
  String get dashboardFreeMoneyTooltip =>
      'Абсолютно свободный остаток, доступный вам прямо сейчас. Рассчитывается как фактически полученный доход минус все плановые расходы на период.';

  @override
  String get dashboardSectionMandatory => 'Обязательные расходы';

  @override
  String get dashboardSectionOptional => 'Необязательные расходы';

  @override
  String get dashboardSectionIncomes => 'Доходы';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'примерно раз в $days дня',
      many: 'примерно раз в $days дней',
      few: 'примерно раз в $days дня',
      one: 'примерно раз в $days день',
    );
    return 'обычно $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'в среднем $rate/день — к концу периода перерасход $overshoot';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'в среднем $rate/день — в рамках бюджета';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'в среднем $average/день при плане $planned/день';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'в среднем $average/день';
  }

  @override
  String get dashboardSyncAttention => 'Синхронизация требует вашего внимания.';

  @override
  String get dashboardWelcomeTitle => 'Добро пожаловать в FlatPlan';

  @override
  String get dashboardNoPeriod => 'Активный период учёта не найден.';

  @override
  String get dashboardCreateFirstPeriod => 'Создать первый период';

  @override
  String get dashboardVaultUnavailable => 'Хранилище недоступно';

  @override
  String get dashboardOpenVaultSettings => 'Открыть настройки хранилища';

  @override
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit => 'Плановые расходы превышают лимит';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return 'осталось $amount / день';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount можно на покупку';
  }

  @override
  String get categoryTilePlannedCompleted => 'Плановый расход: выполнен';

  @override
  String get categoryTilePlannedPending => 'Плановый расход: ожидается';

  @override
  String get categoryTilePlannedOverdue => 'Плановый расход: просрочен';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось прочитать $count файла периодов',
      many: 'Не удалось прочитать $count файлов периодов',
      few: 'Не удалось прочитать $count файла периодов',
      one: 'Не удалось прочитать $count файл периода',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'Подробнее';

  @override
  String get periodLoadListHint =>
      'Эти файлы лежат в папке периодов, но прочитать их не удалось. Они остаются нетронутыми — исправьте или удалите их и перезапустите приложение.';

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
    return 'строка $line, столбец $column: $detail';
  }

  @override
  String get periodLoadNotAMapping =>
      'верхний уровень — не набор строк «ключ: значение»';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'строка $line: нет поля «$field»';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'строка $line: недопустимое значение поля «$field»: $detail';
  }

  @override
  String get tagChipNoComment => 'Без комментария';

  @override
  String get topTagsTitle => 'Топ тегов';

  @override
  String get topTagsTooltip =>
      'Расходы по #тегам в комментариях к платежам: за этот период и всего по всем периодам. Платёж с несколькими тегами учитывается полностью под каждым из них.';

  @override
  String get topTagsPeriodColumn => 'период';

  @override
  String get topTagsTotalColumn => 'всего';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonAdd => 'Добавить';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Введите число, например $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Ошибка: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Период не найден.';

  @override
  String get categoryDetailCategoryNotFound => 'Категория не найдена.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Потрачено: $spent / Лимит: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Получено: $received / Ожидается: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'Сверх ожидаемого: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Осталось: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'оплачено $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'получено $amount';
  }

  @override
  String get categoryDetailEdit => 'Изменить';

  @override
  String get categoryDetailRemove => 'Удалить';

  @override
  String get categoryDetailRemovePlannedTitle => 'Удалить плановый расход?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'Будут удалены «$description» и связанная фактическая запись, если она есть.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Удалить доход';

  @override
  String get categoryDetailRemoveExpense => 'Удалить расход';

  @override
  String get categoryDetailAmountLabel => 'Сумма';

  @override
  String get categoryDetailCommentLabel =>
      'Комментарий / магазин (необязательно)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Плановые доходы';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Плановые расходы';

  @override
  String get categoryDetailActualIncomeTitle => 'Фактический доход';

  @override
  String get categoryDetailActualSpendingTitle => 'Фактические расходы';

  @override
  String get categoryDetailNoPlannedIncomes => 'Нет плановых доходов.';

  @override
  String get categoryDetailNoPlannedExpenses => 'Нет плановых расходов.';

  @override
  String get categoryDetailNoActualIncome => 'Фактического дохода пока нет.';

  @override
  String get categoryDetailNoActualSpending => 'Фактических расходов пока нет.';

  @override
  String get budgetScalePerDayLeft => 'осталось в день';

  @override
  String get budgetScaleAveragedPerDay => 'в среднем в день';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return 'по плану $amount / день';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount / день';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount сверх лимита';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'По данным за последние $count периода.',
      many: 'По данным за последние $count периодов.',
      few: 'По данным за последние $count периода.',
      one: 'По данным за последний $count период.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'можно на покупку';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'обычная покупка $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'типичная покупка';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'Лимит $amount';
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
    return 'При темпе прошлого периода $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return 'перерасход $amount';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return 'на $amount ниже лимита';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Потрачено $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Мелкие траты занимали до $share% бюджета за последние $count периода.',
      many:
          'Мелкие траты занимали до $share% бюджета за последние $count периодов.',
      few:
          'Мелкие траты занимали до $share% бюджета за последние $count периода.',
      one:
          'Мелкие траты занимали до $share% бюджета за последний $count период.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Мелкие траты $amount · $share% лимита';
  }

  @override
  String get budgetScaleReserveUsedUp => 'Резерв на мелкие траты исчерпан';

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
      other: 'раз в $daysString дня',
      many: 'раз в $daysString дней',
      few: 'раз в $daysString дня',
      one: 'раз в $daysString день',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'Осталось $amount';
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
      other: '$purchases прошлой покупки',
      many: '$purchases прошлым покупкам',
      few: '$purchases прошлым покупкам',
      one: '$purchases прошлой покупке',
    );
    return 'Осталось $amount ≈ $count × $typical · по $_temp0';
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
      other: '$purchases прошлой покупки',
      many: '$purchases прошлым покупкам',
      few: '$purchases прошлым покупкам',
      one: '$purchases прошлой покупке',
    );
    return 'Осталось $amount < 1 × $typical · по $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Отметить как оплаченный';

  @override
  String get plannedPaymentTitleReceived => 'Отметить как полученный';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Запланировано $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Оплаченная сумма';

  @override
  String get plannedPaymentAmountReceived => 'Полученная сумма';

  @override
  String get plannedPaymentConfirmPaid => 'Отметить оплату';

  @override
  String get plannedPaymentConfirmReceived => 'Отметить получение';

  @override
  String get categoryEditorBackTooltip => 'Назад к периоду';

  @override
  String get categoryEditorTitle => 'Управление категориями';

  @override
  String get categoryEditorAddCategory => 'Добавить категорию';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Настроено $count категории',
      many: 'Настроено $count категорий',
      few: 'Настроено $count категории',
      one: 'Настроена $count категория',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'Категорий пока нет';

  @override
  String get categoryEditorEmptyHint =>
      'Нажмите «Добавить категорию», чтобы начать.';

  @override
  String get categoryEditorDeleteTitle => 'Удалить категорию';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return 'Вы уверены, что хотите удалить «$name»? Все плановые и записанные расходы в этой категории будут потеряны.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return 'Вы уверены, что хотите удалить «$name»? Все плановые и записанные доходы в этой категории будут потеряны.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Удалить';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'Категория «$name» удалена';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Обязательный';

  @override
  String get categoryEditorBadgeOptional => 'Необязательный';

  @override
  String get categoryEditorBadgeIncome => 'Доход';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return 'лимит $amount';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return 'ожидается $amount';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'Дневной бюджет включён';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count планового расхода',
      many: '$count плановых расходов',
      few: '$count плановых расхода',
      one: '$count плановый расход',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count планового дохода',
      many: '$count плановых доходов',
      few: '$count плановых дохода',
      one: '$count плановый доход',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Удалить категорию';

  @override
  String get categoryDialogTitleEdit => 'Изменить категорию';

  @override
  String get categoryDialogTitleNew => 'Новая категория';

  @override
  String get categoryDialogNameLabel => 'Название категории';

  @override
  String get categoryDialogNameHint => 'например, Продукты, Аренда';

  @override
  String get categoryDialogDescriptionLabel => 'Описание (необязательно)';

  @override
  String get categoryDialogLimitLabel => 'Лимит расходов (необязательно)';

  @override
  String get categoryDialogExpectedLabel => 'Ожидаемая сумма (необязательно)';

  @override
  String get categoryDialogLimitHint => 'например, 500,00';

  @override
  String get categoryDialogTypeLabel => 'Тип категории';

  @override
  String get categoryDialogTypeMandatory => 'Обязательный расход';

  @override
  String get categoryDialogTypeOptional => 'Необязательный расход';

  @override
  String get categoryDialogTypeIncome => 'Доход';

  @override
  String get categoryDialogDailyAllowance => 'Дневной бюджет';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Показывать остаток бюджета на день для этой категории.';

  @override
  String get categoryDialogThresholdLabel => 'Порог крупной покупки';

  @override
  String get categoryDialogThresholdHelper =>
      'Суммы от этого порога и выше считаются покупками, меньшие — мелкими тратами. Оставьте поле пустым, чтобы не получать совет о сумме на покупку.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Предложено по вашей истории: $amount — суммы от этого порога и выше считаются покупками, меньшие — мелкими тратами. Оставьте поле пустым, чтобы не получать совет о сумме на покупку.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'Категория «$name» обновлена';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'This category was removed elsewhere, so the change was not applied';

  @override
  String categoryDialogAdded({required String name}) {
    return 'Категория «$name» добавлена';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Период «$name» создан.';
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
    return 'Выполнен переход к периоду $name.';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'Период «$name» обновлён.';
  }

  @override
  String get periodDialogStartDate => 'Дата начала:';

  @override
  String get periodDialogEditTitle => 'Изменить период';

  @override
  String get periodDialogNameLabel => 'Название периода';

  @override
  String get periodDialogEditPreviousEnds =>
      'Предыдущий период закончится за день до этой даты начала.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'Период сменит место относительно других: $names. Периоды идут в порядке дат начала, поэтому порядок в боковой панели и текущий период могут измениться.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '«$name»';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest и $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'Создать первый период';

  @override
  String get periodDialogCreateFirstNameLabel =>
      'Название периода (например, Февраль 2026)';

  @override
  String get periodDialogCurrencyLabel =>
      'Основная валюта (например, EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'Дата окончания рассчитывается автоматически: 30 дней от начала или до начала следующего периода.';

  @override
  String get periodDialogCreateConfirm => 'Создать';

  @override
  String get periodDialogGenerateTitle => 'Создать следующий период';

  @override
  String get periodDialogGenerateNameLabel =>
      'Название нового периода (например, Март 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'Категории и регулярные плановые платежи переносятся из «$template». Разовые платежи и фактические расходы не переносятся.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'Предыдущий период автоматически закончится за день до этой даты начала.';

  @override
  String get periodDialogGenerateConfirm => 'Создать';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': '$day-е число месяца',
      'two': '$day-е число месяца',
      'few': '$day-е число месяца',
      'other': '$day-е число месяца',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Изменить плановый расход';

  @override
  String get plannedExpenseTitleNew => 'Новый плановый расход';

  @override
  String get plannedExpenseDescriptionLabel => 'Описание';

  @override
  String get plannedExpenseDescriptionHint => 'например, Аренда, Страховка';

  @override
  String get plannedExpenseAmountLabel => 'Сумма';

  @override
  String get plannedExpenseAmountHint => 'например, 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Срок оплаты';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'День месяца';

  @override
  String get plannedExpenseDueTypeExact => 'Точная дата';

  @override
  String get plannedExpenseDayLabel => 'День (1–31)';

  @override
  String get plannedExpenseDateLabel => 'Дата';

  @override
  String get plannedExpenseDatePlaceholder => 'Выберите дату';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'Плановый расход «$description» обновлён';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Плановый расход «$description» добавлен';
  }

  @override
  String get statsTitle => 'Статистика';

  @override
  String get statsNoPeriods => 'Пока нет периодов для графика.';

  @override
  String get statsAllPeriods => 'Все периоды';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Диапазон периодов';

  @override
  String get statsRangeFromTo => 'С – по';

  @override
  String get statsRangeApply => 'Применить';

  @override
  String get statsSubjectAll => 'Всё (расходы и доходы)';

  @override
  String get statsGroupTotals => 'ИТОГИ';

  @override
  String get statsGroupExpenses => 'РАСХОДЫ';

  @override
  String get statsGroupIncome => 'ДОХОДЫ';

  @override
  String get statsGroupTags => 'ТЕГИ';

  @override
  String get statsSearchHint => 'Поиск…';

  @override
  String get statsLineSpent => 'Потрачено';

  @override
  String get statsLineEarned => 'Получено';

  @override
  String get statsNoPeriodsInRange => 'В этом диапазоне нет периодов.';

  @override
  String get statsNothingRecorded =>
      'По выбранным пунктам в этом диапазоне ничего не записано.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count платежа',
      many: '$count платежей',
      few: '$count платежа',
      one: '$count платёж',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'В этом периоде ничего не записано.';

  @override
  String get statsPaymentsClose => 'Закрыть';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'лимит  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return 'Не удалось установить защищённое соединение с $host: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$host не ответил за $seconds с.',
      many: '$host не ответил за $seconds с.',
      few: '$host не ответил за $seconds с.',
      one: '$host не ответил за $seconds с.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return 'Не удалось связаться с $host: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return '$host ответил кодом $status; попытка будет повторена позже.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub попросил FlatPlan снизить частоту запросов; попытка будет повторена позже.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab отклонил токен. Замените его в настройках хранилища.',
      'github': 'GitHub отклонил токен. Замените его в настройках хранилища.',
      'other': 'Сервер отклонил токен. Замените его в настройках хранилища.',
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
          'GitLab отклонил токен: $reason. Замените его в настройках хранилища.',
      'github':
          'GitHub отклонил токен: $reason. Замените его в настройках хранилища.',
      'other':
          'Сервер отклонил токен: $reason. Замените его в настройках хранилища.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return 'Сертификат $host не является доверенным или изменился. Подтвердите доверие к нему в настройках хранилища.';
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
      'gitlab': 'Непредвиденный ответ от GitLab: $detail',
      'github': 'Непредвиденный ответ от GitHub: $detail',
      'other': 'Непредвиденный ответ от сервера: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab не вернул идентификатор blob для $path';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub перенаправляет на $location.',
      'other': 'Сервер перенаправляет на $location.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRedirectedNoLocation({
    required String provider,
    required int status,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub ответил HTTP $status, не указав, куда перенаправлять.',
      'other': 'Сервер ответил HTTP $status, не указав, куда перенаправлять.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return 'Репозиторий $repository переименован в $newName. Создайте для него новое хранилище.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return 'Репозиторий $repository перемещён. Создайте для него новое хранилище.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Репозиторий $repository не найден, или у токена нет к нему доступа. Возможно, он был переименован или удалён.',
      'other':
          'Репозиторий $repository не найден. Возможно, он был переименован или удалён.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return '$repository — уже не тот репозиторий, с которым было создано это хранилище. Создайте новое хранилище.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return 'Репозиторий $repository архивирован на GitHub, поэтому отправить в него изменения нельзя.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return 'Ветка «$branch» не найдена в репозитории $repository.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '«$path» — это файл, а не папка.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub вернул содержимое «$folder» лишь частично, поэтому FlatPlan не будет синхронизировать эту папку.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab отклонил отправку изменений в ветку «$branch»: $detail. Используйте другую ветку или токен с ролью Maintainer.',
      'github':
          'GitHub отклонил отправку изменений в ветку «$branch»: $detail. Проверьте, что у токена есть право Contents: Read and write и ветка не защищена.',
      'other':
          'Сервер отклонил отправку изменений в ветку «$branch»: $detail. Проверьте, что у токена есть право write:repository и ветка не защищена.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'Данные на сервере менялись во время синхронизации; попытка будет повторена позже.';

  @override
  String get syncProblemUnknown => 'Что-то пошло не так.';

  @override
  String get syncStatusSyncing => 'Синхронизация…';

  @override
  String get syncStatusOffline => 'Нет связи';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изменения ожидают отправки',
      many: '$count изменений ожидают отправки',
      few: '$count изменения ожидают отправки',
      one: '$count изменение ожидает отправки',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Ошибка синхронизации';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Ошибка синхронизации: $problem';
  }

  @override
  String get syncStatusNever => 'Ещё не синхронизировано';

  @override
  String get syncStatusSyncedNow => 'Синхронизировано только что';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Синхронизировано $minutes мин назад',
      many: 'Синхронизировано $minutes мин назад',
      few: 'Синхронизировано $minutes мин назад',
      one: 'Синхронизировано $minutes мин назад',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Синхронизировано $hours ч назад',
      many: 'Синхронизировано $hours ч назад',
      few: 'Синхронизировано $hours ч назад',
      one: 'Синхронизировано $hours ч назад',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Синхронизировано $days дн. назад',
      many: 'Синхронизировано $days дн. назад',
      few: 'Синхронизировано $days дн. назад',
      one: 'Синхронизировано $days дн. назад',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Требует внимания';

  @override
  String get vaultSwitcherTooltip => 'Сменить хранилище';

  @override
  String get vaultSwitcherManage => 'Управление хранилищами…';

  @override
  String get vaultsDefaultName => 'Мой бюджет';

  @override
  String get vaultsLastNotRemovable => 'Последнее хранилище нельзя убрать.';

  @override
  String get vaultAccessKindUnsupported =>
      'Этот тип хранилища не поддерживается в данной версии.';

  @override
  String get vaultAccessSecretMissing =>
      'Войдите в это хранилище заново в его настройках.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'Папка «$path» не найдена. Выберите её заново в настройках хранилища.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan не смог открыть «$path»: доступ запрещён. Выберите папку заново в настройках хранилища.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan не смог открыть «$path» ($detail). Выберите папку заново в настройках хранилища.';
  }

  @override
  String get vaultAccessOpenFailed => 'Не удалось открыть это хранилище.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'Не удалось открыть это хранилище: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'Не удалось прочитать список хранилищ. Он перемещён в $file, и создан новый список. Ваши файлы периодов не затронуты.';
  }

  @override
  String get vaultBannerDismiss => 'Закрыть';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изменения ожидают синхронизации.',
      many: '$count изменений ожидают синхронизации.',
      few: '$count изменения ожидают синхронизации.',
      one: '$count изменение ожидает синхронизации.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Открыть настройки хранилища';

  @override
  String vaultRemoveTitle({required String name}) {
    return 'Убрать «$name»?';
  }

  @override
  String get vaultRemoveBody =>
      'FlatPlan забудет это хранилище. Ваши файлы не удаляются.';

  @override
  String get vaultRemoveConfirm => 'Убрать';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return 'Не удалось убрать «$name»: $detail';
  }

  @override
  String get vaultRemoveAction => 'Убрать';

  @override
  String get vaultListTitle => 'Хранилища';

  @override
  String get vaultListNewVault => 'Новое хранилище';

  @override
  String get vaultListCurrent => 'Текущее';

  @override
  String get vaultListNeedsAttention => 'Требует внимания';

  @override
  String get vaultListSyncNow => 'Синхронизировать';

  @override
  String get vaultListEdit => 'Изменить';

  @override
  String get vaultKindLocal => 'Локальная папка';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'Не поддерживается ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'Токен истёк $date';
  }

  @override
  String get vaultKindTokenExpiresToday => 'Токен истекает сегодня';

  @override
  String get vaultKindTokenExpiresTomorrow => 'Токен истекает завтра';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Токен истекает через $days дня',
      many: 'Токен истекает через $days дней',
      few: 'Токен истекает через $days дня',
      one: 'Токен истекает через $days день',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'Токен истекает $date';
  }

  @override
  String get vaultFormTitleNew => 'Новое хранилище';

  @override
  String get vaultFormTitleEdit => 'Изменить хранилище';

  @override
  String get vaultFormMissing => 'Этого хранилища больше нет.';

  @override
  String get vaultFormUnsupported =>
      'Этот тип хранилища не поддерживается в данной версии. Обновите FlatPlan, чтобы открыть это хранилище.';

  @override
  String get vaultFormSelectFolder => 'Выбор папки хранилища';

  @override
  String get vaultFormFolderDefault =>
      'Хранится внутри приложения, пока вы не выберете папку.';

  @override
  String get vaultFormChooseFolder => 'Выбрать папку…';

  @override
  String get vaultFormStoredOnDevice =>
      'Это хранилище находится внутри приложения на этом устройстве.';

  @override
  String get connectAddressMissing => 'Сначала введите адрес сервера.';

  @override
  String get connectTokenMissing => 'Сначала введите токен доступа.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab отклонил этот токен. Проверьте его и попробуйте ещё раз.',
      'github':
          'GitHub отклонил этот токен. Проверьте его и попробуйте ещё раз.',
      'other':
          'Сервер отклонил этот токен. Проверьте его и попробуйте ещё раз.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'Этот репозиторий доступен вам для чтения, но не для отправки изменений.';

  @override
  String get connectRepositoryArchived =>
      'Этот репозиторий архивирован, поэтому отправить в него изменения нельзя.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Этот токен даёт право на чтение, но не на запись. Создайте токен с правом Contents: Read and write.',
      'other':
          'Этот токен даёт право на чтение, но не на запись. Создайте токен с правом Repository: Read and Write.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'Этот токен типа classic не даёт доступа к приватным репозиториям. Создайте токен типа fine-grained кнопкой ниже.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'Этому токену типа legacy нужна область доступа «api». Создайте новый токен с этой областью или токен типа fine-grained с правами, перечисленными ниже.';

  @override
  String connectNoGiteaApi({required String address}) {
    return 'По адресу $address не найден API Gitea или Forgejo. Проверьте адрес.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'Сервер перенаправляет на $server. Укажите этот адрес.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'На этом сервере работает версия $version, а для FlatPlan нужен Gitea или Forgejo версии 1.$minimumMinor или новее.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return '$host ответил кодом $status. Попробуйте ещё раз чуть позже.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub попросил FlatPlan снизить частоту запросов. Попробуйте ещё раз чуть позже.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Непредвиденная ошибка: $detail';
  }

  @override
  String get connectFolderChecking => 'Проверка папки…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count файла периодов',
      many: 'Найдено $count файлов периодов',
      few: 'Найдено $count файла периодов',
      one: 'Найден $count файл периода',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'Файлов периодов здесь пока нет, они будут созданы при первой синхронизации';

  @override
  String get connectFolderMissing =>
      'Папка не найдена, она будет создана при первой синхронизации';

  @override
  String get connectFolderNewRepository =>
      'Новый репозиторий, ветка будет создана при первой синхронизации';

  @override
  String get connectFolderUnreadable => 'Не удалось прочитать папку';

  @override
  String get connectListHintPublicRepository =>
      'Публичный репозиторий? Вставьте owner/repo.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'У этого токена нет приватных репозиториев. Выберите репозиторий в разделе «Repository access» при создании токена или вставьте owner/repo.';

  @override
  String get remoteFormConnect => 'Подключиться';

  @override
  String get remoteFormTokenStored => 'Токен сохранён';

  @override
  String get remoteFormReplaceToken => 'Заменить токен';

  @override
  String get remoteFormConnected => 'Подключено';

  @override
  String get remoteFormTokenVerified => 'Токен проверен';

  @override
  String get remoteFormHttpAllowed =>
      'Для внутренних серверов допускается http://.';

  @override
  String get remoteFormTokenHelpTitle => 'Как создать токен';

  @override
  String get remoteFormStepToken => 'Токен';

  @override
  String get remoteFormStepRepository => 'Репозиторий';

  @override
  String get remoteFormStepLocation => 'Расположение';

  @override
  String get remoteFormLocation => 'Расположение';

  @override
  String get remoteFormChangeLocationHint =>
      'Чтобы использовать другой репозиторий или папку, создайте новое хранилище.';

  @override
  String get remoteFormTrustedCertificate => 'Доверенный сертификат';

  @override
  String get remoteFormTrustAgain => 'Доверять заново';

  @override
  String get remoteFormBranch => 'Ветка';

  @override
  String get remoteFormBranchWillBeCreated =>
      'Будет создана при первой синхронизации';

  @override
  String get remoteFormRepository => 'Репозиторий';

  @override
  String get remoteFormFolder => 'Папка';

  @override
  String get remoteFormFolderHelper =>
      'Если оставить пустым, используется корень репозитория.';

  @override
  String get vaultFormName => 'Название';

  @override
  String get vaultFormNameRequired => 'Укажите название хранилища.';

  @override
  String get vaultFormCreateVault => 'Создать хранилище';

  @override
  String get remoteFormBack => 'Назад';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'Не удалось сохранить хранилище: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'Не удалось прочитать сохранённый токен: $detail';
  }

  @override
  String get remoteFormTrustTitle => 'Доверять этому сертификату?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return '$host предъявил сертификат, которому ваша система не доверяет.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Субъект: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Будет принят только этот сертификат. Прежде чем доверять ему, сверьте отпечаток с данными вашего сервера.';

  @override
  String get remoteFormTrustConfirm => 'Доверять';

  @override
  String get gitlabFormSelfHosted => 'Собственный сервер';

  @override
  String get gitlabFormInstanceUrl => 'URL сервера';

  @override
  String get gitlabFormProject => 'Проект';

  @override
  String get gitlabFormProjectHint =>
      'Начните вводить для поиска или вставьте group/repo';

  @override
  String get gitlabFormAvatarsForbidden =>
      'Для логотипов проектов токену нужно право Avatar: Read; вместо них показаны инициалы.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (рекомендуется)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. В разделе «Group and project access» выберите репозиторий хранилища, затем выдайте права Project: Read, Branch: Read, Repository: Read и Commit: Create; добавьте Avatar: Read, чтобы видеть логотипы проектов. На вкладке User выдайте Project: Read. Доступно на всех тарифах начиная с GitLab 19.2.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Область доступа «api». Нужен на серверах с GitLab старше 18.10. Администраторы могут запретить токены типа legacy после заданной ими даты; тогда GitLab отвечает списком прав fine-grained, которые нужно использовать вместо них.';

  @override
  String get giteaFormServerUrl => 'URL сервера';

  @override
  String get giteaFormToken => 'Токен доступа';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'Подключено к $server';
  }

  @override
  String get giteaFormRepositoryHint =>
      'Начните вводить для поиска или вставьте owner/repo';

  @override
  String get giteaFormPublicRepositoryHint =>
      'Публичный репозиторий? Введите его название или вставьте owner/repo.';

  @override
  String get giteaFormTokenHelp =>
      'В User settings → Applications создайте новый токен. Задайте ему имя, установите для «Repository and organization access» значение «All» (или, если сервер это позволяет, репозитории, нужные хранилищу) и задайте для права «repository» чтение и запись. Больше ничего не нужно. Токен показывается один раз — скопируйте его, прежде чем уйти со страницы.';

  @override
  String get githubFormCreateToken => 'Создать токен на GitHub';

  @override
  String get githubFormConnected => 'Подключено к GitHub';

  @override
  String get githubFormRepositoryHint =>
      'Начните вводить для фильтрации или вставьте owner/repo';

  @override
  String get githubFormTokenHelpTitle => 'Что нужно токену';

  @override
  String get githubFormTokenHelp =>
      'В разделе «Repository access» выберите «Only select repositories» и укажите репозиторий для вашего бюджета. «Contents: Read and write» уже задано. Срок действия можно изменить, вплоть до «No expiration». Нажмите «Generate token» и вставьте токен сюда: GitHub показывает его только один раз.';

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
    return 'Шаг $number из $count: $label';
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
