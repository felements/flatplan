// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get languageName => 'Polski';

  @override
  String get shellNavToday => 'Dziś';

  @override
  String get shellNavStats => 'Statystyki';

  @override
  String get shellNextPeriod => 'Następny okres';

  @override
  String get shellNavSettings => 'Ustawienia';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsVaultTitle => 'Archiwum';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Błąd otwierania archiwum: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return 'Archiwum: $kind';
  }

  @override
  String get settingsVaultHint =>
      'Archiwum to folder z plikami okresów. Przełączaj archiwa i zarządzaj nimi na dole paska bocznego.';

  @override
  String get settingsManageVaults => 'Zarządzaj archiwami';

  @override
  String get settingsLanguageTitle => 'Język';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'Systemowy ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan używa języka systemu, chyba że wybierzesz tu inny.';

  @override
  String get settingsAiTitle => 'Dane do analiz AI';

  @override
  String get settingsAiStatsToggle => 'Generuj statystyki bieżącego okresu';

  @override
  String get settingsAiStatsHint =>
      'Przy każdej zmianie zapisuje migawkę current_stats.md obok plików okresów, gotową do analizy wydatków przez AI. Wyłączenie usuwa ten plik.';

  @override
  String get settingsTrackingTitle => 'Aktywne śledzenie';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Bieżący okres: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Waluta główna: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Liczba kategorii: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'Nie znaleziono aktywnego okresu.';

  @override
  String get settingsNoPeriodHint =>
      'Aby zacząć śledzenie, wygeneruj lub wczytaj szablon okresu.';

  @override
  String get settingsAboutTitle => 'O aplikacji';

  @override
  String get settingsAboutDescription =>
      'FlatPlan to aplikacja do budżetowania, która działa przede wszystkim lokalnie.';

  @override
  String settingsVersion({required String version}) {
    return 'Wersja: $version';
  }

  @override
  String get settingsLicenses => 'Licencje open source';

  @override
  String get dashboardGreetingMorning => 'Dzień dobry';

  @override
  String get dashboardGreetingAfternoon => 'Dzień dobry';

  @override
  String get dashboardGreetingEvening => 'Dobry wieczór';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Ostatnia zmiana: $date';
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
      other: 'Pozostało $count dnia',
      many: 'Pozostało $count dni',
      few: 'Pozostały $count dni',
      one: 'Pozostał $count dzień',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Opcje okresu';

  @override
  String get dashboardEditPeriod => 'Edytuj okres';

  @override
  String get dashboardManageCategories => 'Zarządzaj kategoriami';

  @override
  String get dashboardBudgetTitle => 'Budżet całkowity (plan)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return 'z $amount';
  }

  @override
  String get dashboardBudgetTooltip =>
      'Wszystkie planowane wydatki w porównaniu z planowanymi przychodami. Kolory pokazują margines bezpieczeństwa planowanego budżetu.';

  @override
  String get dashboardSpentTitle => 'Wydano łącznie (wykonanie)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return 'wobec przychodu $amount';
  }

  @override
  String get dashboardSpentTooltip =>
      'Wszystkie dotychczasowe rzeczywiste wydatki w porównaniu z rzeczywiście otrzymanymi przychodami. Kolory pokazują obecny margines bezpieczeństwa wydatków.';

  @override
  String get dashboardOverBudgetTitle => 'Ponad budżet';

  @override
  String get dashboardOverBudgetNone =>
      'wszystkie kategorie mieszczą się w limicie';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$over z $total kategorii powyżej limitu',
      many: '$over z $total kategorii powyżej limitu',
      few: '$over z $total kategorii powyżej limitu',
      one: '$over z $total kategorii powyżej limitu',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'O ile przekraczasz plan: suma tego, co każda kategoria wydała ponad własny limit. Kategorie, które mieszczą się w limicie, tego nie równoważą, więc to pieniądze, które trzeba było znaleźć poza planem.';

  @override
  String get dashboardFreeMoneyTitle => 'Wolne środki';

  @override
  String get dashboardFreeMoneySubtitle =>
      'przychody (wykonanie) – wydatki (plan)';

  @override
  String get dashboardFreeMoneyTooltip =>
      'Wolne środki, którymi naprawdę możesz teraz dysponować. Obliczane jako rzeczywiście otrzymane przychody minus wszystkie planowane wydatki na ten okres.';

  @override
  String get dashboardSectionMandatory => 'Wydatki obowiązkowe';

  @override
  String get dashboardSectionOptional => 'Wydatki opcjonalne';

  @override
  String get dashboardSectionIncomes => 'Przychody';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'mniej więcej raz na $days dnia',
      many: 'mniej więcej raz na $days dni',
      few: 'mniej więcej raz na $days dni',
      one: 'mniej więcej raz dziennie',
    );
    return 'zwykle $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'średnio $rate/dzień — grozi przekroczeniem o $overshoot';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'średnio $rate/dzień — w ramach budżetu';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'średnio $average/dzień przy planie $planned/dzień';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'średnio $average/dzień';
  }

  @override
  String get dashboardSyncAttention => 'Synchronizacja wymaga twojej uwagi.';

  @override
  String get dashboardWelcomeTitle => 'Witaj w aplikacji FlatPlan';

  @override
  String get dashboardNoPeriod => 'Nie znaleziono aktywnego okresu.';

  @override
  String get dashboardCreateFirstPeriod => 'Utwórz pierwszy okres';

  @override
  String get dashboardVaultUnavailable => 'Archiwum niedostępne';

  @override
  String get dashboardOpenVaultSettings => 'Otwórz ustawienia archiwum';

  @override
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit =>
      'Planowane wydatki przekraczają limit';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return 'pozostało $amount / dzień';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount bezpiecznie na zakupy';
  }

  @override
  String get categoryTilePlannedCompleted => 'Planowany wydatek: zrealizowany';

  @override
  String get categoryTilePlannedPending => 'Planowany wydatek: oczekujący';

  @override
  String get categoryTilePlannedOverdue => 'Planowany wydatek: po terminie';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się odczytać $count pliku okresu',
      many: 'Nie udało się odczytać $count plików okresów',
      few: 'Nie udało się odczytać $count plików okresów',
      one: 'Nie udało się odczytać $count pliku okresu',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'Pokaż szczegóły';

  @override
  String get periodLoadListHint =>
      'Te pliki są w folderze okresów, ale nie udało się ich odczytać. Pozostały nietknięte — popraw je lub usuń i uruchom aplikację ponownie.';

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
    return 'wiersz $line, kolumna $column: $detail';
  }

  @override
  String get periodLoadNotAMapping =>
      'najwyższy poziom nie jest zbiorem par „klucz: wartość”';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'wiersz $line: brak pola „$field”';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'wiersz $line: nieprawidłowe pole „$field”: $detail';
  }

  @override
  String get tagChipNoComment => 'Brak komentarza';

  @override
  String get topTagsTitle => 'Tagi z największymi wydatkami';

  @override
  String get topTagsTooltip =>
      'Wydatki według #tagów w komentarzach płatności: w tym okresie i łącznie we wszystkich okresach. Płatność z kilkoma tagami liczy się w całości przy każdym z nich.';

  @override
  String get topTagsPeriodColumn => 'okres';

  @override
  String get topTagsTotalColumn => 'łącznie';

  @override
  String get commonCancel => 'Anuluj';

  @override
  String get commonSave => 'Zapisz';

  @override
  String get commonAdd => 'Dodaj';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Wpisz liczbę, np. $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Błąd: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Nie znaleziono okresu.';

  @override
  String get categoryDetailCategoryNotFound => 'Nie znaleziono kategorii.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Wydano: $spent / Limit: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Otrzymano: $received / Oczekiwano: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'Nadwyżka: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Pozostało: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'zapłacono $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'otrzymano $amount';
  }

  @override
  String get categoryDetailEdit => 'Edytuj';

  @override
  String get categoryDetailRemove => 'Usuń';

  @override
  String get categoryDetailRemovePlannedTitle => 'Usunąć planowany wydatek?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'Spowoduje to usunięcie „$description” wraz z powiązanym rzeczywistym zapisem, jeśli taki istnieje.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Usuń przychód';

  @override
  String get categoryDetailRemoveExpense => 'Usuń wydatek';

  @override
  String get categoryDetailAmountLabel => 'Kwota';

  @override
  String get categoryDetailCommentLabel =>
      'Komentarz / sprzedawca (opcjonalnie)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Planowane przychody';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Planowane wydatki';

  @override
  String get categoryDetailActualIncomeTitle => 'Rzeczywiste przychody';

  @override
  String get categoryDetailActualSpendingTitle => 'Rzeczywiste wydatki';

  @override
  String get categoryDetailNoPlannedIncomes => 'Brak planowanych przychodów.';

  @override
  String get categoryDetailNoPlannedExpenses => 'Brak planowanych wydatków.';

  @override
  String get categoryDetailNoActualIncome =>
      'Nie ma jeszcze rzeczywistych przychodów.';

  @override
  String get categoryDetailNoActualSpending =>
      'Nie ma jeszcze rzeczywistych wydatków.';

  @override
  String get budgetScalePerDayLeft => 'pozostało na dzień';

  @override
  String get budgetScaleAveragedPerDay => 'średnio na dzień';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return '$amount / dzień według planu';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount / dzień';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount ponad limit';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Na podstawie $count ostatniego okresu.',
      many: 'Na podstawie $count ostatnich okresów.',
      few: 'Na podstawie $count ostatnich okresów.',
      one: 'Na podstawie $count ostatniego okresu.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'bezpiecznie na zakupy';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'zwykłe zakupy $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'typowy zakup';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'Limit $amount';
  }

  @override
  String get budgetScaleBudgetRow => 'Budżet';

  @override
  String get budgetScaleForecastRow => 'Prognoza';

  @override
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  }) {
    return 'W tempie z poprzedniego okresu: $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return '$amount ponad budżet';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return '$amount poniżej limitu';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Wydano $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'W $count ostatniego okresu drobne wydatki zajmowały do $share% budżetu.',
      many:
          'W $count ostatnich okresach drobne wydatki zajmowały do $share% budżetu.',
      few:
          'W $count ostatnich okresach drobne wydatki zajmowały do $share% budżetu.',
      one:
          'W $count ostatnim okresie drobne wydatki zajęły do $share% budżetu.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Drobne wydatki $amount · $share% limitu';
  }

  @override
  String get budgetScaleReserveUsedUp => 'Rezerwa na drobne wydatki wyczerpana';

  @override
  String budgetScaleShops({
    required String amount,
    required String trips,
    required String basket,
    required String cadence,
  }) {
    return 'Zakupy $amount = $trips × $basket · $cadence';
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
      other: 'raz na $daysString dnia',
      many: 'raz na $daysString dni',
      few: 'raz na $daysString dni',
      one: 'raz dziennie',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'Pozostało $amount';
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
      other: '$purchases wcześniejszego zakupu',
      many: '$purchases wcześniejszych zakupów',
      few: '$purchases wcześniejszych zakupów',
      one: '$purchases wcześniejszego zakupu',
    );
    return 'Pozostało $amount ≈ $count × $typical · na podstawie $_temp0';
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
      other: '$purchases wcześniejszego zakupu',
      many: '$purchases wcześniejszych zakupów',
      few: '$purchases wcześniejszych zakupów',
      one: '$purchases wcześniejszego zakupu',
    );
    return 'Pozostało $amount < 1 × $typical · na podstawie $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Oznacz jako zapłacony';

  @override
  String get plannedPaymentTitleReceived => 'Oznacz jako otrzymany';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Zaplanowano $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Zapłacona kwota';

  @override
  String get plannedPaymentAmountReceived => 'Otrzymana kwota';

  @override
  String get plannedPaymentConfirmPaid => 'Potwierdź zapłatę';

  @override
  String get plannedPaymentConfirmReceived => 'Potwierdź otrzymanie';

  @override
  String get categoryEditorBackTooltip => 'Wróć do okresu';

  @override
  String get categoryEditorTitle => 'Zarządzanie kategoriami';

  @override
  String get categoryEditorAddCategory => 'Dodaj kategorię';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skonfigurowano $count kategorii',
      many: 'Skonfigurowano $count kategorii',
      few: 'Skonfigurowano $count kategorie',
      one: 'Skonfigurowano $count kategorię',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'Nie ma jeszcze kategorii';

  @override
  String get categoryEditorEmptyHint =>
      'Naciśnij „Dodaj kategorię”, aby zacząć.';

  @override
  String get categoryEditorDeleteTitle => 'Usuń kategorię';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return 'Czy na pewno chcesz usunąć „$name”? Wszystkie planowane i zapisane wydatki w tej kategorii zostaną utracone.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return 'Czy na pewno chcesz usunąć „$name”? Wszystkie planowane i zapisane przychody w tej kategorii zostaną utracone.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Usuń';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'Usunięto kategorię „$name”';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Obowiązkowy';

  @override
  String get categoryEditorBadgeOptional => 'Opcjonalny';

  @override
  String get categoryEditorBadgeIncome => 'Przychód';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return 'limit $amount';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return 'oczekiwano $amount';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'Dzienny budżet włączony';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planowanego wydatku',
      many: '$count planowanych wydatków',
      few: '$count planowane wydatki',
      one: '$count planowany wydatek',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planowanego przychodu',
      many: '$count planowanych przychodów',
      few: '$count planowane przychody',
      one: '$count planowany przychód',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Usuń kategorię';

  @override
  String get categoryDialogTitleEdit => 'Edytuj kategorię';

  @override
  String get categoryDialogTitleNew => 'Nowa kategoria';

  @override
  String get categoryDialogNameLabel => 'Nazwa kategorii';

  @override
  String get categoryDialogNameHint => 'np. Jedzenie, Czynsz';

  @override
  String get categoryDialogDescriptionLabel => 'Opis (opcjonalnie)';

  @override
  String get categoryDialogLimitLabel => 'Limit wydatków (opcjonalnie)';

  @override
  String get categoryDialogExpectedLabel => 'Oczekiwana kwota (opcjonalnie)';

  @override
  String get categoryDialogLimitHint => 'np. 500,00';

  @override
  String get categoryDialogTypeLabel => 'Typ kategorii';

  @override
  String get categoryDialogTypeMandatory => 'Wydatek obowiązkowy';

  @override
  String get categoryDialogTypeOptional => 'Wydatek opcjonalny';

  @override
  String get categoryDialogTypeIncome => 'Przychód';

  @override
  String get categoryDialogDailyAllowance => 'Dzienny budżet';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Pokazuj pozostały budżet na dzień dla tej kategorii.';

  @override
  String get categoryDialogThresholdLabel => 'Próg dużego zakupu';

  @override
  String get categoryDialogThresholdHelper =>
      'Kwoty równe tej wartości lub wyższe liczą się jako zakupy, niższe jako drobne wydatki. Pozostaw puste, aby pominąć poradę dotyczącą zakupów.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Sugestia na podstawie historii: $amount — kwoty równe tej wartości lub wyższe liczą się jako zakupy, niższe jako drobne wydatki. Pozostaw puste, aby pominąć poradę dotyczącą zakupów.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'Zaktualizowano kategorię „$name”';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'This category was removed elsewhere, so the change was not applied';

  @override
  String categoryDialogAdded({required String name}) {
    return 'Dodano kategorię „$name”';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Utworzono okres „$name”.';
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
    return 'Przejście do okresu $name zakończone pomyślnie.';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'Zaktualizowano okres „$name”.';
  }

  @override
  String get periodDialogStartDate => 'Data rozpoczęcia:';

  @override
  String get periodDialogEditTitle => 'Edytuj okres';

  @override
  String get periodDialogNameLabel => 'Nazwa okresu';

  @override
  String get periodDialogEditPreviousEnds =>
      'Poprzedni okres zakończy się dzień przed tą datą rozpoczęcia.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'Ta zmiana przesuwa okres względem innych: $names. Okresy następują po sobie według daty rozpoczęcia, więc kolejność na pasku bocznym i bieżący okres mogą się zmienić.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '„$name”';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest i $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'Utwórz pierwszy okres';

  @override
  String get periodDialogCreateFirstNameLabel => 'Nazwa okresu (np. Luty 2026)';

  @override
  String get periodDialogCurrencyLabel => 'Waluta główna (np. EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'Data zakończenia jest obliczana automatycznie: 30 dni od rozpoczęcia lub do początku następnego okresu.';

  @override
  String get periodDialogCreateConfirm => 'Utwórz';

  @override
  String get periodDialogGenerateTitle => 'Wygeneruj następny okres';

  @override
  String get periodDialogGenerateNameLabel =>
      'Nazwa nowego okresu (np. Marzec 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'Kategorie i cykliczne planowane płatności zostaną przeniesione z okresu „$template”. Jednorazowe płatności i wydatki nie są przenoszone.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'Poprzedni okres automatycznie zakończy się dzień przed tą datą rozpoczęcia.';

  @override
  String get periodDialogGenerateConfirm => 'Wygeneruj';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': '$day. dnia miesiąca',
      'two': '$day. dnia miesiąca',
      'few': '$day. dnia miesiąca',
      'other': '$day. dnia miesiąca',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Edytuj planowany wydatek';

  @override
  String get plannedExpenseTitleNew => 'Nowy planowany wydatek';

  @override
  String get plannedExpenseDescriptionLabel => 'Opis';

  @override
  String get plannedExpenseDescriptionHint => 'np. Czynsz, Ubezpieczenie';

  @override
  String get plannedExpenseAmountLabel => 'Kwota';

  @override
  String get plannedExpenseAmountHint => 'np. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Termin płatności';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'Dzień miesiąca';

  @override
  String get plannedExpenseDueTypeExact => 'Dokładna data';

  @override
  String get plannedExpenseDayLabel => 'Dzień (1-31)';

  @override
  String get plannedExpenseDateLabel => 'Data';

  @override
  String get plannedExpenseDatePlaceholder => 'Wybierz datę';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'Zaktualizowano planowany wydatek „$description”';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Dodano planowany wydatek „$description”';
  }

  @override
  String get statsTitle => 'Statystyki';

  @override
  String get statsNoPeriods =>
      'Nie ma jeszcze okresów do pokazania na wykresie.';

  @override
  String get statsAllPeriods => 'Wszystkie okresy';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Zakres okresów';

  @override
  String get statsRangeFromTo => 'Od – do';

  @override
  String get statsRangeApply => 'Zastosuj';

  @override
  String get statsSubjectAll => 'Wszystko (wydatki i przychody)';

  @override
  String get statsGroupTotals => 'SUMY';

  @override
  String get statsGroupExpenses => 'WYDATKI';

  @override
  String get statsGroupIncome => 'PRZYCHODY';

  @override
  String get statsGroupTags => 'TAGI';

  @override
  String get statsSearchHint => 'Szukaj…';

  @override
  String get statsLineSpent => 'Wydano';

  @override
  String get statsLineEarned => 'Zarobiono';

  @override
  String get statsNoPeriodsInRange => 'Brak okresów w tym zakresie.';

  @override
  String get statsNothingRecorded =>
      'Nic nie zapisano dla wybranych pozycji w tym zakresie.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności',
      many: '$count płatności',
      few: '$count płatności',
      one: '$count płatność',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'Nic nie zapisano w tym okresie.';

  @override
  String get statsPaymentsClose => 'Zamknij';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'limit  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return 'Nie udało się nawiązać bezpiecznego połączenia z $host: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Serwer $host nie odpowiedział w ciągu $seconds s.',
      many: 'Serwer $host nie odpowiedział w ciągu $seconds s.',
      few: 'Serwer $host nie odpowiedział w ciągu $seconds s.',
      one: 'Serwer $host nie odpowiedział w ciągu $seconds s.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return 'Nie udało się połączyć z $host: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return 'Serwer $host odpowiedział kodem $status; ponowna próba później.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub poprosił aplikację FlatPlan o zwolnienie tempa; ponowna próba później.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab odrzucił token. Wymień go w ustawieniach archiwum.',
      'github': 'GitHub odrzucił token. Wymień go w ustawieniach archiwum.',
      'other': 'Serwer odrzucił token. Wymień go w ustawieniach archiwum.',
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
          'GitLab odrzucił token: $reason. Wymień go w ustawieniach archiwum.',
      'github':
          'GitHub odrzucił token: $reason. Wymień go w ustawieniach archiwum.',
      'other':
          'Serwer odrzucił token: $reason. Wymień go w ustawieniach archiwum.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return 'Certyfikat serwera $host nie jest zaufany lub się zmienił. Zaufaj mu w ustawieniach archiwum.';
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
      'gitlab': 'Nieoczekiwana odpowiedź z GitLaba: $detail',
      'github': 'Nieoczekiwana odpowiedź z GitHuba: $detail',
      'other': 'Nieoczekiwana odpowiedź serwera: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab nie zwrócił identyfikatora obiektu blob dla $path';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub przekierowuje do $location.',
      'other': 'Serwer przekierowuje do $location.',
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
          'GitHub odpowiedział kodem HTTP $status, nie podając adresu przekierowania.',
      'other':
          'Serwer odpowiedział kodem HTTP $status, nie podając adresu przekierowania.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return 'Nazwę repozytorium $repository zmieniono na $newName. Utwórz dla niego nowe archiwum.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return 'Repozytorium $repository zostało przeniesione. Utwórz dla niego nowe archiwum.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Nie znaleziono repozytorium $repository albo token nie ma do niego dostępu. Być może zmieniono jego nazwę lub je usunięto.',
      'other':
          'Nie znaleziono repozytorium $repository. Być może zmieniono jego nazwę lub je usunięto.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return '$repository nie jest już repozytorium, z którym utworzono to archiwum. Utwórz nowe archiwum.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return 'Repozytorium $repository jest zarchiwizowane na GitHubie, więc nie można do niego wypchnąć zmian.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return 'Nie znaleziono gałęzi „$branch” w repozytorium $repository.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '„$path” to plik, a nie folder.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub zwrócił tylko część zawartości folderu „$folder”, więc FlatPlan nie będzie go synchronizować.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab odrzucił wypchnięcie zmian do gałęzi „$branch”: $detail. Użyj innej gałęzi lub tokenu z rolą Maintainer.',
      'github':
          'GitHub odrzucił wypchnięcie zmian do gałęzi „$branch”: $detail. Sprawdź, czy token ma uprawnienie Contents: Read and write i czy gałąź nie jest chroniona.',
      'other':
          'Serwer odrzucił wypchnięcie zmian do gałęzi „$branch”: $detail. Sprawdź, czy token ma uprawnienie write:repository i czy gałąź nie jest chroniona.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'Zawartość serwera zmieniała się w trakcie synchronizacji; ponowna próba później.';

  @override
  String get syncProblemUnknown => 'Coś poszło nie tak.';

  @override
  String get syncStatusSyncing => 'Synchronizacja…';

  @override
  String get syncStatusOffline => 'Brak połączenia';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmiany oczekuje',
      many: '$count zmian oczekuje',
      few: '$count zmiany oczekują',
      one: '$count zmiana oczekuje',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Synchronizacja nie powiodła się';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Synchronizacja nie powiodła się: $problem';
  }

  @override
  String get syncStatusNever => 'Jeszcze nie zsynchronizowano';

  @override
  String get syncStatusSyncedNow => 'Zsynchronizowano przed chwilą';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Zsynchronizowano $minutes min temu',
      many: 'Zsynchronizowano $minutes min temu',
      few: 'Zsynchronizowano $minutes min temu',
      one: 'Zsynchronizowano $minutes min temu',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Zsynchronizowano $hours godz. temu',
      many: 'Zsynchronizowano $hours godz. temu',
      few: 'Zsynchronizowano $hours godz. temu',
      one: 'Zsynchronizowano $hours godz. temu',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Zsynchronizowano $days dnia temu',
      many: 'Zsynchronizowano $days dni temu',
      few: 'Zsynchronizowano $days dni temu',
      one: 'Zsynchronizowano $days dzień temu',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Wymaga uwagi';

  @override
  String get vaultSwitcherTooltip => 'Przełącz archiwum';

  @override
  String get vaultSwitcherManage => 'Zarządzaj archiwami…';

  @override
  String get vaultsDefaultName => 'Mój budżet';

  @override
  String get vaultsLastNotRemovable => 'Nie można usunąć ostatniego archiwum.';

  @override
  String get vaultAccessKindUnsupported =>
      'Ten typ archiwum nie jest obsługiwany w tej wersji.';

  @override
  String get vaultAccessSecretMissing =>
      'Zaloguj się ponownie do tego archiwum w jego ustawieniach.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'Nie znaleziono folderu „$path”. Wybierz go ponownie w ustawieniach archiwum.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan nie mógł otworzyć „$path”: odmowa dostępu. Wybierz folder ponownie w ustawieniach archiwum.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan nie mógł otworzyć „$path” ($detail). Wybierz folder ponownie w ustawieniach archiwum.';
  }

  @override
  String get vaultAccessOpenFailed => 'Nie udało się otworzyć tego archiwum.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'Nie udało się otworzyć tego archiwum: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'Nie udało się odczytać listy archiwów. Przeniesiono ją do $file i utworzono nową listę. Pliki okresów pozostały nietknięte.';
  }

  @override
  String get vaultBannerDismiss => 'Ukryj';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmiany czeka na synchronizację.',
      many: '$count zmian czeka na synchronizację.',
      few: '$count zmiany czekają na synchronizację.',
      one: '$count zmiana czeka na synchronizację.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Otwórz ustawienia archiwum';

  @override
  String vaultRemoveTitle({required String name}) {
    return 'Usunąć „$name”?';
  }

  @override
  String get vaultRemoveBody =>
      'FlatPlan zapomni to archiwum. Pliki nie zostaną usunięte.';

  @override
  String get vaultRemoveConfirm => 'Usuń';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return 'Nie udało się usunąć „$name”: $detail';
  }

  @override
  String get vaultRemoveAction => 'Usuń';

  @override
  String get vaultListTitle => 'Archiwa';

  @override
  String get vaultListNewVault => 'Nowe archiwum';

  @override
  String get vaultListCurrent => 'Bieżące';

  @override
  String get vaultListNeedsAttention => 'Wymaga uwagi';

  @override
  String get vaultListSyncNow => 'Synchronizuj teraz';

  @override
  String get vaultListEdit => 'Edytuj';

  @override
  String get vaultKindLocal => 'Folder lokalny';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'Nieobsługiwany typ ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'Token wygasł $date';
  }

  @override
  String get vaultKindTokenExpiresToday => 'Token wygasa dziś';

  @override
  String get vaultKindTokenExpiresTomorrow => 'Token wygasa jutro';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Token wygasa za $days dnia',
      many: 'Token wygasa za $days dni',
      few: 'Token wygasa za $days dni',
      one: 'Token wygasa za $days dzień',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'Token wygasa $date';
  }

  @override
  String get vaultFormTitleNew => 'Nowe archiwum';

  @override
  String get vaultFormTitleEdit => 'Edytuj archiwum';

  @override
  String get vaultFormMissing => 'To archiwum już nie istnieje.';

  @override
  String get vaultFormUnsupported =>
      'Ten typ archiwum nie jest obsługiwany w tej wersji. Zaktualizuj FlatPlan, aby je otworzyć.';

  @override
  String get vaultFormSelectFolder => 'Wybierz folder archiwum';

  @override
  String get vaultFormFolderDefault =>
      'Przechowywane w aplikacji, dopóki nie wybierzesz folderu.';

  @override
  String get vaultFormChooseFolder => 'Wybierz folder…';

  @override
  String get vaultFormStoredOnDevice =>
      'To archiwum jest przechowywane w aplikacji na tym urządzeniu.';

  @override
  String get connectAddressMissing => 'Najpierw wpisz adres serwera.';

  @override
  String get connectTokenMissing => 'Najpierw wpisz token dostępu.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab odrzucił ten token. Sprawdź go i spróbuj ponownie.',
      'github': 'GitHub odrzucił ten token. Sprawdź go i spróbuj ponownie.',
      'other': 'Serwer odrzucił ten token. Sprawdź go i spróbuj ponownie.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'Możesz czytać to repozytorium, ale nie możesz wypychać do niego zmian.';

  @override
  String get connectRepositoryArchived =>
      'To repozytorium jest zarchiwizowane, więc nie można do niego wypchnąć zmian.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Ten token może czytać, ale nie zapisywać. Utwórz token z uprawnieniem Contents: Read and write.',
      'other':
          'Ten token może czytać, ale nie zapisywać. Utwórz token z uprawnieniem Repository: Read and Write.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'Ten token typu classic nie ma dostępu do prywatnych repozytoriów. Utwórz token typu fine-grained za pomocą przycisku poniżej.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'Ten token typu legacy wymaga zakresu „api”. Utwórz nowy token z tym zakresem albo token typu fine-grained z uprawnieniami wymienionymi poniżej.';

  @override
  String connectNoGiteaApi({required String address}) {
    return 'Pod adresem $address nie znaleziono API Gitea ani Forgejo. Sprawdź adres.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'Serwer przekierowuje do $server. Użyj tego adresu.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'Ten serwer działa w wersji $version; FlatPlan wymaga Gitea lub Forgejo w wersji 1.$minimumMinor lub nowszej.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return 'Serwer $host odpowiedział kodem $status. Spróbuj ponownie za chwilę.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub poprosił aplikację FlatPlan o zwolnienie tempa. Spróbuj ponownie za chwilę.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Nieoczekiwany błąd: $detail';
  }

  @override
  String get connectFolderChecking => 'Sprawdzanie folderu…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Znaleziono $count pliku okresu',
      many: 'Znaleziono $count plików okresów',
      few: 'Znaleziono $count pliki okresów',
      one: 'Znaleziono $count plik okresu',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'Nie ma tu jeszcze plików okresów, zostaną utworzone przy pierwszej synchronizacji';

  @override
  String get connectFolderMissing =>
      'Nie znaleziono folderu, zostanie utworzony przy pierwszej synchronizacji';

  @override
  String get connectFolderNewRepository =>
      'Nowe repozytorium, gałąź zostanie utworzona przy pierwszej synchronizacji';

  @override
  String get connectFolderUnreadable => 'Nie udało się odczytać folderu';

  @override
  String get connectListHintPublicRepository =>
      'Repozytorium publiczne? Wklej owner/repo.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'Ten token nie ma żadnych prywatnych repozytoriów. Wybierz jedno w sekcji Repository access podczas tworzenia tokenu albo wklej owner/repo.';

  @override
  String get remoteFormConnect => 'Połącz';

  @override
  String get remoteFormTokenStored => 'Token zapisany';

  @override
  String get remoteFormReplaceToken => 'Wymień token';

  @override
  String get remoteFormConnected => 'Połączono';

  @override
  String get remoteFormTokenVerified => 'Token zweryfikowany';

  @override
  String get remoteFormHttpAllowed =>
      'Adres http:// jest dozwolony dla serwerów wewnętrznych.';

  @override
  String get remoteFormTokenHelpTitle => 'Jak utworzyć token';

  @override
  String get remoteFormStepToken => 'Token';

  @override
  String get remoteFormStepRepository => 'Repozytorium';

  @override
  String get remoteFormStepLocation => 'Lokalizacja';

  @override
  String get remoteFormLocation => 'Lokalizacja';

  @override
  String get remoteFormChangeLocationHint =>
      'Aby użyć innego repozytorium lub folderu, utwórz nowe archiwum.';

  @override
  String get remoteFormTrustedCertificate => 'Zaufany certyfikat';

  @override
  String get remoteFormTrustAgain => 'Zaufaj ponownie';

  @override
  String get remoteFormBranch => 'Gałąź';

  @override
  String get remoteFormBranchWillBeCreated =>
      'Zostanie utworzona przy pierwszej synchronizacji';

  @override
  String get remoteFormRepository => 'Repozytorium';

  @override
  String get remoteFormFolder => 'Folder';

  @override
  String get remoteFormFolderHelper =>
      'Puste pole oznacza główny folder repozytorium.';

  @override
  String get vaultFormName => 'Nazwa';

  @override
  String get vaultFormNameRequired => 'Nadaj archiwum nazwę.';

  @override
  String get vaultFormCreateVault => 'Utwórz archiwum';

  @override
  String get remoteFormBack => 'Wstecz';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'Nie udało się zapisać archiwum: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'Nie udało się odczytać zapisanego tokenu: $detail';
  }

  @override
  String get remoteFormTrustTitle => 'Zaufać temu certyfikatowi?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return 'Serwer $host przedstawił certyfikat, któremu twój system nie ufa.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Podmiot: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Akceptowany będzie tylko dokładnie ten certyfikat. Zanim mu zaufasz, porównaj odcisk palca z tym na twoim serwerze.';

  @override
  String get remoteFormTrustConfirm => 'Zaufaj';

  @override
  String get gitlabFormSelfHosted => 'Instancja na własnym serwerze';

  @override
  String get gitlabFormInstanceUrl => 'Adres URL instancji';

  @override
  String get gitlabFormProject => 'Projekt';

  @override
  String get gitlabFormProjectHint =>
      'Wpisz, aby wyszukać, lub wklej group/repo';

  @override
  String get gitlabFormAvatarsForbidden =>
      'Do wyświetlania logo projektów token potrzebuje uprawnienia Avatar: Read; zamiast nich pokazywane są inicjały.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (zalecany)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. W sekcji „Group and project access” wybierz repozytorium archiwum, a następnie nadaj Project: Read, Branch: Read, Repository: Read i Commit: Create; dodaj Avatar: Read, aby widzieć logo projektów. Na karcie User nadaj Project: Read. Dostępne we wszystkich planach od wersji GitLab 19.2.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Zakres „api”. Wymagany w instancjach starszych niż GitLab 18.10. Administratorzy mogą zablokować tokeny typu legacy po ustalonej przez siebie dacie; GitLab podaje wtedy w odpowiedzi uprawnienia fine-grained, których należy użyć zamiast nich.';

  @override
  String get giteaFormServerUrl => 'Adres URL serwera';

  @override
  String get giteaFormToken => 'Token dostępu';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'Połączono z $server';
  }

  @override
  String get giteaFormRepositoryHint =>
      'Wpisz, aby wyszukać, lub wklej owner/repo';

  @override
  String get giteaFormPublicRepositoryHint =>
      'Repozytorium publiczne? Wpisz jego nazwę lub wklej owner/repo.';

  @override
  String get giteaFormTokenHelp =>
      'W User settings → Applications wygeneruj nowy token. Nadaj mu nazwę, ustaw „Repository and organization access” na „All” (lub, jeśli serwer na to pozwala, na repozytoria, których potrzebuje archiwum) i ustaw uprawnienie „repository” na odczyt i zapis. Nic więcej nie jest potrzebne. Token jest pokazywany tylko raz; skopiuj go przed opuszczeniem strony.';

  @override
  String get githubFormCreateToken => 'Utwórz token na GitHubie';

  @override
  String get githubFormConnected => 'Połączono z GitHubem';

  @override
  String get githubFormRepositoryHint => 'Filtruj lub wklej owner/repo';

  @override
  String get githubFormTokenHelpTitle => 'Czego potrzebuje token';

  @override
  String get githubFormTokenHelp =>
      'W sekcji „Repository access” wybierz „Only select repositories” i wskaż repozytorium z budżetem. „Contents: Read and write” jest już ustawione. Możesz zmienić termin ważności, aż do „No expiration”. Naciśnij „Generate token” i wklej token tutaj: GitHub pokazuje go tylko raz.';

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
