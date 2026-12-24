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
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit =>
      'Le spese pianificate superano il limite';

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
      'This category was removed elsewhere, so the change was not applied';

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
    return 'Period \"$name\" was not created: $reason';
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
  String get plannedExpenseTitleNew => 'Nuova spesa pianificata';

  @override
  String get plannedExpenseDescriptionLabel => 'Descrizione';

  @override
  String get plannedExpenseDescriptionHint => 'ad es. Affitto, Assicurazione';

  @override
  String get plannedExpenseAmountLabel => 'Importo';

  @override
  String get plannedExpenseAmountHint => 'ad es. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Scadenza';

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
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Spesa pianificata «$description» aggiunta';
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
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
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
    return 'Passo $number di $count: $label';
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
