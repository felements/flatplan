// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get languageName => 'Italiano';

  @override
  String get shellNavToday => 'Oggi';

  @override
  String get shellNavStats => 'Statistiche';

  @override
  String get shellNextPeriod => 'Prossimo periodo';

  @override
  String get shellNavSettings => 'Impostazioni';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsVaultTitle => 'Archivio';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Errore durante l\'apertura dell\'archivio: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return 'Archivio: $kind';
  }

  @override
  String get settingsVaultHint =>
      'Un archivio è una cartella di file di periodo. Cambia o gestisci gli archivi dalla parte inferiore della barra laterale.';

  @override
  String get settingsManageVaults => 'Gestisci archivi';

  @override
  String get settingsLanguageTitle => 'Lingua';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'Sistema ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan segue la lingua del sistema, a meno che tu non ne scelga una qui.';

  @override
  String get settingsAiTitle => 'Dati per le analisi con IA';

  @override
  String get settingsAiStatsToggle =>
      'Genera le statistiche del periodo corrente';

  @override
  String get settingsAiStatsHint =>
      'A ogni modifica scrive un\'istantanea current_stats.md accanto ai tuoi file di periodo, pronta per le analisi della spesa con IA. Disattivandola, il file viene rimosso.';

  @override
  String get settingsTrackingTitle => 'Monitoraggio attivo';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Periodo corrente: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Valuta principale: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Totale categorie: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'Nessun periodo attivo trovato.';

  @override
  String get settingsNoPeriodHint =>
      'Per iniziare il monitoraggio devi generare o caricare un modello di periodo.';

  @override
  String get settingsAboutTitle => 'Informazioni';

  @override
  String get settingsAboutDescription =>
      'FlatPlan è un\'applicazione per il budget che funziona prima di tutto in locale.';

  @override
  String settingsVersion({required String version}) {
    return 'Versione: $version';
  }

  @override
  String get settingsLicenses => 'Licenze open source';

  @override
  String get dashboardGreetingMorning => 'Buongiorno';

  @override
  String get dashboardGreetingAfternoon => 'Buon pomeriggio';

  @override
  String get dashboardGreetingEvening => 'Buonasera';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Ultima modifica: $date';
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
      other: '$count giorni rimanenti',
      one: '$count giorno rimanente',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '$count giorno',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Azioni del periodo';

  @override
  String get dashboardEditPeriod => 'Modifica periodo';

  @override
  String get dashboardManageCategories => 'Gestisci categorie';

  @override
  String get dashboardBudgetTitle => 'Budget totale (previsto)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return 'su $amount';
  }

  @override
  String get dashboardBudgetTooltip =>
      'Il totale delle tue spese pianificate rispetto alle tue entrate pianificate. I colori indicano il margine di sicurezza del budget previsto.';

  @override
  String get dashboardSpentTitle => 'Totale speso (effettivo)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return 'rispetto a $amount di entrate';
  }

  @override
  String get dashboardSpentTooltip =>
      'La tua spesa effettiva totale finora rispetto alle entrate effettivamente ricevute. I colori indicano il margine di sicurezza attuale della spesa.';

  @override
  String get dashboardOverBudgetTitle => 'Sforamento';

  @override
  String get dashboardOverBudgetNone => 'tutte le categorie entro il limite';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$over su $total categorie oltre il limite',
      one: '$over su $total categoria oltre il limite',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'Di quanto hai superato il previsto: la somma di quanto ogni categoria ha speso oltre il proprio limite. Le categorie ancora sotto il limite non lo compensano, quindi è il denaro che hai dovuto trovare oltre il previsto.';

  @override
  String get dashboardFreeMoneyTitle => 'Disponibile';

  @override
  String get dashboardFreeMoneySubtitle => 'entrate effettive – spese previste';

  @override
  String get dashboardFreeMoneyTooltip =>
      'Il saldo libero realmente a tua disposizione in questo momento. Si calcola come le entrate effettivamente ricevute meno il totale delle spese pianificate richieste dal periodo.';

  @override
  String get dashboardSectionMandatory => 'Spese obbligatorie';

  @override
  String get dashboardSectionOptional => 'Spese facoltative';

  @override
  String get dashboardSectionIncomes => 'Entrate';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'circa un acquisto ogni $days giorni',
      one: 'circa un acquisto al giorno',
    );
    return 'di solito $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'in media $rate/giorno — verso $overshoot di sforamento';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'in media $rate/giorno — entro il budget';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'in media $average/giorno su $planned/giorno previsti';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'in media $average/giorno';
  }

  @override
  String get dashboardSyncAttention =>
      'La sincronizzazione richiede la tua attenzione.';

  @override
  String get dashboardWelcomeTitle => 'Ti diamo il benvenuto in FlatPlan';

  @override
  String get dashboardNoPeriod =>
      'Nessun periodo di monitoraggio attivo trovato.';

  @override
  String get dashboardCreateFirstPeriod => 'Crea il primo periodo';

  @override
  String get dashboardVaultUnavailable => 'Archivio non disponibile';

  @override
  String get dashboardOpenVaultSettings =>
      'Apri le impostazioni dell\'archivio';

  @override
  String get dashboardCheckAgain => 'Controlla di nuovo';

  @override
  String get dashboardEmptyFolderHint =>
      'Se hai svuotato la cartella di proposito, FlatPlan può ricominciare da zero al suo interno.';

  @override
  String get dashboardUseEmptyFolder => 'Usa questa cartella così com\'è';

  @override
  String get commonPlannedExceedsLimit =>
      'Le spese pianificate superano il limite';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'Le entrate pianificate superano l\'importo previsto';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return '$amount / giorno rimanente';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount per acquisto senza sforare';
  }

  @override
  String get categoryTilePlannedCompleted => 'Spesa pianificata: completata';

  @override
  String get categoryTilePlannedPending => 'Spesa pianificata: in attesa';

  @override
  String get categoryTilePlannedOverdue => 'Spesa pianificata: scaduta';

  @override
  String get categoryTilePlannedIncomeReceived =>
      'Entrata pianificata: ricevuta';

  @override
  String get categoryTilePlannedIncomePending =>
      'Entrata pianificata: in attesa';

  @override
  String get categoryTilePlannedIncomeOverdue => 'Entrata pianificata: scaduta';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile leggere $count file di periodo',
      one: 'Impossibile leggere $count file di periodo',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'Mostra dettagli';

  @override
  String get periodLoadListHint =>
      'Questi file si trovano nella cartella dei periodi, ma non è stato possibile leggerli. Non vengono modificati — correggili o rimuovili e riavvia l\'app.';

  @override
  String periodCopiesBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nell\'archivio ci sono $count copie di file di periodo',
      one: 'Nell\'archivio c\'è $count copia di un file di periodo',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'Mostra copie';

  @override
  String get periodCopyListHintLocal =>
      'Ognuno di questi file contiene una seconda versione di un periodo: l\'ha creata un programma di sincronizzazione, oppure FlatPlan quando il periodo è stato modificato in due posti contemporaneamente. FlatPlan mostra il periodo leggendolo dal file principale e non elimina mai una copia. Confronta ogni copia con il periodo, inserisci in FlatPlan ciò che manca, poi elimina la copia dalla cartella dell\'archivio.';

  @override
  String get periodCopyListHintRemote =>
      'Ognuno di questi file contiene una seconda versione di un periodo: l\'ha creata FlatPlan quando il periodo è stato modificato in due posti contemporaneamente. FlatPlan mostra il periodo leggendolo dal file principale e non elimina mai una copia. Confronta ogni copia con il periodo, inserisci in FlatPlan ciò che manca, poi elimina la copia dalla cartella dell\'archivio sul server: alla prossima sincronizzazione FlatPlan la rimuoverà da questo dispositivo.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Copia di «$period», ultima modifica: $copyChanged · FlatPlan mostra $mainFile, ultima modifica: $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Contiene gli stessi dati del periodo: puoi eliminarla.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'Le modifiche a «$period» non sono ancora state salvate: $reason. FlatPlan conserva queste modifiche e le salverà quando sarà possibile.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'impossibile trovare la cartella «$path» dell\'archivio';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'la cartella «$path» dell\'archivio non contiene più file di periodo';
  }

  @override
  String get periodSaveReasonVaultUnavailable =>
      'impossibile aprire l\'archivio';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return 'Il periodo «$period» è stato modificato anche altrove. La tua versione è stata salvata; l\'altra è conservata in $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return 'Il periodo «$period» è stato modificato altrove più di recente e ora viene mostrata quella versione. La tua modifica è conservata in $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return 'Non è stato possibile leggere $mainFile, oppure il file continuava a cambiare: la tua modifica a «$period» è stata quindi salvata in un altro file, $file.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Non è stato ancora possibile salvare le modifiche a «$period»: $reason. FlatPlan conserva queste modifiche e riproverà.';
  }

  @override
  String get periodSaveNotResponding =>
      'La cartella dell\'archivio non risponde. FlatPlan conserva le tue modifiche e le salverà quando la cartella tornerà a rispondere.';

  @override
  String periodLoadYamlInvalid({
    required int line,
    required int column,
    required String detail,
  }) {
    return 'riga $line, colonna $column: $detail';
  }

  @override
  String get periodLoadNotAMapping =>
      'il livello principale non è un insieme di coppie «chiave: valore»';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'riga $line: campo «$field» mancante';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'riga $line: campo «$field» non valido: $detail';
  }

  @override
  String get tagChipNoComment => 'Nessun commento';

  @override
  String get topTagsTitle => 'Tag principali';

  @override
  String get topTagsTooltip =>
      'Spesa per #tag nei commenti dei pagamenti: in questo periodo e in totale su tutti i periodi. Un pagamento con più tag conta per intero sotto ciascuno di essi.';

  @override
  String get topTagsPeriodColumn => 'periodo';

  @override
  String get topTagsTotalColumn => 'totale';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonAdd => 'Aggiungi';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Inserisci un numero, ad es. $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Errore: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Periodo non trovato.';

  @override
  String get categoryDetailCategoryNotFound => 'Categoria non trovata.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Speso: $spent / Limite: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Ricevuto: $received / Previsto: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'In più: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Rimanente: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'pagato $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'ricevuto $amount';
  }

  @override
  String get categoryDetailEdit => 'Modifica';

  @override
  String get categoryDetailRemove => 'Rimuovi';

  @override
  String get categoryDetailRemovePlannedTitle =>
      'Rimuovere la spesa pianificata?';

  @override
  String get categoryDetailRemovePlannedIncomeTitle =>
      'Rimuovere l\'entrata pianificata?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'Verranno rimossi «$description» e l\'eventuale registrazione effettiva collegata.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Rimuovi entrata';

  @override
  String get categoryDetailRemoveExpense => 'Rimuovi spesa';

  @override
  String get categoryDetailAmountLabel => 'Importo';

  @override
  String get categoryDetailCommentLabel => 'Commento / Esercente (facoltativo)';

  @override
  String get categoryDetailIncomeCommentLabel =>
      'Commento / Fonte (facoltativo)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Entrate pianificate';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Spese pianificate';

  @override
  String get categoryDetailActualIncomeTitle => 'Entrate effettive';

  @override
  String get categoryDetailActualSpendingTitle => 'Spese effettive';

  @override
  String get categoryDetailNoPlannedIncomes => 'Nessuna entrata pianificata.';

  @override
  String get categoryDetailNoPlannedExpenses => 'Nessuna spesa pianificata.';

  @override
  String get categoryDetailNoActualIncome =>
      'Ancora nessuna entrata effettiva.';

  @override
  String get categoryDetailNoActualSpending =>
      'Ancora nessuna spesa effettiva.';

  @override
  String get budgetScalePerDayLeft => 'per giorno rimanente';

  @override
  String get budgetScaleAveragedPerDay => 'media al giorno';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return '$amount / giorno previsti';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount / giorno';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount oltre il limite';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In base ai tuoi ultimi $count periodi.',
      one: 'In base al tuo ultimo $count periodo.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'per acquisto senza sforare';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'acquisto abituale $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'acquisto tipico';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'Limite $amount';
  }

  @override
  String get budgetScaleBudgetRow => 'Budget';

  @override
  String get budgetScaleForecastRow => 'Previsione';

  @override
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  }) {
    return 'Al ritmo dello scorso periodo, $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return '$amount di sforamento';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return '$amount sotto il limite';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Speso $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Le piccole spese hanno occupato fino a $share% del budget nei tuoi ultimi $count periodi.',
      one:
          'Le piccole spese hanno occupato fino a $share% del budget nel tuo ultimo $count periodo.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Piccole spese $amount · $share% del limite';
  }

  @override
  String get budgetScaleReserveUsedUp => 'Riserva per piccole spese esaurita';

  @override
  String budgetScaleShops({
    required String amount,
    required String trips,
    required String basket,
    required String cadence,
  }) {
    return 'Acquisti $amount = $trips × $basket · $cadence';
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
      other: 'ogni $daysString giorni',
      one: 'ogni giorno',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'Rimanente $amount';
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
      other: '$purchases acquisti passati',
      one: '$purchases acquisto passato',
    );
    return 'Rimanente $amount ≈ $count × $typical · su $_temp0';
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
      other: '$purchases acquisti passati',
      one: '$purchases acquisto passato',
    );
    return 'Rimanente $amount < 1 × $typical · su $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Segna come pagato';

  @override
  String get plannedPaymentTitleReceived => 'Segna come ricevuto';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Pianificato $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Importo pagato';

  @override
  String get plannedPaymentAmountReceived => 'Importo ricevuto';

  @override
  String get plannedPaymentConfirmPaid => 'Segna come pagato';

  @override
  String get plannedPaymentConfirmReceived => 'Segna come ricevuto';

  @override
  String get categoryEditorBackTooltip => 'Torna al periodo';

  @override
  String get categoryEditorTitle => 'Gestisci categorie';

  @override
  String get categoryEditorAddCategory => 'Aggiungi categoria';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorie configurate',
      one: '$count categoria configurata',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'Ancora nessuna categoria';

  @override
  String get categoryEditorEmptyHint =>
      'Premi «Aggiungi categoria» per iniziare.';

  @override
  String get categoryEditorDeleteTitle => 'Elimina categoria';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return 'Vuoi davvero eliminare «$name»? Tutte le spese pianificate e registrate in questa categoria andranno perse.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return 'Vuoi davvero eliminare «$name»? Tutte le entrate pianificate e registrate in questa categoria andranno perse.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Elimina';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'Categoria «$name» eliminata';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Obbligatoria';

  @override
  String get categoryEditorBadgeOptional => 'Facoltativa';

  @override
  String get categoryEditorBadgeIncome => 'Entrata';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return '$amount di limite';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return '$amount previsti';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'Budget giornaliero attivo';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spese pianificate',
      one: '$count spesa pianificata',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entrate pianificate',
      one: '$count entrata pianificata',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Elimina categoria';

  @override
  String get categoryDialogTitleEdit => 'Modifica categoria';

  @override
  String get categoryDialogTitleNew => 'Nuova categoria';

  @override
  String get categoryDialogNameLabel => 'Nome della categoria';

  @override
  String get categoryDialogNameHint => 'ad es. Alimentari, Affitto';

  @override
  String get categoryDialogDescriptionLabel => 'Descrizione (facoltativa)';

  @override
  String get categoryDialogLimitLabel => 'Limite di spesa (facoltativo)';

  @override
  String get categoryDialogExpectedLabel => 'Importo previsto (facoltativo)';

  @override
  String get categoryDialogLimitHint => 'ad es. 500,00';

  @override
  String get categoryDialogTypeLabel => 'Tipo di categoria';

  @override
  String get categoryDialogTypeMandatory => 'Spesa obbligatoria';

  @override
  String get categoryDialogTypeOptional => 'Spesa facoltativa';

  @override
  String get categoryDialogTypeIncome => 'Entrata';

  @override
  String get categoryDialogDailyAllowance => 'Budget giornaliero';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Mostra il budget rimanente al giorno per questa categoria.';

  @override
  String get categoryDialogThresholdLabel => 'Soglia dei grandi acquisti';

  @override
  String get categoryDialogThresholdHelper =>
      'Gli importi pari o superiori a questa soglia contano come acquisto; quelli inferiori come piccole spese occasionali. Lascia vuoto per non mostrare il consiglio per acquisto.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Suggerito dal tuo storico: $amount — gli importi pari o superiori a questa soglia contano come acquisto; quelli inferiori come piccole spese occasionali. Lascia vuoto per non mostrare il consiglio per acquisto.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'Categoria «$name» aggiornata';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'Questa categoria è stata eliminata altrove, quindi la modifica non è stata applicata';

  @override
  String categoryDialogAdded({required String name}) {
    return 'Categoria «$name» aggiunta';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Periodo «$name» creato.';
  }

  @override
  String periodDialogNotCreated({
    required String name,
    required String reason,
  }) {
    return 'Il periodo «$name» non è stato creato: $reason';
  }

  @override
  String periodDialogRolledOver({required String name}) {
    return 'Passaggio a $name completato.';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'Periodo «$name» aggiornato.';
  }

  @override
  String get periodDialogStartDate => 'Data di inizio:';

  @override
  String get periodDialogEditTitle => 'Modifica periodo';

  @override
  String get periodDialogNameLabel => 'Nome del periodo';

  @override
  String get periodDialogEditPreviousEnds =>
      'Il periodo precedente terminerà il giorno prima di questa data di inizio.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'Così il periodo cambia posizione rispetto a $names. I periodi seguono l\'ordine delle date di inizio, quindi l\'ordine nella barra laterale e il periodo corrente potrebbero cambiare.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '«$name»';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest e $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'Crea il primo periodo';

  @override
  String get periodDialogCreateFirstNameLabel =>
      'Nome del periodo (ad es. Febbraio 2026)';

  @override
  String get periodDialogCurrencyLabel => 'Valuta principale (ad es. EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'La data di fine viene calcolata automaticamente: 30 giorni dall\'inizio, oppure fino all\'inizio del periodo successivo.';

  @override
  String get periodDialogCreateConfirm => 'Crea';

  @override
  String get periodDialogGenerateTitle => 'Genera il prossimo periodo';

  @override
  String get periodDialogGenerateNameLabel =>
      'Nome del nuovo periodo (ad es. Marzo 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'Le categorie e i pagamenti pianificati ricorrenti vengono riportati da «$template». I pagamenti una tantum e le spese effettive no.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'Il periodo precedente terminerà automaticamente il giorno prima di questa data di inizio.';

  @override
  String get periodDialogGenerateConfirm => 'Genera';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': 'giorno $day del mese',
      'two': 'giorno $day del mese',
      'few': 'giorno $day del mese',
      'other': 'giorno $day del mese',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Modifica spesa pianificata';

  @override
  String get plannedIncomeTitleEdit => 'Modifica entrata pianificata';

  @override
  String get plannedExpenseTitleNew => 'Nuova spesa pianificata';

  @override
  String get plannedIncomeTitleNew => 'Nuova entrata pianificata';

  @override
  String get plannedExpenseDescriptionLabel => 'Descrizione';

  @override
  String get plannedExpenseDescriptionHint => 'ad es. Affitto, Assicurazione';

  @override
  String get plannedIncomeDescriptionHint => 'ad es. Stipendio, Bonus';

  @override
  String get plannedExpenseAmountLabel => 'Importo';

  @override
  String get plannedExpenseAmountHint => 'ad es. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Scadenza';

  @override
  String get plannedIncomeDueDateTitle => 'Data prevista';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'Giorno del mese';

  @override
  String get plannedExpenseDueTypeExact => 'Data esatta';

  @override
  String get plannedExpenseDayLabel => 'Giorno (1-31)';

  @override
  String get plannedExpenseDateLabel => 'Data';

  @override
  String get plannedExpenseDatePlaceholder => 'Seleziona una data';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'Spesa pianificata «$description» aggiornata';
  }

  @override
  String plannedIncomeUpdated({required String description}) {
    return 'Entrata pianificata «$description» aggiornata';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'Questa spesa pianificata è stata rimossa altrove, quindi la modifica non è stata applicata';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'Questa entrata pianificata è stata rimossa altrove, quindi la modifica non è stata applicata';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Spesa pianificata «$description» aggiunta';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'Entrata pianificata «$description» aggiunta';
  }

  @override
  String get statsTitle => 'Statistiche';

  @override
  String get statsNoPeriods => 'Ancora nessun periodo da mostrare nel grafico.';

  @override
  String get statsAllPeriods => 'Tutti i periodi';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Intervallo di periodi';

  @override
  String get statsRangeFromTo => 'Da – a';

  @override
  String get statsRangeApply => 'Applica';

  @override
  String get statsSubjectAll => 'Tutto (speso e guadagnato)';

  @override
  String get statsGroupTotals => 'TOTALI';

  @override
  String get statsGroupExpenses => 'SPESE';

  @override
  String get statsGroupIncome => 'ENTRATE';

  @override
  String get statsGroupTags => 'TAG';

  @override
  String get statsSearchHint => 'Cerca…';

  @override
  String get statsLineSpent => 'Speso';

  @override
  String get statsLineEarned => 'Guadagnato';

  @override
  String get statsNoPeriodsInRange => 'Nessun periodo in questo intervallo.';

  @override
  String get statsNothingRecorded =>
      'Nessun dato registrato per queste voci in questo intervallo.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagamenti',
      one: '$count pagamento',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'Nessuna registrazione in questo periodo.';

  @override
  String get statsPaymentsClose => 'Chiudi';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'limite  $amount';
  }

  @override
  String statsChartTooltipExpected({required String amount}) {
    return 'previsto  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return 'Connessione sicura a $host non riuscita: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$host non ha risposto entro $seconds s.',
      one: '$host non ha risposto entro $seconds s.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return 'Impossibile raggiungere $host: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return '$host ha risposto $status; nuovo tentativo più tardi.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub ha chiesto a FlatPlan di rallentare; nuovo tentativo più tardi.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab ha rifiutato il token. Sostituiscilo nelle impostazioni dell\'archivio.',
      'github':
          'GitHub ha rifiutato il token. Sostituiscilo nelle impostazioni dell\'archivio.',
      'other':
          'Il server ha rifiutato il token. Sostituiscilo nelle impostazioni dell\'archivio.',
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
          'GitLab ha rifiutato il token: $reason. Sostituiscilo nelle impostazioni dell\'archivio.',
      'github':
          'GitHub ha rifiutato il token: $reason. Sostituiscilo nelle impostazioni dell\'archivio.',
      'other':
          'Il server ha rifiutato il token: $reason. Sostituiscilo nelle impostazioni dell\'archivio.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return 'Il certificato di $host non è attendibile o è cambiato. Consideralo attendibile nelle impostazioni dell\'archivio.';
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
      'gitlab': 'Risposta inattesa da GitLab: $detail',
      'github': 'Risposta inattesa da GitHub: $detail',
      'other': 'Risposta inattesa dal server: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab non ha restituito l\'ID del blob per $path';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub reindirizza a $location.',
      'other': 'Il server reindirizza a $location.',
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
          'GitHub ha risposto HTTP $status senza indicare la destinazione.',
      'other':
          'Il server ha risposto HTTP $status senza indicare la destinazione.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return '$repository è stato rinominato in $newName. Crea un nuovo archivio per questo repository.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return '$repository è stato spostato. Crea un nuovo archivio per questo repository.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Il repository $repository non è stato trovato, oppure il token non può vederlo. Potrebbe essere stato rinominato o eliminato.',
      'other':
          'Il repository $repository non è stato trovato. Potrebbe essere stato rinominato o eliminato.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return '$repository non è più il repository con cui è stato creato questo archivio. Crea un nuovo archivio.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return '$repository è archiviato su GitHub, quindi non accetta push.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return 'Il branch «$branch» non è stato trovato in $repository.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '«$path» è un file, non una cartella.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub ha elencato solo in parte la cartella «$folder», quindi FlatPlan non la sincronizzerà.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab ha rifiutato il push su «$branch»: $detail. Usa un altro branch o un token con il ruolo Maintainer.',
      'github':
          'GitHub ha rifiutato il push su «$branch»: $detail. Verifica che il token abbia Contents: Read and write e che il branch non sia protetto.',
      'other':
          'Il server ha rifiutato il push su «$branch»: $detail. Verifica che il token abbia write:repository e che il branch non sia protetto.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'La copia remota ha continuato a cambiare durante la sincronizzazione; nuovo tentativo più tardi.';

  @override
  String get syncProblemUnknown => 'Qualcosa è andato storto.';

  @override
  String get syncStatusSyncing => 'Sincronizzazione…';

  @override
  String get syncStatusOffline => 'Offline';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche in attesa',
      one: '$count modifica in attesa',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Sincronizzazione non riuscita';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Sincronizzazione non riuscita: $problem';
  }

  @override
  String get syncStatusNever => 'Non ancora sincronizzato';

  @override
  String get syncStatusSyncedNow => 'Sincronizzato proprio ora';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Sincronizzato $minutes min fa',
      one: 'Sincronizzato $minutes min fa',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Sincronizzato $hours h fa',
      one: 'Sincronizzato $hours h fa',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Sincronizzato $days gg fa',
      one: 'Sincronizzato $days g fa',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Richiede attenzione';

  @override
  String get vaultSwitcherTooltip => 'Cambia archivio';

  @override
  String get vaultSwitcherManage => 'Gestisci archivi…';

  @override
  String get vaultsDefaultName => 'Il mio budget';

  @override
  String get vaultsLastNotRemovable =>
      'L\'ultimo archivio non può essere rimosso.';

  @override
  String get vaultAccessKindUnsupported =>
      'Questo tipo di archivio non è supportato in questa versione.';

  @override
  String get vaultAccessSecretMissing =>
      'Accedi di nuovo a questo archivio nelle sue impostazioni.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'Impossibile trovare la cartella «$path». Sceglila di nuovo nelle impostazioni dell\'archivio.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'La cartella «$path» dell\'archivio non contiene più file di periodo. Se si trova su un disco o su una condivisione di rete, ripristina il collegamento.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan non è riuscito ad aprire «$path»: accesso negato. Scegli di nuovo la cartella nelle impostazioni dell\'archivio.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan non è riuscito ad aprire «$path» ($detail). Scegli di nuovo la cartella nelle impostazioni dell\'archivio.';
  }

  @override
  String get vaultAccessOpenFailed => 'Impossibile aprire questo archivio.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'Impossibile aprire questo archivio: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'Non è stato possibile leggere il tuo elenco di archivi. È stato spostato in $file ed è stato creato un nuovo elenco. I tuoi file di periodo non sono stati toccati.';
  }

  @override
  String get vaultBannerDismiss => 'Ignora';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count modifiche sono in attesa di sincronizzazione.',
      one: '$count modifica è in attesa di sincronizzazione.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Apri le impostazioni dell\'archivio';

  @override
  String vaultRemoveTitle({required String name}) {
    return 'Rimuovere «$name»?';
  }

  @override
  String get vaultRemoveBody =>
      'FlatPlan dimenticherà questo archivio. I tuoi file non vengono eliminati.';

  @override
  String get vaultRemoveConfirm => 'Rimuovi';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return 'Impossibile rimuovere «$name»: $detail';
  }

  @override
  String get vaultRemoveAction => 'Rimuovi';

  @override
  String get vaultListTitle => 'Archivi';

  @override
  String get vaultListNewVault => 'Nuovo archivio';

  @override
  String get vaultListCurrent => 'Corrente';

  @override
  String get vaultListNeedsAttention => 'Richiede attenzione';

  @override
  String get vaultListSyncNow => 'Sincronizza ora';

  @override
  String get vaultListEdit => 'Modifica';

  @override
  String get vaultKindLocal => 'Cartella locale';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'Non supportato ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'Token scaduto in data $date';
  }

  @override
  String get vaultKindTokenExpiresToday => 'Il token scade oggi';

  @override
  String get vaultKindTokenExpiresTomorrow => 'Il token scade domani';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Il token scade tra $days giorni',
      one: 'Il token scade tra $days giorno',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'Scadenza del token: $date';
  }

  @override
  String get vaultFormTitleNew => 'Nuovo archivio';

  @override
  String get vaultFormTitleEdit => 'Modifica archivio';

  @override
  String get vaultFormMissing => 'Questo archivio non esiste più.';

  @override
  String get vaultFormUnsupported =>
      'Questo tipo di archivio non è supportato in questa versione. Aggiorna FlatPlan per aprirlo.';

  @override
  String get vaultFormSelectFolder => 'Seleziona la cartella dell\'archivio';

  @override
  String get vaultFormFolderDefault =>
      'Salvato all\'interno dell\'app finché non scegli una cartella.';

  @override
  String get vaultFormChooseFolder => 'Scegli cartella…';

  @override
  String get vaultFormStoredOnDevice =>
      'Questo archivio è salvato all\'interno dell\'app su questo dispositivo.';

  @override
  String get connectAddressMissing =>
      'Inserisci prima l\'indirizzo del server.';

  @override
  String get connectTokenMissing => 'Inserisci prima un token di accesso.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab ha rifiutato questo token. Controllalo e riprova.',
      'github': 'GitHub ha rifiutato questo token. Controllalo e riprova.',
      'other': 'Il server ha rifiutato questo token. Controllalo e riprova.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'Puoi leggere questo repository, ma non fare push.';

  @override
  String get connectRepositoryArchived =>
      'Questo repository è archiviato, quindi non accetta push.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Questo token può leggere ma non scrivere. Crea un token con Contents: Read and write.',
      'other':
          'Questo token può leggere ma non scrivere. Crea un token con Repository: Read and Write.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'Questo token classic non può accedere ai repository privati. Crea un token fine-grained con il pulsante qui sotto.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'Questo token legacy richiede lo scope «api». Crea un nuovo token con questo scope, oppure un token fine-grained con i permessi elencati qui sotto.';

  @override
  String connectNoGiteaApi({required String address}) {
    return 'Nessuna API di Gitea o Forgejo trovata su $address. Controlla l\'indirizzo.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'Il server reindirizza a $server. Usa invece quell\'indirizzo.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'Questo server esegue la versione $version; FlatPlan richiede Gitea o Forgejo 1.$minimumMinor o successivo.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return '$host ha risposto $status. Riprova tra un momento.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub ha chiesto a FlatPlan di rallentare. Riprova tra un momento.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Errore imprevisto: $detail';
  }

  @override
  String get connectFolderChecking => 'Verifica della cartella…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file di periodo trovati',
      one: '$count file di periodo trovato',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'Ancora nessun file di periodo qui, verranno creati alla prima sincronizzazione';

  @override
  String get connectFolderMissing =>
      'Cartella non trovata, verrà creata alla prima sincronizzazione';

  @override
  String get connectFolderNewRepository =>
      'Nuovo repository, il branch verrà creato alla prima sincronizzazione';

  @override
  String get connectFolderUnreadable => 'Impossibile leggere la cartella';

  @override
  String get connectListHintPublicRepository =>
      'Repository pubblico? Incolla owner/repo.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'Questo token non ha repository privati. Scegline uno in Repository access quando crei il token, oppure incolla owner/repo.';

  @override
  String get remoteFormConnect => 'Connetti';

  @override
  String get remoteFormTokenStored => 'Token salvato';

  @override
  String get remoteFormReplaceToken => 'Sostituisci token';

  @override
  String get remoteFormConnected => 'Connesso';

  @override
  String get remoteFormTokenVerified => 'Token verificato';

  @override
  String get remoteFormHttpAllowed =>
      'http:// è consentito per i server interni.';

  @override
  String get remoteFormTokenHelpTitle => 'Come creare un token';

  @override
  String get remoteFormStepToken => 'Token';

  @override
  String get remoteFormStepRepository => 'Repository';

  @override
  String get remoteFormStepLocation => 'Posizione';

  @override
  String get remoteFormLocation => 'Posizione';

  @override
  String get remoteFormChangeLocationHint =>
      'Per usare un altro repository o un\'altra cartella, crea un nuovo archivio.';

  @override
  String get remoteFormTrustedCertificate => 'Certificato attendibile';

  @override
  String get remoteFormTrustAgain => 'Considera di nuovo attendibile';

  @override
  String get remoteFormBranch => 'Branch';

  @override
  String get remoteFormBranchWillBeCreated =>
      'Verrà creato alla prima sincronizzazione';

  @override
  String get remoteFormRepository => 'Repository';

  @override
  String get remoteFormFolder => 'Cartella';

  @override
  String get remoteFormFolderHelper =>
      'Se vuota, si usa la radice del repository.';

  @override
  String get vaultFormName => 'Nome';

  @override
  String get vaultFormNameRequired => 'Dai un nome all\'archivio.';

  @override
  String get vaultFormCreateVault => 'Crea archivio';

  @override
  String get remoteFormBack => 'Indietro';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'Impossibile salvare l\'archivio: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'Impossibile leggere il token salvato: $detail';
  }

  @override
  String get remoteFormTrustTitle =>
      'Considerare attendibile questo certificato?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return '$host ha presentato un certificato che il tuo sistema non considera attendibile.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Soggetto: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Verrà accettato solo questo preciso certificato. Confronta l\'impronta digitale con quella del tuo server prima di considerarlo attendibile.';

  @override
  String get remoteFormTrustConfirm => 'Considera attendibile';

  @override
  String get gitlabFormSelfHosted => 'Istanza self-hosted';

  @override
  String get gitlabFormInstanceUrl => 'URL dell\'istanza';

  @override
  String get gitlabFormProject => 'Progetto';

  @override
  String get gitlabFormProjectHint =>
      'Digita per cercare, o incolla group/repo';

  @override
  String get gitlabFormAvatarsForbidden =>
      'I loghi dei progetti richiedono il permesso Avatar: Read sul token; al loro posto vengono mostrate le iniziali.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (consigliato)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. In «Group and project access» scegli il repository dell\'archivio, poi concedi Project: Read, Branch: Read, Repository: Read e Commit: Create; aggiungi Avatar: Read per vedere i loghi dei progetti. Nella scheda User concedi Project: Read. Disponibile su tutti i piani a partire da GitLab 19.2.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Scope «api». Necessario sulle istanze precedenti a GitLab 18.10. Gli amministratori possono bloccare i token legacy dopo una data da loro stabilita; in quel caso GitLab risponde indicando i permessi fine-grained da usare al loro posto.';

  @override
  String get giteaFormServerUrl => 'URL del server';

  @override
  String get giteaFormToken => 'Token di accesso';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'Connesso a $server';
  }

  @override
  String get giteaFormRepositoryHint =>
      'Digita per cercare, o incolla owner/repo';

  @override
  String get giteaFormPublicRepositoryHint =>
      'Repository pubblico? Digita il suo nome o incolla owner/repo.';

  @override
  String get giteaFormTokenHelp =>
      'In User settings → Applications genera un nuovo token. Dagli un nome, imposta «Repository and organization access» su «All» (oppure, se il server lo consente, sui repository di cui l\'archivio ha bisogno) e imposta il permesso «repository» su lettura e scrittura. Non serve altro. Il token viene mostrato una sola volta: copialo prima di lasciare la pagina.';

  @override
  String get githubFormCreateToken => 'Crea un token su GitHub';

  @override
  String get githubFormConnected => 'Connesso a GitHub';

  @override
  String get githubFormRepositoryHint => 'Filtra, o incolla owner/repo';

  @override
  String get githubFormTokenHelpTitle => 'Di cosa ha bisogno il token';

  @override
  String get githubFormTokenHelp =>
      'In «Repository access» scegli «Only select repositories» e seleziona il repository del tuo budget. «Contents: Read and write» è già impostato. Puoi cambiare la scadenza, fino a «No expiration». Premi «Generate token» e incolla qui il token: GitHub lo mostra una sola volta.';

  @override
  String syncProblemS3KeyUnknown({required String accessKeyId}) {
    return 'Il server S3 non riconosce la chiave di accesso $accessKeyId. Sostituiscila nelle impostazioni dell\'archivio.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'Il server S3 non ha accettato la firma della chiave di accesso $accessKeyId: la chiave segreta è errata, oppure un proxy modifica le richieste. Controlla la chiave nelle impostazioni dell\'archivio.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'La chiave di accesso non ha il permesso di elencare il contenuto di $location. Concedile questo permesso o controlla la chiave nelle impostazioni dell\'archivio.',
      'read':
          'La chiave di accesso non ha il permesso di leggere $location. Concedile questo permesso o controlla la chiave nelle impostazioni dell\'archivio.',
      'write':
          'La chiave di accesso non ha il permesso di scrivere in $location. Concedile questo permesso o controlla la chiave nelle impostazioni dell\'archivio.',
      'other':
          'La chiave di accesso non ha il permesso di eliminare $location. Concedile questo permesso o controlla la chiave nelle impostazioni dell\'archivio.',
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
          'La chiave di accesso non ha il permesso di elencare il contenuto di $location ($detail). Concedile questo permesso o controlla la chiave nelle impostazioni dell\'archivio.',
      'read':
          'La chiave di accesso non ha il permesso di leggere $location ($detail). Concedile questo permesso o controlla la chiave nelle impostazioni dell\'archivio.',
      'write':
          'La chiave di accesso non ha il permesso di scrivere in $location ($detail). Concedile questo permesso o controlla la chiave nelle impostazioni dell\'archivio.',
      'other':
          'La chiave di accesso non ha il permesso di eliminare $location ($detail). Concedile questo permesso o controlla la chiave nelle impostazioni dell\'archivio.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'Il bucket $bucket non è stato trovato. Potrebbe essere stato eliminato, oppure la chiave di accesso non può vederlo.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Il bucket $bucket si trova nella regione $region. Crea un nuovo archivio con questa regione e il relativo endpoint.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'Il server reindirizza il bucket $bucket a un altro indirizzo. Controlla l\'endpoint e la regione e crea un nuovo archivio con i valori corretti.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return '$host ha rifiutato la richiesta perché l\'orologio di questo dispositivo è sbagliato. Correggi la data e l\'ora, poi sincronizza di nuovo.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'Il server ha elencato solo in parte il contenuto di $location, quindi FlatPlan non sincronizzerà questa cartella. Controlla il server o usa una cartella con meno file.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'Il file marcatore .flatplan-vault non è più presente in $location: la cartella è stata svuotata o sostituita, una regola del ciclo di vita ne ha eliminato i file, oppure la chiave ora vede un altro bucket. FlatPlan non sincronizzerà questa cartella, così nulla viene rimosso da questo dispositivo. Disattiva qualsiasi regola del ciclo di vita che elimini i file della cartella, poi crea un nuovo archivio per la cartella.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return '$location ora appartiene a un altro archivio: il file marcatore .flatplan-vault è cambiato. FlatPlan non sincronizzerà questa cartella. Crea un nuovo archivio per la cartella.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return '$location è di $megabytes MB, più grande di qualsiasi file scritto da FlatPlan. Sposta il file fuori dalla cartella dell\'archivio.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return '$location non è un file di testo, quindi non può essere un file di budget. Spostalo fuori dalla cartella dell\'archivio.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'Il server ha risposto con $value invece che con l\'elenco dei file della cartella. Controlla l\'endpoint e l\'indirizzamento.',
      'otherBucket':
          'Il server ha elencato il contenuto del bucket $value invece di quello del bucket di questo archivio. Controlla l\'endpoint e l\'indirizzamento.',
      'otherPrefix':
          'Il server ha elencato il contenuto di una cartella ($value) diversa da quella richiesta.',
      'noTruncationFlag':
          'L\'elenco inviato dal server non indica se continua oltre.',
      'entryIncomplete':
          'Nell\'elenco del server c\'è un file a cui manca il nome, la versione o la dimensione.',
      'subfolderIncomplete':
          'Nell\'elenco del server c\'è una sottocartella senza nome.',
      'keyOutsideFolder':
          'L\'elenco del server contiene $value, che si trova fuori dalla cartella.',
      'probeObjectExists':
          'Il server segnala che esiste già un file di prova con un nome nuovo e casuale, quindi non ci si può fidare che impedisca di sovrascrivere un file.',
      'other': 'Impossibile leggere la risposta del server.',
    });
    return '$_temp0 FlatPlan non sincronizza nulla sulla base di una risposta di cui non può fidarsi.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Inserisci prima l\'endpoint.',
      'region': 'Inserisci prima la regione.',
      'bucket': 'Inserisci prima il nome del bucket.',
      'accessKeyId': 'Inserisci prima l\'ID chiave di accesso.',
      'secretAccessKey': 'Inserisci prima la chiave di accesso segreta.',
      'other': 'Compila prima tutti i campi.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Inserisci l\'endpoint nel formato https://host o https://host:port, senza nulla dopo.',
      'region':
          'Una regione contiene solo lettere, cifre, punti, trattini e trattini bassi, ad esempio eu-west-3.',
      'bucket':
          'Il nome di un bucket contiene solo lettere, cifre, punti, trattini e trattini bassi; . e .. da soli non sono nomi validi.',
      'folder':
          'I nomi . e .. non sono ammessi in nessuna parte del percorso della cartella.',
      'accessKeyId': 'L\'ID chiave di accesso non contiene spazi né barre.',
      'other': 'Controlla questo campo.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'L\'opzione «Bucket nel nome host» mette il nome del bucket davanti al nome host del server, cosa impossibile con un indirizzo IP o con localhost. Scegli «Bucket nel percorso».',
      'capitals':
          'L\'opzione «Bucket nel nome host» inserisce il nome del bucket in un nome host, che non può contenere lettere maiuscole o trattini bassi. Scegli «Bucket nel percorso».',
      'other':
          'Se il nome del bucket contiene punti, con l\'opzione «Bucket nel nome host» l\'indirizzo non corrisponde al certificato https del server. Scegli «Bucket nel percorso».',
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
          'Il server non riconosce l\'ID chiave di accesso $accessKeyId. Controllalo e riprova.',
      'other':
          'Il server non ha accettato la firma: la chiave di accesso segreta non corrisponde a $accessKeyId, oppure un proxy modifica le richieste. Controllala e riprova.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'Connessione sicura a $host non riuscita ($detail). Se il server non usa https, inserisci l\'endpoint con http:// davanti.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'Questa chiave può leggere la cartella ma non scriverci. Concedile il permesso di scrivere ed eliminare oggetti nella cartella, oppure usa un\'altra chiave.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'Questa chiave può leggere la cartella ma non scriverci ($detail). Concedile il permesso di scrivere ed eliminare oggetti nella cartella, oppure usa un\'altra chiave.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'Questa chiave può scrivere nella cartella ma non eliminare i file che contiene, e a FlatPlan servono entrambi i permessi. Il test ha lasciato nella cartella un file il cui nome inizia con .flatplan-probe; FlatPlan lo ignora e puoi eliminarlo.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'Questa chiave può scrivere nella cartella ma non eliminare i file che contiene ($detail), e a FlatPlan servono entrambi i permessi. Il test ha lasciato nella cartella un file il cui nome inizia con .flatplan-probe; FlatPlan lo ignora e puoi eliminarlo.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'Questa cartella contiene un file .flatplan-vault che non è stato scritto da FlatPlan (inizia con «$detail»). Usa un\'altra cartella.';
  }

  @override
  String get connectS3OtherVault =>
      'Questa chiave accede a una cartella diversa da quella dell\'archivio: il file .flatplan-vault manca o appartiene a un altro archivio. Usa una chiave per il bucket di questo archivio.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'Il bucket $bucket si trova nella regione $region. Inserisci questa regione e, se il provider ha un endpoint per ogni regione, anche il relativo endpoint.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'Il server reindirizza il bucket $bucket a un altro indirizzo. Controlla l\'endpoint e la regione.';
  }

  @override
  String get vaultKindS3 => 'Spazio di archiviazione compatibile con S3';

  @override
  String get s3FormEndpoint => 'Endpoint';

  @override
  String get s3FormRegion => 'Regione';

  @override
  String get s3FormAddressing => 'Indirizzamento';

  @override
  String get s3FormAddressingPath => 'Bucket nel percorso (endpoint/bucket)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Bucket nel nome host (bucket.endpoint)';

  @override
  String get s3FormBucket => 'Bucket';

  @override
  String get s3FormFolderHelper => 'Se vuota, si usa l\'intero bucket.';

  @override
  String get s3FormAccessKeyId => 'ID chiave di accesso';

  @override
  String get s3FormSecretAccessKey => 'Chiave di accesso segreta';

  @override
  String get s3FormHelpTitle => 'Dove trovare questi dati';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: l\'endpoint della regione del bucket, ad esempio https://s3.eu-central-1.amazonaws.com. Usa la chiave di accesso di un utente IAM la cui policy consenta s3:ListBucket sul bucket per il prefisso della cartella, e s3:GetObject, s3:PutObject e s3:DeleteObject sugli oggetti della cartella. Non serve altro.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: l\'endpoint è https://<ID account>.r2.cloudflarestorage.com e la regione è auto. Crea un token API di R2 con il permesso Object Read & Write, limitato al bucket.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: l\'endpoint è https://s3.<regione>.backblazeb2.com, come indicato nella pagina del bucket. Crea una chiave dell\'applicazione limitata al bucket. B2 conserva tutte le versioni sovrascritte di un file finché una regola del ciclo di vita non le rimuove.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO e altri server gestiti in proprio: di solito «Bucket nel percorso» e la regione con cui è configurato il server.';

  @override
  String get s3FormHelpLifecycle =>
      'Non lasciare mai che una regola del ciclo di vita elimini i file della cartella: cancellerebbe file di budget su ogni dispositivo, e FlatPlan se ne accorge solo quando il file marcatore .flatplan-vault non c\'è più.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La cartella contiene inoltre altri $count file, che verranno anch\'essi sincronizzati.',
      one:
          'La cartella contiene inoltre $count altro file, che verrà anch\'esso sincronizzato.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'Questo server non controlla se ci sono modifiche fatte nello stesso momento. Evita di modificare lo stesso periodo su due dispositivi contemporaneamente.';

  @override
  String get s3FormKeyStored => 'Chiave salvata';

  @override
  String get s3FormReplaceKey => 'Sostituisci chiave';

  @override
  String get s3FormChangeLocationHint =>
      'Per usare un altro bucket o un\'altra cartella, crea un nuovo archivio.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'bucket nel percorso',
      'other': 'bucket nel nome host',
    });
    return 'Regione $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Impossibile leggere la chiave salvata: $detail';
  }

  @override
  String wizardStepOf({
    required int number,
    required int count,
    required String label,
  }) {
    return 'Passo $number di $count: $label';
  }

  @override
  String get syncProblemWebDavAuthRejected =>
      'Il server ha rifiutato il nome utente o la password per l\'app. Sostituiscili nelle impostazioni dell\'archivio.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'La cartella $folder non è presente sul server. Se si trova su un disco non montato, monta il disco.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'La cartella non contiene più il file marcatore di questo archivio, $marker. Se la cartella si trova su un disco non montato, monta il disco. Altrimenti, apri le impostazioni dell\'archivio e controlla la cartella; non rimuovere l\'archivio: contiene le modifiche non ancora sincronizzate.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'Il server non ha fornito una versione (ETag) per $name, quindi FlatPlan non può sincronizzare il file in modo sicuro.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          '$name non è un file di testo. Spostalo fuori dalla cartella dell\'archivio.',
      'tooLarge':
          '$name supera i 4 MB. Sposta il file fuori dalla cartella dell\'archivio.',
      'other':
          'FlatPlan non può salvare un file chiamato $name. Rinominalo sul server.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'Il server ha rifiutato di modificare i file in questa cartella (HTTP $status). Verifica che l\'account abbia il permesso di scrivere al suo interno.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'Sul server non c\'è più spazio per questa cartella.';

  @override
  String get connectWebDavAddressMissing =>
      'Inserisci prima l\'indirizzo della cartella.';

  @override
  String get connectWebDavUserMissing => 'Inserisci il nome utente.';

  @override
  String get connectWebDavPasswordMissing =>
      'Inserisci la password per l\'app.';

  @override
  String get connectWebDavAddressInvalid =>
      'Questo non è l\'indirizzo di una cartella. Deve iniziare con https:// e il nome del server.';

  @override
  String get connectWebDavCredentialsRejected =>
      'Il server ha rifiutato questo nome utente o questa password per l\'app. Controllali e riprova.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'Nessuna cartella WebDAV risponde all\'indirizzo $address. Controlla l\'indirizzo.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'Questo indirizzo reindirizza a $location.';
  }

  @override
  String get connectWebDavUseAddress => 'Usa questo indirizzo';

  @override
  String get connectWebDavReadOnly =>
      'Questo account può leggere la cartella ma non modificare i file che contiene.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'Il server sovrascrive i file che esistono già. FlatPlan non può sincronizzarsi in modo sicuro con questo server.',
      'ignoresIfMatch':
          'Il server ignora le versioni dei file quando ne modifica uno. FlatPlan non può sincronizzarsi in modo sicuro con questo server.',
      'hidesDotFiles':
          'Il server non elenca i file il cui nome inizia con un punto. FlatPlan non può sincronizzarsi in modo sicuro con questo server.',
      'noVersions':
          'Il server non fornisce le versioni dei file (ETags). FlatPlan non può sincronizzarsi in modo sicuro con questo server.',
      'weakVersions':
          'Il server fornisce solo versioni non affidabili dei file, spesso perché il suo orologio è indietro. FlatPlan non può sincronizzarsi in modo sicuro con questo server.',
      'tagsDiffer':
          'Il server fornisce versioni diverse per lo stesso file. FlatPlan non può sincronizzarsi in modo sicuro con questo server.',
      'other':
          'Il server rifiuta le modifiche a un file anche quando partono dalla sua versione attuale. FlatPlan non può sincronizzarsi in modo sicuro con questo server.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'Neanche la cartella $parent esiste. Controlla l\'indirizzo.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'Questa cartella non contiene il file marcatore di questo archivio. Usa l\'account con cui è stato creato l\'archivio.';

  @override
  String get webDavFormAddress => 'Indirizzo della cartella';

  @override
  String get webDavFormAddressHelpTitle => 'Dove trovare l\'indirizzo';

  @override
  String get webDavFormAddressHelp =>
      'In Nextcloud, apri «Files» e scegli «Files settings» in basso a sinistra. Copia il «WebDAV URL» e aggiungi alla fine il nome della cartella, ad esempio …/remote.php/dav/files/alice/Budget. Su altri server, usa l\'indirizzo WebDAV completo della cartella.';

  @override
  String get webDavFormUserName => 'Nome utente';

  @override
  String get webDavFormPassword => 'Password per l\'app';

  @override
  String get webDavFormPasswordHelpTitle =>
      'Come creare una password per l\'app';

  @override
  String get webDavFormPasswordHelp =>
      'In Nextcloud, apri «Personal settings», poi «Security». In «Devices & sessions» inserisci un nome per l\'app e scegli «Create new app password»; usa il nome utente e la password che vengono mostrati. Su altri server, usa la tua password, oppure una password per l\'app se il server lo consente.';

  @override
  String get webDavFormStepSignIn => 'Accesso';

  @override
  String get webDavFormStepVault => 'Archivio';

  @override
  String get webDavFormSignedIn => 'accesso effettuato';

  @override
  String webDavFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file di periodo trovati',
      one: '$count file di periodo trovato',
    );
    return '$_temp0';
  }

  @override
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Altri $count file .yaml o .md, che verranno anch\'essi sincronizzati',
      one: '$count altro file .yaml o .md, che verrà anch\'esso sincronizzato',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'Questa cartella è vuota.';

  @override
  String get webDavFolderMissing => 'Questa cartella non esiste ancora.';

  @override
  String get webDavFormCreateFolder => 'Crea cartella';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan non è riuscito a rimuovere i suoi file di prova $names. Puoi eliminarli.',
      one:
          'FlatPlan non è riuscito a rimuovere il suo file di prova $names. Puoi eliminarlo.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'La password per l\'app è salvata.';

  @override
  String get webDavFormReplacePassword => 'Sostituisci password';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'Impossibile leggere la password salvata: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'Per usare un\'altra cartella, crea un nuovo archivio.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'Il server continua a fornire una versione non affidabile di $name, spesso perché il suo orologio è indietro. FlatPlan riproverà più tardi.';
  }

  @override
  String get webDavFormCheckFolder => 'Controlla cartella';

  @override
  String get webDavFormMarkerFound =>
      'La cartella contiene il file marcatore di questo archivio.';

  @override
  String get webDavFormMarkerMissing =>
      'La cartella non contiene il file marcatore di questo archivio.';

  @override
  String get webDavFormUseFolder => 'Usa questa cartella per questo archivio';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan confronterà ogni file di questo archivio con questa cartella: i file presenti solo su un lato verranno copiati sull\'altro e, dove ci sono differenze, verranno conservate entrambe le versioni.';

  @override
  String get webDavFormFolderTaken =>
      'Salvando, questa cartella torna a essere la cartella dell\'archivio.';
}
