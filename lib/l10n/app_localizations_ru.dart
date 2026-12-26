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
  String get dashboardCheckAgain => 'Проверить ещё раз';

  @override
  String get dashboardEmptyFolderHint =>
      'Если вы очистили папку намеренно, FlatPlan может начать в ней заново.';

  @override
  String get dashboardUseEmptyFolder => 'Использовать эту папку как есть';

  @override
  String get commonPlannedExceedsLimit => 'Плановые расходы превышают лимит';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'Плановые доходы превышают ожидаемую сумму';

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
  String get categoryTilePlannedIncomeReceived => 'Плановый доход: получен';

  @override
  String get categoryTilePlannedIncomePending => 'Плановый доход: ожидается';

  @override
  String get categoryTilePlannedIncomeOverdue => 'Плановый доход: просрочен';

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
      other: 'В хранилище $count копии файлов периодов',
      many: 'В хранилище $count копий файлов периодов',
      few: 'В хранилище $count копии файлов периодов',
      one: 'В хранилище $count копия файла периода',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'Посмотреть копии';

  @override
  String get periodCopyListHintLocal =>
      'В каждом из этих файлов — вторая версия периода: её создала программа синхронизации или сам FlatPlan, когда период изменили в двух местах одновременно. FlatPlan показывает период из его основного файла и никогда не удаляет копии. Сравните каждую копию с периодом, внесите в FlatPlan то, чего не хватает, а затем удалите копию из папки хранилища.';

  @override
  String get periodCopyListHintRemote =>
      'В каждом из этих файлов — вторая версия периода: FlatPlan создал её, когда период изменили в двух местах одновременно. FlatPlan показывает период из его основного файла и никогда не удаляет копии. Сравните каждую копию с периодом, внесите в FlatPlan то, чего не хватает, а затем удалите копию из папки хранилища на сервере: при следующей синхронизации FlatPlan уберёт её и с этого устройства.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Копия периода «$period», изменена $copyChanged · FlatPlan показывает файл $mainFile, изменён $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Данные те же, что и в периоде: эту копию можно удалить.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'Изменения в периоде «$period» ещё не сохранены: $reason. Эти изменения остаются в FlatPlan, и он сохранит их, как только сможет.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'папка хранилища «$path» не найдена';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'в папке хранилища «$path» больше нет файлов периодов';
  }

  @override
  String get periodSaveReasonVaultUnavailable => 'хранилище не удаётся открыть';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return 'Период «$period» изменили и в другом месте. Ваша версия сохранена; другая осталась в файле $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return 'В другом месте период «$period» изменили позже, чем здесь, и показана та версия. Ваше изменение сохранено в файле $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return 'Файл $mainFile не удалось прочитать, или он постоянно менялся, поэтому ваше изменение в периоде «$period» сохранено в другом файле: $file.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Пока не удалось сохранить изменения в периоде «$period»: $reason. Эти изменения остаются в FlatPlan, и он повторит попытку.';
  }

  @override
  String get periodSaveNotResponding =>
      'Папка хранилища не отвечает. Ваши изменения остаются в FlatPlan, и он сохранит их, когда папка ответит.';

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
  String get categoryDetailRemovePlannedIncomeTitle =>
      'Удалить плановый доход?';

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
  String get categoryDetailIncomeCommentLabel =>
      'Комментарий / источник (необязательно)';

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
      'Эту категорию удалили в другом месте, поэтому изменение не применено';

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
    return 'Период «$name» не создан: $reason';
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
  String get plannedIncomeTitleEdit => 'Изменить плановый доход';

  @override
  String get plannedExpenseTitleNew => 'Новый плановый расход';

  @override
  String get plannedIncomeTitleNew => 'Новый плановый доход';

  @override
  String get plannedExpenseDescriptionLabel => 'Описание';

  @override
  String get plannedExpenseDescriptionHint => 'например, Аренда, Страховка';

  @override
  String get plannedIncomeDescriptionHint => 'например, Зарплата, Премия';

  @override
  String get plannedExpenseAmountLabel => 'Сумма';

  @override
  String get plannedExpenseAmountHint => 'например, 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Срок оплаты';

  @override
  String get plannedIncomeDueDateTitle => 'Ожидаемая дата';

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
  String plannedIncomeUpdated({required String description}) {
    return 'Плановый доход «$description» обновлён';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'Этот плановый расход удалили в другом месте, поэтому изменение не применено';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'Этот плановый доход удалили в другом месте, поэтому изменение не применено';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Плановый расход «$description» добавлен';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'Плановый доход «$description» добавлен';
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
  String statsChartTooltipExpected({required String amount}) {
    return 'ожидается  $amount';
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
    return 'В папке хранилища «$path» больше нет файлов периодов. Если она находится на отдельном диске или сетевом ресурсе, подключите его снова.';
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
    return 'Сервер S3 не знает ключ доступа $accessKeyId. Замените его в настройках хранилища.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'Сервер S3 не принял подпись ключа доступа $accessKeyId: секретный ключ неверен, или прокси-сервер изменяет запросы. Проверьте ключ в настройках хранилища.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'У ключа доступа нет права на просмотр списка файлов в $location. Выдайте ему это право или проверьте ключ в настройках хранилища.',
      'read':
          'У ключа доступа нет права на чтение $location. Выдайте ему это право или проверьте ключ в настройках хранилища.',
      'write':
          'У ключа доступа нет права на запись в $location. Выдайте ему это право или проверьте ключ в настройках хранилища.',
      'other':
          'У ключа доступа нет права на удаление $location. Выдайте ему это право или проверьте ключ в настройках хранилища.',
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
          'У ключа доступа нет права на просмотр списка файлов в $location ($detail). Выдайте ему это право или проверьте ключ в настройках хранилища.',
      'read':
          'У ключа доступа нет права на чтение $location ($detail). Выдайте ему это право или проверьте ключ в настройках хранилища.',
      'write':
          'У ключа доступа нет права на запись в $location ($detail). Выдайте ему это право или проверьте ключ в настройках хранилища.',
      'other':
          'У ключа доступа нет права на удаление $location ($detail). Выдайте ему это право или проверьте ключ в настройках хранилища.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'Бакет $bucket не найден. Возможно, он был удалён, или ключ доступа его не видит.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Бакет $bucket находится в регионе $region. Создайте новое хранилище с этим регионом и его эндпоинтом.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'Сервер перенаправляет запросы к бакету $bucket на другой адрес. Проверьте эндпоинт и регион и создайте новое хранилище с правильными значениями.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return 'Сервер $host отклонил запрос, потому что часы на этом устройстве показывают неверное время. Исправьте дату и время, затем повторите синхронизацию.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'Сервер вернул список файлов в $location лишь частично, поэтому FlatPlan не будет синхронизировать эту папку. Проверьте сервер или используйте папку, в которой меньше файлов.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'Из $location пропал файл-маркер .flatplan-vault: папку очистили или заменили, её файлы удалило правило жизненного цикла, или ключ теперь видит другой бакет. FlatPlan не будет синхронизировать эту папку, поэтому с этого устройства ничего не удалится. Отключите все правила жизненного цикла, которые удаляют файлы этой папки, затем создайте для неё новое хранилище.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return 'Папка $location теперь принадлежит другому хранилищу: её файл-маркер .flatplan-vault изменился. FlatPlan не будет её синхронизировать. Создайте для этой папки новое хранилище.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return 'Размер файла $location — $megabytes МБ, это больше любого файла, который записывает FlatPlan. Переместите его из папки хранилища в другое место.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return 'Файл $location не текстовый, поэтому он не может быть файлом бюджета. Переместите его из папки хранилища в другое место.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'Вместо списка файлов папки сервер вернул $value. Проверьте эндпоинт и адресацию.',
      'otherBucket':
          'Сервер вернул список файлов бакета $value, а не бакета этого хранилища. Проверьте эндпоинт и адресацию.',
      'otherPrefix':
          'Сервер вернул список файлов другой папки ($value), а не той, что была запрошена.',
      'noTruncationFlag':
          'Сервер не указал, есть ли у списка файлов продолжение.',
      'entryIncomplete':
          'В списке от сервера есть файл без имени, версии или размера.',
      'subfolderIncomplete':
          'В списке от сервера есть вложенная папка без имени.',
      'keyOutsideFolder':
          'В списке от сервера есть файл $value, который находится вне папки.',
      'probeObjectExists':
          'Сервер утверждает, что тестовый файл с новым случайным именем уже существует, поэтому нельзя полагаться на то, что он не даст перезаписать файл.',
      'other': 'Ответ сервера не удаётся прочитать.',
    });
    return '$_temp0 FlatPlan не синхронизирует данные, если ответу нельзя доверять.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Сначала введите эндпоинт.',
      'region': 'Сначала введите регион.',
      'bucket': 'Сначала введите имя бакета.',
      'accessKeyId': 'Сначала введите ID ключа доступа.',
      'secretAccessKey': 'Сначала введите секретный ключ доступа.',
      'other': 'Сначала заполните все поля.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Введите эндпоинт в виде https://host или https://host:port и ничего не добавляйте после него.',
      'region':
          'Название региона может содержать только буквы, цифры, точки, дефисы и знаки подчёркивания, например eu-west-3.',
      'bucket':
          'Имя бакета может содержать только буквы, цифры, точки, дефисы и знаки подчёркивания и не может быть просто «.» или «..».',
      'folder': 'Ни одна папка в пути не может называться «.» или «..».',
      'accessKeyId': 'В ID ключа доступа не бывает пробелов и косых черт.',
      'other': 'Проверьте это поле.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'При адресации «Бакет в имени хоста» имя бакета ставится перед именем хоста сервера, а с IP-адресом или localhost это невозможно. Выберите «Бакет в пути».',
      'capitals':
          'При адресации «Бакет в имени хоста» имя бакета становится частью имени хоста, а в нём не может быть заглавных букв и знаков подчёркивания. Выберите «Бакет в пути».',
      'other':
          'Если в имени бакета есть точки, адресация «Бакет в имени хоста» не соответствует https-сертификату сервера. Выберите «Бакет в пути».',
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
          'Сервер не знает ID ключа доступа $accessKeyId. Проверьте его и попробуйте ещё раз.',
      'other':
          'Сервер не принял подпись: секретный ключ доступа не соответствует $accessKeyId, или прокси-сервер изменяет запросы. Проверьте ключ и попробуйте ещё раз.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'Не удалось установить защищённое соединение с $host ($detail). Если сервер не использует https, введите эндпоинт с http:// в начале.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'Этот ключ может читать папку, но не может записывать в неё. Выдайте ему право на запись и удаление объектов в этой папке или используйте другой ключ.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'Этот ключ может читать папку, но не может записывать в неё ($detail). Выдайте ему право на запись и удаление объектов в этой папке или используйте другой ключ.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'Этот ключ может записывать файлы в папку, но не может удалять их из неё, а FlatPlan нужно и то и другое. После проверки в папке остался файл, имя которого начинается с .flatplan-probe; FlatPlan его не учитывает, и вы можете его удалить.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'Этот ключ может записывать файлы в папку, но не может удалять их из неё ($detail), а FlatPlan нужно и то и другое. После проверки в папке остался файл, имя которого начинается с .flatplan-probe; FlatPlan его не учитывает, и вы можете его удалить.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'В этой папке есть файл .flatplan-vault, который записал не FlatPlan (он начинается с «$detail»). Используйте другую папку.';
  }

  @override
  String get connectS3OtherVault =>
      'Этот ключ ведёт не в папку хранилища, а в другую: файла .flatplan-vault в ней нет, или он принадлежит другому хранилищу. Используйте ключ для бакета этого хранилища.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Бакет $bucket находится в регионе $region. Введите этот регион, а также его эндпоинт, если у провайдера для каждого региона он свой.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'Сервер перенаправляет запросы к бакету $bucket на другой адрес. Проверьте эндпоинт и регион.';
  }

  @override
  String get vaultKindS3 => 'S3-совместимое хранилище';

  @override
  String get s3FormEndpoint => 'Эндпоинт';

  @override
  String get s3FormRegion => 'Регион';

  @override
  String get s3FormAddressing => 'Адресация';

  @override
  String get s3FormAddressingPath => 'Бакет в пути (эндпоинт/бакет)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Бакет в имени хоста (бакет.эндпоинт)';

  @override
  String get s3FormBucket => 'Бакет';

  @override
  String get s3FormFolderHelper =>
      'Если оставить пустым, используется весь бакет.';

  @override
  String get s3FormAccessKeyId => 'ID ключа доступа';

  @override
  String get s3FormSecretAccessKey => 'Секретный ключ доступа';

  @override
  String get s3FormHelpTitle => 'Где найти эти данные';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: эндпоинт региона, в котором находится бакет, например https://s3.eu-central-1.amazonaws.com. Используйте ключ доступа пользователя IAM с политикой, которая разрешает s3:ListBucket для этого бакета с префиксом папки, а также s3:GetObject, s3:PutObject и s3:DeleteObject для объектов в папке. Больше ничего не нужно.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: эндпоинт — https://<ID учётной записи>.r2.cloudflarestorage.com, регион — auto. Создайте API-токен R2 с правом «Object Read & Write», ограниченный этим бакетом.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: эндпоинт — https://s3.<регион>.backblazeb2.com, он указан на странице бакета. Создайте ключ приложения, ограниченный этим бакетом. B2 хранит каждую перезаписанную версию файла, пока её не удалит правило жизненного цикла.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO и другие собственные серверы: обычно «Бакет в пути» и регион, заданный в настройках сервера.';

  @override
  String get s3FormHelpLifecycle =>
      'Никогда не позволяйте правилу жизненного цикла удалять файлы этой папки: это удалит файлы бюджета на всех устройствах, а FlatPlan заметит это, только когда исчезнет файл-маркер .flatplan-vault.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'В папке также есть $count другого файла, которые тоже будут синхронизироваться.',
      many:
          'В папке также есть $count других файлов, которые тоже будут синхронизироваться.',
      few:
          'В папке также есть $count других файла, которые тоже будут синхронизироваться.',
      one:
          'В папке также есть $count другой файл, который тоже будет синхронизироваться.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'Этот сервер не распознаёт изменения, сделанные в один и тот же момент. Избегайте изменения одного и того же периода на двух устройствах одновременно.';

  @override
  String get s3FormKeyStored => 'Ключ сохранён';

  @override
  String get s3FormReplaceKey => 'Заменить ключ';

  @override
  String get s3FormChangeLocationHint =>
      'Чтобы использовать другой бакет или папку, создайте новое хранилище.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'бакет в пути',
      'other': 'бакет в имени хоста',
    });
    return 'Регион $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Не удалось прочитать сохранённый ключ: $detail';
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
      'Сервер отклонил имя пользователя или пароль приложения. Замените их в настройках хранилища.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'Папки $folder нет на сервере. Если она находится на диске, который сейчас не подключён, подключите этот диск.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'В папке больше нет файла-маркера этого хранилища ($marker). Если папка находится на диске, который сейчас не подключён, подключите этот диск. Если нет, откройте настройки хранилища и проверьте папку; не убирайте хранилище: в нём находятся ещё не синхронизированные изменения.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'Сервер не сообщил версию (ETag) файла $name, поэтому FlatPlan не может безопасно его синхронизировать.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          'Файл $name не текстовый. Переместите его из папки хранилища в другое место.',
      'tooLarge':
          'Файл $name больше 4 МБ. Переместите его из папки хранилища в другое место.',
      'other':
          'FlatPlan не может хранить файл с именем $name. Переименуйте его на сервере.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'Сервер отказался изменять файлы в этой папке (HTTP $status). Проверьте, есть ли у учётной записи право на запись в неё.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'На сервере не осталось места для этой папки.';

  @override
  String get connectWebDavAddressMissing => 'Сначала введите адрес папки.';

  @override
  String get connectWebDavUserMissing => 'Введите имя пользователя.';

  @override
  String get connectWebDavPasswordMissing => 'Введите пароль приложения.';

  @override
  String get connectWebDavAddressInvalid =>
      'Это не адрес папки. Адрес должен начинаться с https:// и имени сервера.';

  @override
  String get connectWebDavCredentialsRejected =>
      'Сервер отклонил это имя пользователя или пароль приложения. Проверьте их и попробуйте ещё раз.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'По адресу $address не найдена папка WebDAV. Проверьте адрес.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'Этот адрес перенаправляет на $location.';
  }

  @override
  String get connectWebDavUseAddress => 'Использовать этот адрес';

  @override
  String get connectWebDavReadOnly =>
      'Эта учётная запись может читать папку, но не может изменять файлы в ней.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'Сервер перезаписывает файл, который уже существует. FlatPlan не может безопасно синхронизироваться с этим сервером.',
      'ignoresIfMatch':
          'Сервер не учитывает версии файлов, когда изменяет файл. FlatPlan не может безопасно синхронизироваться с этим сервером.',
      'hidesDotFiles':
          'Сервер не показывает файлы, имена которых начинаются с точки. FlatPlan не может безопасно синхронизироваться с этим сервером.',
      'noVersions':
          'Сервер не сообщает версии файлов (ETag). FlatPlan не может безопасно синхронизироваться с этим сервером.',
      'weakVersions':
          'Сервер сообщает только ненадёжные версии файлов, часто из-за того, что его часы отстают. FlatPlan не может безопасно синхронизироваться с этим сервером.',
      'tagsDiffer':
          'Сервер сообщает разные версии одного и того же файла. FlatPlan не может безопасно синхронизироваться с этим сервером.',
      'other':
          'Сервер отклоняет изменения файла, хотя указана его текущая версия. FlatPlan не может безопасно синхронизироваться с этим сервером.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'Папки $parent тоже не существует. Проверьте адрес.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'В этой папке нет файла-маркера этого хранилища. Используйте учётную запись, с которой хранилище было создано.';

  @override
  String get webDavFormAddress => 'Адрес папки';

  @override
  String get webDavFormAddressHelpTitle => 'Где найти адрес';

  @override
  String get webDavFormAddressHelp =>
      'В Nextcloud откройте «Files» и выберите «Files settings» внизу слева. Скопируйте «WebDAV URL» и добавьте в конец имя папки, например …/remote.php/dav/files/alice/Budget. На других серверах используйте полный WebDAV-адрес папки.';

  @override
  String get webDavFormUserName => 'Имя пользователя';

  @override
  String get webDavFormPassword => 'Пароль приложения';

  @override
  String get webDavFormPasswordHelpTitle => 'Как создать пароль приложения';

  @override
  String get webDavFormPasswordHelp =>
      'В Nextcloud откройте «Personal settings», затем «Security». В разделе «Devices & sessions» введите название приложения и выберите «Create new app password»; используйте логин и пароль, которые появятся. На других серверах используйте свой пароль или пароль приложения, если сервер позволяет его создать.';

  @override
  String get webDavFormStepSignIn => 'Вход';

  @override
  String get webDavFormStepVault => 'Хранилище';

  @override
  String get webDavFormSignedIn => 'вход выполнен';

  @override
  String webDavFolderPeriodFiles({required int count}) {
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
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count другого файла .yaml или .md, которые тоже будут синхронизироваться',
      many:
          '$count других файлов .yaml или .md, которые тоже будут синхронизироваться',
      few:
          '$count других файла .yaml или .md, которые тоже будут синхронизироваться',
      one:
          '$count другой файл .yaml или .md, который тоже будет синхронизироваться',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'Эта папка пуста.';

  @override
  String get webDavFolderMissing => 'Этой папки пока не существует.';

  @override
  String get webDavFormCreateFolder => 'Создать папку';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan не смог удалить за собой $count тестового файла: $names. Вы можете удалить их сами.',
      many:
          'FlatPlan не смог удалить за собой $count тестовых файлов: $names. Вы можете удалить их сами.',
      few:
          'FlatPlan не смог удалить за собой $count тестовых файла: $names. Вы можете удалить их сами.',
      one:
          'FlatPlan не смог удалить за собой $count тестовый файл: $names. Вы можете удалить его сами.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'Пароль приложения сохранён.';

  @override
  String get webDavFormReplacePassword => 'Заменить пароль';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'Не удалось прочитать сохранённый пароль: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'Чтобы использовать другую папку, создайте новое хранилище.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'Сервер по-прежнему сообщает ненадёжную версию файла $name, часто из-за того, что часы сервера отстают. FlatPlan повторит попытку позже.';
  }

  @override
  String get webDavFormCheckFolder => 'Проверить папку';

  @override
  String get webDavFormMarkerFound =>
      'В папке есть файл-маркер этого хранилища.';

  @override
  String get webDavFormMarkerMissing =>
      'В папке нет файла-маркера этого хранилища.';

  @override
  String get webDavFormUseFolder =>
      'Использовать эту папку для этого хранилища';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan сравнит каждый файл этого хранилища с этой папкой: файлы, которые есть только с одной стороны, будут скопированы на другую, а там, где файлы различаются, сохранятся обе версии.';

  @override
  String get webDavFormFolderTaken =>
      'После сохранения эта папка снова станет папкой хранилища.';
}
