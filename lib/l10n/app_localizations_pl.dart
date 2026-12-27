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
  String get dashboardCheckAgain => 'Sprawdź ponownie';

  @override
  String get dashboardEmptyFolderHint =>
      'Jeśli folder opróżniono celowo, FlatPlan może zacząć w nim od nowa.';

  @override
  String get dashboardUseEmptyFolder => 'Użyj tego folderu w obecnym stanie';

  @override
  String get commonPlannedExceedsLimit =>
      'Planowane wydatki przekraczają limit';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'Planowane przychody przekraczają oczekiwaną kwotę';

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
  String get categoryTilePlannedIncomeReceived =>
      'Planowany przychód: otrzymany';

  @override
  String get categoryTilePlannedIncomePending =>
      'Planowany przychód: oczekujący';

  @override
  String get categoryTilePlannedIncomeOverdue =>
      'Planowany przychód: po terminie';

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
      other: 'W archiwum jest $count kopii plików okresów',
      many: 'W archiwum jest $count kopii plików okresów',
      few: 'W archiwum są $count kopie plików okresów',
      one: 'W archiwum jest $count kopia pliku okresu',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'Pokaż kopie';

  @override
  String get periodCopyListHintLocal =>
      'Każdy z tych plików zawiera drugą wersję okresu: utworzył go program do synchronizacji albo zrobił to FlatPlan, gdy okres zmieniono w dwóch miejscach naraz. FlatPlan pokazuje okres z jego głównego pliku i nigdy nie usuwa kopii. Porównaj każdą kopię z okresem, wpisz w aplikacji FlatPlan wszystko, czego brakuje, a potem usuń kopię z folderu archiwum.';

  @override
  String get periodCopyListHintRemote =>
      'Każdy z tych plików zawiera drugą wersję okresu: FlatPlan utworzył go, gdy okres zmieniono w dwóch miejscach naraz. FlatPlan pokazuje okres z jego głównego pliku i nigdy nie usuwa kopii. Porównaj każdą kopię z okresem, wpisz w aplikacji FlatPlan wszystko, czego brakuje, a potem usuń kopię z folderu archiwum na serwerze: FlatPlan usunie ją z tego urządzenia przy następnej synchronizacji.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Kopia okresu „$period”, ostatnia zmiana: $copyChanged · FlatPlan pokazuje $mainFile, ostatnia zmiana: $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Zawiera te same dane co okres: możesz usunąć tę kopię.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'Zmiany w okresie „$period” nie są jeszcze zapisane: $reason. FlatPlan przechowuje te zmiany i zapisze je, gdy będzie to możliwe.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'nie można znaleźć folderu archiwum „$path”';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'w folderze archiwum „$path” nie ma już plików okresów';
  }

  @override
  String get periodSaveReasonVaultUnavailable => 'nie można otworzyć archiwum';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return 'Okres „$period” zmieniono też gdzie indziej. Twoja wersja jest zapisana; druga została zachowana w pliku $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return 'Okres „$period” zmieniono gdzie indziej później niż tutaj i pokazywana jest tamta wersja. Twoja zmiana została zachowana w pliku $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return 'Nie udało się odczytać pliku $mainFile albo plik ciągle się zmieniał, więc twoją zmianę w okresie „$period” zapisano zamiast tego w pliku $file.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Nie udało się jeszcze zapisać zmian w okresie „$period”: $reason. FlatPlan przechowuje te zmiany i spróbuje ponownie.';
  }

  @override
  String get periodSaveNotResponding =>
      'Folder archiwum nie odpowiada. FlatPlan przechowuje twoje zmiany i zapisze je, gdy folder odpowie.';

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
  String get categoryDetailRemovePlannedIncomeTitle =>
      'Usunąć planowany przychód?';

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
  String get categoryDetailIncomeCommentLabel =>
      'Komentarz / źródło (opcjonalnie)';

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
      'Tę kategorię usunięto gdzie indziej, więc zmiana nie została zastosowana';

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
    return 'Nie utworzono okresu „$name”: $reason';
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
  String get plannedIncomeTitleEdit => 'Edytuj planowany przychód';

  @override
  String get plannedExpenseTitleNew => 'Nowy planowany wydatek';

  @override
  String get plannedIncomeTitleNew => 'Nowy planowany przychód';

  @override
  String get plannedExpenseDescriptionLabel => 'Opis';

  @override
  String get plannedExpenseDescriptionHint => 'np. Czynsz, Ubezpieczenie';

  @override
  String get plannedIncomeDescriptionHint => 'np. Pensja, Premia';

  @override
  String get plannedExpenseAmountLabel => 'Kwota';

  @override
  String get plannedExpenseAmountHint => 'np. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Termin płatności';

  @override
  String get plannedIncomeDueDateTitle => 'Oczekiwana data';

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
  String plannedIncomeUpdated({required String description}) {
    return 'Zaktualizowano planowany przychód „$description”';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'Ten planowany wydatek usunięto gdzie indziej, więc zmiana nie została zastosowana';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'Ten planowany przychód usunięto gdzie indziej, więc zmiana nie została zastosowana';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Dodano planowany wydatek „$description”';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'Dodano planowany przychód „$description”';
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
  String statsChartTooltipExpected({required String amount}) {
    return 'oczekiwano  $amount';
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
    return 'W folderze archiwum „$path” nie ma już plików okresów. Jeśli folder znajduje się na dysku lub udziale sieciowym, podłącz ten dysk lub udział ponownie.';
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
    return 'Serwer S3 nie zna klucza dostępu $accessKeyId. Wymień go w ustawieniach archiwum.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'Serwer S3 nie zaakceptował podpisu klucza dostępu $accessKeyId: tajny klucz jest błędny albo serwer proxy zmienia żądania. Sprawdź klucz w ustawieniach archiwum.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'Klucz dostępu nie ma uprawnienia do wyświetlania listy plików w $location. Nadaj mu to uprawnienie lub sprawdź klucz w ustawieniach archiwum.',
      'read':
          'Klucz dostępu nie ma uprawnienia do odczytu $location. Nadaj mu to uprawnienie lub sprawdź klucz w ustawieniach archiwum.',
      'write':
          'Klucz dostępu nie ma uprawnienia do zapisu w $location. Nadaj mu to uprawnienie lub sprawdź klucz w ustawieniach archiwum.',
      'other':
          'Klucz dostępu nie ma uprawnienia do usuwania $location. Nadaj mu to uprawnienie lub sprawdź klucz w ustawieniach archiwum.',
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
          'Klucz dostępu nie ma uprawnienia do wyświetlania listy plików w $location ($detail). Nadaj mu to uprawnienie lub sprawdź klucz w ustawieniach archiwum.',
      'read':
          'Klucz dostępu nie ma uprawnienia do odczytu $location ($detail). Nadaj mu to uprawnienie lub sprawdź klucz w ustawieniach archiwum.',
      'write':
          'Klucz dostępu nie ma uprawnienia do zapisu w $location ($detail). Nadaj mu to uprawnienie lub sprawdź klucz w ustawieniach archiwum.',
      'other':
          'Klucz dostępu nie ma uprawnienia do usuwania $location ($detail). Nadaj mu to uprawnienie lub sprawdź klucz w ustawieniach archiwum.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'Nie znaleziono bucketu $bucket. Być może go usunięto albo klucz dostępu go nie widzi.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Bucket $bucket znajduje się w regionie $region. Utwórz nowe archiwum z tym regionem i jego punktem końcowym.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'Serwer przekierowuje żądania do bucketu $bucket pod inny adres. Sprawdź punkt końcowy i region, a potem utwórz nowe archiwum z prawidłowymi danymi.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return 'Serwer $host odrzucił żądanie, ponieważ zegar tego urządzenia jest źle ustawiony. Popraw datę i godzinę, a potem zsynchronizuj ponownie.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'Serwer zwrócił tylko część zawartości $location, więc FlatPlan nie będzie synchronizować tego folderu. Sprawdź serwer lub użyj folderu z mniejszą liczbą plików.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'W $location nie ma już pliku znacznika .flatplan-vault: folder opróżniono lub zastąpiono, reguła cyklu życia usunęła jego pliki albo klucz prowadzi teraz do innego bucketu. FlatPlan nie będzie synchronizować tego folderu, więc z tego urządzenia nic nie zostanie usunięte. Wyłącz każdą regułę cyklu życia, która usuwa pliki z tego folderu, a potem utwórz dla niego nowe archiwum.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return '$location należy teraz do innego archiwum: zmienił się tam plik znacznika .flatplan-vault. FlatPlan nie będzie synchronizować tego folderu. Utwórz dla niego nowe archiwum.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return '$location ma $megabytes MB, więcej niż jakikolwiek plik zapisywany przez FlatPlan. Przenieś ten plik poza folder archiwum.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return '$location nie jest plikiem tekstowym, więc nie może być plikiem budżetu. Przenieś ten plik poza folder archiwum.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'Zamiast listy plików folderu serwer zwrócił $value. Sprawdź punkt końcowy i adresowanie.',
      'otherBucket':
          'Serwer podał listę plików z bucketu $value, a nie z bucketu tego archiwum. Sprawdź punkt końcowy i adresowanie.',
      'otherPrefix':
          'Serwer podał listę plików z innego folderu ($value) niż ten, o który poproszono.',
      'noTruncationFlag':
          'Lista plików z serwera nie zawiera informacji, czy ma dalszy ciąg.',
      'entryIncomplete':
          'Na liście plików z serwera jest plik bez nazwy, wersji lub rozmiaru.',
      'subfolderIncomplete':
          'Na liście plików z serwera jest podfolder bez nazwy.',
      'keyOutsideFolder':
          'Na liście plików z serwera jest pozycja spoza folderu: $value.',
      'probeObjectExists':
          'Serwer twierdzi, że plik testowy o nowej, losowej nazwie już istnieje, więc nie można ufać, że odmówi nadpisania istniejącego pliku.',
      'other': 'Nie można odczytać odpowiedzi serwera.',
    });
    return '$_temp0 FlatPlan nie synchronizuje na podstawie odpowiedzi, której nie może ufać.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Najpierw wpisz punkt końcowy.',
      'region': 'Najpierw wpisz region.',
      'bucket': 'Najpierw wpisz nazwę bucketu.',
      'accessKeyId': 'Najpierw wpisz ID klucza dostępu.',
      'secretAccessKey': 'Najpierw wpisz tajny klucz dostępu.',
      'other': 'Najpierw wypełnij wszystkie pola.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Wpisz punkt końcowy w postaci https://host lub https://host:port i nic więcej po nim.',
      'region':
          'Region składa się tylko z liter, cyfr, kropek, łączników i podkreśleń, np. eu-west-3.',
      'bucket':
          'Nazwa bucketu składa się tylko z liter, cyfr, kropek, łączników i podkreśleń, a samo . lub .. nie może być nazwą.',
      'folder': 'Nazwy . ani .. nie może mieć żaden folder w ścieżce.',
      'accessKeyId': 'ID klucza dostępu nie zawiera spacji ani ukośników.',
      'other': 'Sprawdź to pole.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'Opcja „Bucket w nazwie hosta” umieszcza nazwę bucketu przed nazwą hosta serwera, a to niemożliwe w przypadku adresu IP lub localhost. Wybierz „Bucket w ścieżce”.',
      'capitals':
          'Opcja „Bucket w nazwie hosta” umieszcza nazwę bucketu w nazwie hosta, która nie może zawierać wielkich liter ani podkreśleń. Wybierz „Bucket w ścieżce”.',
      'other':
          'Gdy nazwa bucketu zawiera kropki, opcja „Bucket w nazwie hosta” nie pasuje do certyfikatu HTTPS serwera. Wybierz „Bucket w ścieżce”.',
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
          'Serwer nie zna ID klucza dostępu $accessKeyId. Sprawdź je i spróbuj ponownie.',
      'other':
          'Serwer nie zaakceptował podpisu: tajny klucz dostępu nie pasuje do $accessKeyId albo serwer proxy zmienia żądania. Sprawdź klucz i spróbuj ponownie.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'Nie udało się nawiązać bezpiecznego połączenia z $host ($detail). Jeśli serwer nie używa HTTPS, wpisz punkt końcowy z http:// na początku.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'Ten klucz może odczytywać folder, ale nie może w nim zapisywać. Nadaj mu uprawnienie do zapisywania i usuwania obiektów w folderze lub użyj innego klucza.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'Ten klucz może odczytywać folder, ale nie może w nim zapisywać ($detail). Nadaj mu uprawnienie do zapisywania i usuwania obiektów w folderze lub użyj innego klucza.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'Ten klucz może zapisywać w folderze, ale nie może z niego usuwać, a FlatPlan potrzebuje obu tych uprawnień. Po teście w folderze pozostał plik, którego nazwa zaczyna się od .flatplan-probe; FlatPlan go ignoruje i możesz go usunąć.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'Ten klucz może zapisywać w folderze, ale nie może z niego usuwać ($detail), a FlatPlan potrzebuje obu tych uprawnień. Po teście w folderze pozostał plik, którego nazwa zaczyna się od .flatplan-probe; FlatPlan go ignoruje i możesz go usunąć.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'W tym folderze jest plik .flatplan-vault, którego nie zapisał FlatPlan (zaczyna się od „$detail”). Użyj innego folderu.';
  }

  @override
  String get connectS3OtherVault =>
      'Ten klucz prowadzi do innego folderu niż folder archiwum: brakuje tam pliku .flatplan-vault albo należy on do innego archiwum. Użyj klucza do bucketu tego archiwum.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Bucket $bucket znajduje się w regionie $region. Wpisz ten region, a także jego punkt końcowy, jeśli dostawca ma osobny dla każdego regionu.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'Serwer przekierowuje żądania do bucketu $bucket pod inny adres. Sprawdź punkt końcowy i region.';
  }

  @override
  String get vaultKindS3 => 'Magazyn danych zgodny z S3';

  @override
  String get s3FormEndpoint => 'Punkt końcowy';

  @override
  String get s3FormRegion => 'Region';

  @override
  String get s3FormAddressing => 'Adresowanie';

  @override
  String get s3FormAddressingPath => 'Bucket w ścieżce (punkt końcowy/bucket)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Bucket w nazwie hosta (bucket.punkt końcowy)';

  @override
  String get s3FormBucket => 'Bucket';

  @override
  String get s3FormFolderHelper => 'Puste pole oznacza cały bucket.';

  @override
  String get s3FormAccessKeyId => 'ID klucza dostępu';

  @override
  String get s3FormSecretAccessKey => 'Tajny klucz dostępu';

  @override
  String get s3FormHelpTitle => 'Gdzie znaleźć te dane';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: punkt końcowy regionu, w którym jest bucket, np. https://s3.eu-central-1.amazonaws.com. Użyj klucza dostępu użytkownika IAM, którego polityka uprawnień zezwala na s3:ListBucket dla bucketu w zakresie prefiksu folderu oraz na s3:GetObject, s3:PutObject i s3:DeleteObject dla obiektów w folderze. Nic więcej nie jest potrzebne.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: punkt końcowy to https://<ID konta>.r2.cloudflarestorage.com, a region to auto. Utwórz token API R2 z uprawnieniem Object Read & Write, ograniczony do tego bucketu.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: punkt końcowy to https://s3.<region>.backblazeb2.com, tak jak podano na stronie bucketu. Utwórz klucz aplikacji ograniczony do tego bucketu. B2 przechowuje każdą nadpisaną wersję pliku, dopóki nie usunie jej reguła cyklu życia.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO i inne własne serwery: zwykle „Bucket w ścieżce” oraz region ustawiony na serwerze.';

  @override
  String get s3FormHelpLifecycle =>
      'Nigdy nie pozwalaj, aby reguła cyklu życia usuwała pliki z tego folderu: usunęłaby pliki budżetu na każdym urządzeniu, a FlatPlan zauważy to dopiero, gdy zniknie plik znacznika .flatplan-vault.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'W folderze jest też $count innego pliku, który również będzie synchronizowany.',
      many:
          'W folderze jest też $count innych plików, które również będą synchronizowane.',
      few:
          'W folderze są też $count inne pliki, które również będą synchronizowane.',
      one:
          'W folderze jest też $count inny plik, który również będzie synchronizowany.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'Ten serwer nie wykrywa zmian wprowadzanych w tej samej chwili. Unikaj edytowania tego samego okresu na dwóch urządzeniach naraz.';

  @override
  String get s3FormKeyStored => 'Klucz zapisany';

  @override
  String get s3FormReplaceKey => 'Wymień klucz';

  @override
  String get s3FormChangeLocationHint =>
      'Aby użyć innego bucketu lub folderu, utwórz nowe archiwum.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'bucket w ścieżce',
      'other': 'bucket w nazwie hosta',
    });
    return 'Region $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Nie udało się odczytać zapisanego klucza: $detail';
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
      'Serwer odrzucił nazwę użytkownika lub hasło aplikacji. Wymień je w ustawieniach archiwum.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'Folderu $folder nie ma na serwerze. Jeśli znajduje się na dysku, który nie jest zamontowany, zamontuj ten dysk.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'W folderze nie ma już pliku znacznika $marker tego archiwum. Jeśli folder znajduje się na dysku, który nie jest zamontowany, zamontuj ten dysk. W przeciwnym razie otwórz ustawienia archiwum i sprawdź folder; nie usuwaj archiwum, bo zawiera ono zmiany, które nie zostały jeszcze zsynchronizowane.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'Serwer nie podał wersji (ETag) pliku $name, więc FlatPlan nie może go bezpiecznie synchronizować.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          '$name nie jest plikiem tekstowym. Przenieś ten plik poza folder archiwum.',
      'tooLarge':
          '$name ma więcej niż 4 MB. Przenieś ten plik poza folder archiwum.',
      'other':
          'FlatPlan nie może przechowywać pliku o nazwie $name. Zmień jego nazwę na serwerze.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'Serwer odmówił zmiany plików w tym folderze (HTTP $status). Sprawdź, czy konto może w nim zapisywać.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'Na serwerze nie ma już miejsca dla tego folderu.';

  @override
  String get connectWebDavAddressMissing => 'Najpierw wpisz adres folderu.';

  @override
  String get connectWebDavUserMissing => 'Wpisz nazwę użytkownika.';

  @override
  String get connectWebDavPasswordMissing => 'Wpisz hasło aplikacji.';

  @override
  String get connectWebDavAddressInvalid =>
      'To nie jest adres folderu. Zacznij go od https:// i nazwy serwera.';

  @override
  String get connectWebDavCredentialsRejected =>
      'Serwer odrzucił tę nazwę użytkownika lub to hasło aplikacji. Sprawdź je i spróbuj ponownie.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'Pod adresem $address nie odpowiada żaden folder WebDAV. Sprawdź adres.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'Ten adres przekierowuje do $location.';
  }

  @override
  String get connectWebDavUseAddress => 'Użyj tego adresu';

  @override
  String get connectWebDavReadOnly =>
      'To konto może odczytywać folder, ale nie może zmieniać w nim plików.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'Serwer nadpisuje plik, który już istnieje. FlatPlan nie może bezpiecznie synchronizować danych z tym serwerem.',
      'ignoresIfMatch':
          'Przy zmianie pliku serwer ignoruje wersje plików. FlatPlan nie może bezpiecznie synchronizować danych z tym serwerem.',
      'hidesDotFiles':
          'Serwer nie pokazuje na liście plików, których nazwy zaczynają się od kropki. FlatPlan nie może bezpiecznie synchronizować danych z tym serwerem.',
      'noVersions':
          'Serwer nie podaje wersji plików (ETags). FlatPlan nie może bezpiecznie synchronizować danych z tym serwerem.',
      'weakVersions':
          'Serwer podaje tylko niepewne wersje plików, często dlatego, że jego zegar się spóźnia. FlatPlan nie może bezpiecznie synchronizować danych z tym serwerem.',
      'tagsDiffer':
          'Serwer podaje różne wersje dla tego samego pliku. FlatPlan nie może bezpiecznie synchronizować danych z tym serwerem.',
      'other':
          'Serwer odrzuca zmiany w pliku, mimo że podana wersja jest aktualna. FlatPlan nie może bezpiecznie synchronizować danych z tym serwerem.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'Folder $parent też nie istnieje. Sprawdź adres.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'W tym folderze nie ma pliku znacznika tego archiwum. Użyj konta, za pomocą którego utworzono archiwum.';

  @override
  String get webDavFormAddress => 'Adres folderu';

  @override
  String get webDavFormAddressHelpTitle => 'Gdzie znaleźć adres';

  @override
  String get webDavFormAddressHelp =>
      'W Nextcloud otwórz „Files” i wybierz „Files settings” w lewym dolnym rogu. Skopiuj „WebDAV URL” i dopisz na końcu nazwę folderu, np. …/remote.php/dav/files/alice/Budget. Na innych serwerach użyj pełnego adresu WebDAV folderu.';

  @override
  String get webDavFormUserName => 'Nazwa użytkownika';

  @override
  String get webDavFormPassword => 'Hasło aplikacji';

  @override
  String get webDavFormPasswordHelpTitle => 'Jak utworzyć hasło aplikacji';

  @override
  String get webDavFormPasswordHelp =>
      'W Nextcloud otwórz „Personal settings”, a potem „Security”. W sekcji „Devices & sessions” wpisz nazwę aplikacji i wybierz „Create new app password”; użyj loginu i hasła, które się pojawią. Na innych serwerach użyj swojego hasła lub hasła aplikacji, jeśli serwer je oferuje.';

  @override
  String get webDavFormStepSignIn => 'Logowanie';

  @override
  String get webDavFormStepVault => 'Archiwum';

  @override
  String get webDavFormSignedIn => 'zalogowano';

  @override
  String webDavFolderPeriodFiles({required int count}) {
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
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count innego pliku .yaml lub .md, który również będzie synchronizowany',
      many:
          '$count innych plików .yaml lub .md, które również będą synchronizowane',
      few:
          '$count inne pliki .yaml lub .md, które również będą synchronizowane',
      one:
          '$count inny plik .yaml lub .md, który również będzie synchronizowany',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'Ten folder jest pusty.';

  @override
  String get webDavFolderMissing => 'Ten folder jeszcze nie istnieje.';

  @override
  String get webDavFormCreateFolder => 'Utwórz folder';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan nie mógł usunąć swoich plików testowych $names. Możesz je usunąć.',
      many:
          'FlatPlan nie mógł usunąć swoich plików testowych $names. Możesz je usunąć.',
      few:
          'FlatPlan nie mógł usunąć swoich plików testowych $names. Możesz je usunąć.',
      one:
          'FlatPlan nie mógł usunąć swojego pliku testowego $names. Możesz go usunąć.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'Hasło aplikacji jest zapisane.';

  @override
  String get webDavFormReplacePassword => 'Wymień hasło';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'Nie udało się odczytać zapisanego hasła: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'Aby użyć innego folderu, utwórz nowe archiwum.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'Serwer wciąż podaje niepewną wersję pliku $name, często dlatego, że zegar serwera się spóźnia. FlatPlan spróbuje ponownie później.';
  }

  @override
  String get webDavFormCheckFolder => 'Sprawdź folder';

  @override
  String get webDavFormMarkerFound =>
      'W folderze jest plik znacznika tego archiwum.';

  @override
  String get webDavFormMarkerMissing =>
      'W folderze nie ma pliku znacznika tego archiwum.';

  @override
  String get webDavFormUseFolder => 'Użyj tego folderu dla tego archiwum';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan porówna każdy plik tego archiwum z tym folderem: pliki, które są tylko po jednej stronie, zostaną skopiowane na drugą, a tam, gdzie obie strony się różnią, zostaną zachowane obie wersje.';

  @override
  String get webDavFormFolderTaken =>
      'Po zapisaniu ten folder znów będzie folderem archiwum.';
}
