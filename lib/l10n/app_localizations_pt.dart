// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get languageName => 'Português (Brasil)';

  @override
  String get shellNavToday => 'Hoje';

  @override
  String get shellNavStats => 'Estatísticas';

  @override
  String get shellNextPeriod => 'Próximo período';

  @override
  String get shellNavSettings => 'Configurações';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsVaultTitle => 'Fichário';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Erro ao abrir o fichário: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return 'Fichário: $kind';
  }

  @override
  String get settingsVaultHint =>
      'Um fichário é uma pasta com arquivos de período. Troque de fichário ou gerencie seus fichários na parte inferior da barra lateral.';

  @override
  String get settingsManageVaults => 'Gerenciar fichários';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'Sistema ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'O FlatPlan segue o idioma do sistema, a menos que você escolha um aqui.';

  @override
  String get settingsAiTitle => 'Dados para análises com IA';

  @override
  String get settingsAiStatsToggle => 'Gerar estatísticas do período atual';

  @override
  String get settingsAiStatsHint =>
      'A cada alteração, grava as estatísticas do momento em current_stats.md, junto aos seus arquivos de período, prontas para uma IA analisar seus gastos. Ao desativar, o arquivo é excluído.';

  @override
  String get settingsTrackingTitle => 'Acompanhamento ativo';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Período atual: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Moeda principal: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Total de categorias: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'Nenhum período ativo encontrado.';

  @override
  String get settingsNoPeriodHint =>
      'Para começar o acompanhamento, você precisa gerar ou carregar um modelo de período.';

  @override
  String get settingsAboutTitle => 'Sobre';

  @override
  String get settingsAboutDescription =>
      'O FlatPlan é um aplicativo de orçamento que prioriza os dados no seu dispositivo.';

  @override
  String settingsVersion({required String version}) {
    return 'Versão: $version';
  }

  @override
  String get settingsLicenses => 'Licenças de código aberto';

  @override
  String get dashboardGreetingMorning => 'Bom dia';

  @override
  String get dashboardGreetingAfternoon => 'Boa tarde';

  @override
  String get dashboardGreetingEvening => 'Boa noite';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Última alteração em $date';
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
      other: '$count dias restantes',
      one: '$count dia restante',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Ações do período';

  @override
  String get dashboardEditPeriod => 'Editar período';

  @override
  String get dashboardManageCategories => 'Gerenciar categorias';

  @override
  String get dashboardBudgetTitle => 'Orçamento total (previsto)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return 'de $amount';
  }

  @override
  String get dashboardBudgetTooltip =>
      'O total das suas despesas planejadas em comparação com as suas receitas planejadas. As cores indicam a margem de segurança do orçamento previsto.';

  @override
  String get dashboardSpentTitle => 'Total gasto (realizado)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return 'frente a $amount de receitas';
  }

  @override
  String get dashboardSpentTooltip =>
      'O total que você realmente gastou até agora em comparação com as receitas efetivamente recebidas. As cores indicam a margem de segurança atual dos seus gastos.';

  @override
  String get dashboardOverBudgetTitle => 'Acima do orçamento';

  @override
  String get dashboardOverBudgetNone => 'todas as categorias dentro do limite';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$over de $total categorias acima do limite',
      one: '$over de $total categoria acima do limite',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'Quanto você passou do previsto: a soma do que foi gasto em cada categoria além do limite dela. As categorias que ainda estão abaixo do limite não compensam esse valor, então este é o dinheiro que você teve que conseguir além do previsto.';

  @override
  String get dashboardFreeMoneyTitle => 'Saldo livre';

  @override
  String get dashboardFreeMoneySubtitle =>
      'receitas realizadas – despesas previstas';

  @override
  String get dashboardFreeMoneyTooltip =>
      'O saldo realmente livre que você tem disponível neste momento. É calculado como as receitas efetivamente recebidas menos o total das despesas planejadas para o período.';

  @override
  String get dashboardSectionMandatory => 'Despesas obrigatórias';

  @override
  String get dashboardSectionOptional => 'Despesas opcionais';

  @override
  String get dashboardSectionIncomes => 'Receitas';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'cerca de uma compra a cada $days dias',
      one: 'cerca de uma compra a cada $days dia',
    );
    return 'geralmente $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'média de $rate/dia — rumo a $overshoot acima do orçamento';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'média de $rate/dia — dentro do orçamento';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'média de $average/dia (previsto: $planned/dia)';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'média de $average/dia';
  }

  @override
  String get dashboardSyncAttention => 'A sincronização requer sua atenção.';

  @override
  String get dashboardWelcomeTitle => 'Boas-vindas ao FlatPlan';

  @override
  String get dashboardNoPeriod =>
      'Nenhum período de acompanhamento ativo encontrado.';

  @override
  String get dashboardCreateFirstPeriod => 'Criar primeiro período';

  @override
  String get dashboardVaultUnavailable => 'Fichário indisponível';

  @override
  String get dashboardOpenVaultSettings => 'Abrir configurações do fichário';

  @override
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit =>
      'As despesas planejadas ultrapassam o limite';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return '$amount / dia restante';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount por compra sem estourar o limite';
  }

  @override
  String get categoryTilePlannedCompleted => 'Despesa planejada: concluída';

  @override
  String get categoryTilePlannedPending => 'Despesa planejada: pendente';

  @override
  String get categoryTilePlannedOverdue => 'Despesa planejada: vencida';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos de período não puderam ser lidos',
      one: '$count arquivo de período não pôde ser lido',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'Ver detalhes';

  @override
  String get periodLoadListHint =>
      'Estes arquivos estão na pasta dos períodos, mas não puderam ser lidos. Eles permanecem intactos — corrija-os ou remova-os e reinicie o aplicativo.';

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
    return 'linha $line, coluna $column: $detail';
  }

  @override
  String get periodLoadNotAMapping => 'o nível superior não é um mapeamento';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'linha $line: campo “$field” ausente';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'linha $line: campo “$field” inválido: $detail';
  }

  @override
  String get tagChipNoComment => 'Sem comentário';

  @override
  String get topTagsTitle => 'Principais tags';

  @override
  String get topTagsTooltip =>
      'Gastos por #tag nos comentários dos pagamentos: neste período e no total de todos os períodos. Um pagamento com várias tags conta por inteiro em cada uma delas.';

  @override
  String get topTagsPeriodColumn => 'período';

  @override
  String get topTagsTotalColumn => 'total';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonAdd => 'Adicionar';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Digite um número. Ex.: $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Erro: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Período não encontrado.';

  @override
  String get categoryDetailCategoryNotFound => 'Categoria não encontrada.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Gasto: $spent / Limite: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Recebido: $received / Previsto: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'A mais: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Restante: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'pago $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'recebido $amount';
  }

  @override
  String get categoryDetailEdit => 'Editar';

  @override
  String get categoryDetailRemove => 'Excluir';

  @override
  String get categoryDetailRemovePlannedTitle => 'Excluir despesa planejada?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'Isso excluirá “$description” e o pagamento registrado vinculado, se houver.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Excluir receita';

  @override
  String get categoryDetailRemoveExpense => 'Excluir despesa';

  @override
  String get categoryDetailAmountLabel => 'Valor';

  @override
  String get categoryDetailCommentLabel =>
      'Comentário / Estabelecimento (opcional)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Receitas planejadas';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Despesas planejadas';

  @override
  String get categoryDetailActualIncomeTitle => 'Receitas realizadas';

  @override
  String get categoryDetailActualSpendingTitle => 'Despesas realizadas';

  @override
  String get categoryDetailNoPlannedIncomes => 'Nenhuma receita planejada.';

  @override
  String get categoryDetailNoPlannedExpenses => 'Nenhuma despesa planejada.';

  @override
  String get categoryDetailNoActualIncome => 'Nenhuma receita realizada ainda.';

  @override
  String get categoryDetailNoActualSpending =>
      'Nenhuma despesa realizada ainda.';

  @override
  String get budgetScalePerDayLeft => 'por dia restante';

  @override
  String get budgetScaleAveragedPerDay => 'média por dia';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return 'previsto: $amount / dia';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount / dia';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount acima do limite';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Com base nos seus últimos $count períodos.',
      one: 'Com base em $count período anterior.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'por compra sem estourar o limite';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'compra habitual de $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'compra típica';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'Limite $amount';
  }

  @override
  String get budgetScaleBudgetRow => 'Orçamento';

  @override
  String get budgetScaleForecastRow => 'Previsão';

  @override
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  }) {
    return 'No ritmo do período anterior, $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return '$amount acima do orçamento';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return '$amount abaixo do limite';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Gasto $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Os pequenos gastos consumiram até $share% do orçamento nos seus últimos $count períodos.',
      one:
          'Os pequenos gastos consumiram até $share% do orçamento em $count período anterior.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Pequenos gastos $amount · $share% do limite';
  }

  @override
  String get budgetScaleReserveUsedUp =>
      'Reserva para pequenos gastos esgotada';

  @override
  String budgetScaleShops({
    required String amount,
    required String trips,
    required String basket,
    required String cadence,
  }) {
    return 'Compras $amount = $trips × $basket · $cadence';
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
      other: 'a cada $daysString dias',
      one: 'a cada $daysString dia',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'Restante $amount';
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
      other: '$purchases compras anteriores',
      one: '$purchases compra anterior',
    );
    return 'Restante $amount ≈ $count × $typical · com base em $_temp0';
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
      other: '$purchases compras anteriores',
      one: '$purchases compra anterior',
    );
    return 'Restante $amount < 1 × $typical · com base em $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Marcar como pago';

  @override
  String get plannedPaymentTitleReceived => 'Marcar como recebido';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Planejado: $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Valor pago';

  @override
  String get plannedPaymentAmountReceived => 'Valor recebido';

  @override
  String get plannedPaymentConfirmPaid => 'Marcar como pago';

  @override
  String get plannedPaymentConfirmReceived => 'Marcar como recebido';

  @override
  String get categoryEditorBackTooltip => 'Voltar ao período';

  @override
  String get categoryEditorTitle => 'Gerenciar categorias';

  @override
  String get categoryEditorAddCategory => 'Adicionar categoria';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorias configuradas',
      one: '$count categoria configurada',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'Nenhuma categoria ainda';

  @override
  String get categoryEditorEmptyHint =>
      'Selecione “Adicionar categoria” para começar.';

  @override
  String get categoryEditorDeleteTitle => 'Excluir categoria';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return 'Tem certeza de que deseja excluir “$name”? Todas as despesas planejadas e registradas nesta categoria serão perdidas.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return 'Tem certeza de que deseja excluir “$name”? Todas as receitas planejadas e registradas nesta categoria serão perdidas.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Excluir';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'Categoria “$name” excluída';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Obrigatória';

  @override
  String get categoryEditorBadgeOptional => 'Opcional';

  @override
  String get categoryEditorBadgeIncome => 'Receita';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return 'Limite: $amount';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return 'Previsto: $amount';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'Orçamento diário ativado';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count despesas planejadas',
      one: '$count despesa planejada',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count receitas planejadas',
      one: '$count receita planejada',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Excluir categoria';

  @override
  String get categoryDialogTitleEdit => 'Editar categoria';

  @override
  String get categoryDialogTitleNew => 'Nova categoria';

  @override
  String get categoryDialogNameLabel => 'Nome da categoria';

  @override
  String get categoryDialogNameHint => 'Ex.: Supermercado, Aluguel';

  @override
  String get categoryDialogDescriptionLabel => 'Descrição (opcional)';

  @override
  String get categoryDialogLimitLabel => 'Limite de gastos (opcional)';

  @override
  String get categoryDialogExpectedLabel => 'Valor previsto (opcional)';

  @override
  String get categoryDialogLimitHint => 'Ex.: 500,00';

  @override
  String get categoryDialogTypeLabel => 'Tipo de categoria';

  @override
  String get categoryDialogTypeMandatory => 'Despesa obrigatória';

  @override
  String get categoryDialogTypeOptional => 'Despesa opcional';

  @override
  String get categoryDialogTypeIncome => 'Receita';

  @override
  String get categoryDialogDailyAllowance => 'Orçamento diário';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Mostrar o orçamento restante por dia para esta categoria.';

  @override
  String get categoryDialogThresholdLabel =>
      'Valor mínimo de uma compra grande';

  @override
  String get categoryDialogThresholdHelper =>
      'Valores iguais ou superiores a este contam como uma compra; os inferiores, como pequenos gastos do dia a dia. Deixe em branco para não ver a recomendação por compra.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Sugestão com base no seu histórico: $amount — valores iguais ou superiores a este contam como uma compra; os inferiores, como pequenos gastos do dia a dia. Deixe em branco para não ver a recomendação por compra.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'Categoria “$name” atualizada';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'This category was removed elsewhere, so the change was not applied';

  @override
  String categoryDialogAdded({required String name}) {
    return 'Categoria “$name” adicionada';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Período “$name” criado.';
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
    return 'Transição para $name concluída.';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'Período “$name” atualizado.';
  }

  @override
  String get periodDialogStartDate => 'Data de início:';

  @override
  String get periodDialogEditTitle => 'Editar período';

  @override
  String get periodDialogNameLabel => 'Nome do período';

  @override
  String get periodDialogEditPreviousEnds =>
      'O período anterior terminará na véspera desta data de início.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'Isso muda a posição do período em relação a $names. Os períodos seguem a ordem das datas de início, então a ordem na barra lateral e o período atual podem ser alterados.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '“$name”';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest e $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'Criar primeiro período';

  @override
  String get periodDialogCreateFirstNameLabel =>
      'Nome do período (ex.: fevereiro de 2026)';

  @override
  String get periodDialogCurrencyLabel => 'Moeda principal (ex.: EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'A data de término é calculada automaticamente: 30 dias a partir do início ou até o começo do próximo período.';

  @override
  String get periodDialogCreateConfirm => 'Criar';

  @override
  String get periodDialogGenerateTitle => 'Gerar próximo período';

  @override
  String get periodDialogGenerateNameLabel =>
      'Nome do novo período (ex.: março de 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'As categorias e os pagamentos planejados recorrentes são transferidos de “$template”. Os pagamentos avulsos e os gastos realizados, não.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'O período anterior terminará automaticamente na véspera desta data de início.';

  @override
  String get periodDialogGenerateConfirm => 'Gerar';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': 'dia $day de cada mês',
      'two': 'dia $day de cada mês',
      'few': 'dia $day de cada mês',
      'other': 'dia $day de cada mês',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Editar despesa planejada';

  @override
  String get plannedExpenseTitleNew => 'Nova despesa planejada';

  @override
  String get plannedExpenseDescriptionLabel => 'Descrição';

  @override
  String get plannedExpenseDescriptionHint => 'Ex.: Aluguel, Seguro';

  @override
  String get plannedExpenseAmountLabel => 'Valor';

  @override
  String get plannedExpenseAmountHint => 'Ex.: 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Vencimento';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'Dia do mês';

  @override
  String get plannedExpenseDueTypeExact => 'Data exata';

  @override
  String get plannedExpenseDayLabel => 'Dia (1-31)';

  @override
  String get plannedExpenseDateLabel => 'Data';

  @override
  String get plannedExpenseDatePlaceholder => 'Selecione uma data';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'Despesa planejada “$description” atualizada';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Despesa planejada “$description” adicionada';
  }

  @override
  String get statsTitle => 'Estatísticas';

  @override
  String get statsNoPeriods => 'Ainda não há períodos para mostrar no gráfico.';

  @override
  String get statsAllPeriods => 'Todos os períodos';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Intervalo de períodos';

  @override
  String get statsRangeFromTo => 'De – até';

  @override
  String get statsRangeApply => 'Aplicar';

  @override
  String get statsSubjectAll => 'Tudo (gasto e recebido)';

  @override
  String get statsGroupTotals => 'TOTAIS';

  @override
  String get statsGroupExpenses => 'DESPESAS';

  @override
  String get statsGroupIncome => 'RECEITAS';

  @override
  String get statsGroupTags => 'TAGS';

  @override
  String get statsSearchHint => 'Buscar…';

  @override
  String get statsLineSpent => 'Gasto';

  @override
  String get statsLineEarned => 'Recebido';

  @override
  String get statsNoPeriodsInRange => 'Nenhum período neste intervalo.';

  @override
  String get statsNothingRecorded =>
      'Nada registrado para estes itens neste intervalo.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagamentos',
      one: '$count pagamento',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'Nada registrado neste período.';

  @override
  String get statsPaymentsClose => 'Fechar';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'limite  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return 'A conexão segura com $host falhou: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$host não respondeu em $seconds s.',
      one: '$host não respondeu em $seconds s.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return 'Não foi possível conectar a $host: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return '$host respondeu com $status; uma nova tentativa será feita mais tarde.';
  }

  @override
  String get syncProblemRateLimited =>
      'O GitHub pediu que o FlatPlan reduzisse o ritmo; uma nova tentativa será feita mais tarde.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'O GitLab rejeitou o token. Substitua-o nas configurações do fichário.',
      'github':
          'O GitHub rejeitou o token. Substitua-o nas configurações do fichário.',
      'other':
          'O servidor rejeitou o token. Substitua-o nas configurações do fichário.',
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
          'O GitLab rejeitou o token: $reason. Substitua-o nas configurações do fichário.',
      'github':
          'O GitHub rejeitou o token: $reason. Substitua-o nas configurações do fichário.',
      'other':
          'O servidor rejeitou o token: $reason. Substitua-o nas configurações do fichário.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return 'O certificado de $host não é confiável ou mudou. Confie nele nas configurações do fichário.';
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
      'gitlab': 'Resposta inesperada do GitLab: $detail',
      'github': 'Resposta inesperada do GitHub: $detail',
      'other': 'Resposta inesperada do servidor: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'O GitLab não retornou um ID de blob para $path';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'O GitHub redireciona para $location.',
      'other': 'O servidor redireciona para $location.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRedirectedNoLocation({
    required String provider,
    required int status,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'O GitHub respondeu com HTTP $status sem informar o destino.',
      'other': 'O servidor respondeu com HTTP $status sem informar o destino.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return '$repository foi renomeado para $newName. Crie um novo fichário para ele.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return '$repository foi movido. Crie um novo fichário para ele.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'O repositório $repository não foi encontrado, ou o token não tem acesso a ele. Ele pode ter sido renomeado ou excluído.',
      'other':
          'O repositório $repository não foi encontrado. Ele pode ter sido renomeado ou excluído.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return '$repository não é mais o repositório com o qual este fichário foi criado. Crie um novo fichário.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return '$repository está arquivado no GitHub, então não é possível fazer push para ele.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return 'O branch “$branch” não foi encontrado em $repository.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '“$path” é um arquivo, não uma pasta.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'O GitHub listou “$folder” apenas em parte, então o FlatPlan não vai sincronizar essa pasta.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'O GitLab recusou o push para “$branch”: $detail. Use outro branch ou um token com a função Maintainer.',
      'github':
          'O GitHub recusou o push para “$branch”: $detail. Verifique se o token tem Contents: Read and write e se o branch não está protegido.',
      'other':
          'O servidor recusou o push para “$branch”: $detail. Verifique se o token tem write:repository e se o branch não está protegido.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'Os arquivos remotos continuaram mudando durante a sincronização; uma nova tentativa será feita mais tarde.';

  @override
  String get syncProblemUnknown => 'Algo deu errado.';

  @override
  String get syncStatusSyncing => 'Sincronizando…';

  @override
  String get syncStatusOffline => 'Sem conexão';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações pendentes',
      one: '$count alteração pendente',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Falha na sincronização';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Falha na sincronização: $problem';
  }

  @override
  String get syncStatusNever => 'Ainda não sincronizado';

  @override
  String get syncStatusSyncedNow => 'Sincronizado agora mesmo';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Sincronizado há $minutes min',
      one: 'Sincronizado há $minutes min',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Sincronizado há $hours h',
      one: 'Sincronizado há $hours h',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Sincronizado há $days d',
      one: 'Sincronizado há $days d',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Requer atenção';

  @override
  String get vaultSwitcherTooltip => 'Trocar de fichário';

  @override
  String get vaultSwitcherManage => 'Gerenciar fichários…';

  @override
  String get vaultsDefaultName => 'Meu orçamento';

  @override
  String get vaultsLastNotRemovable =>
      'O último fichário não pode ser removido.';

  @override
  String get vaultAccessKindUnsupported =>
      'Este tipo de fichário não é compatível com esta versão.';

  @override
  String get vaultAccessSecretMissing =>
      'Faça login neste fichário novamente nas configurações dele.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'A pasta “$path” não foi encontrada. Escolha-a novamente nas configurações do fichário.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'O FlatPlan não conseguiu abrir “$path”: o acesso foi negado. Escolha a pasta novamente nas configurações do fichário.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'O FlatPlan não conseguiu abrir “$path” ($detail). Escolha a pasta novamente nas configurações do fichário.';
  }

  @override
  String get vaultAccessOpenFailed => 'Não foi possível abrir este fichário.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'Não foi possível abrir este fichário: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'Não foi possível ler sua lista de fichários. Ela foi movida para $file e uma nova lista foi criada. Seus arquivos de período não foram alterados.';
  }

  @override
  String get vaultBannerDismiss => 'Dispensar';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alterações aguardam sincronização.',
      one: '$count alteração aguarda sincronização.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Abrir configurações do fichário';

  @override
  String vaultRemoveTitle({required String name}) {
    return 'Remover “$name”?';
  }

  @override
  String get vaultRemoveBody =>
      'O FlatPlan vai esquecer este fichário. Seus arquivos não serão excluídos.';

  @override
  String get vaultRemoveConfirm => 'Remover';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return 'Não foi possível remover “$name”: $detail';
  }

  @override
  String get vaultRemoveAction => 'Remover';

  @override
  String get vaultListTitle => 'Fichários';

  @override
  String get vaultListNewVault => 'Novo fichário';

  @override
  String get vaultListCurrent => 'Atual';

  @override
  String get vaultListNeedsAttention => 'Requer atenção';

  @override
  String get vaultListSyncNow => 'Sincronizar agora';

  @override
  String get vaultListEdit => 'Editar';

  @override
  String get vaultKindLocal => 'Pasta local';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'Não compatível ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'O token expirou em $date';
  }

  @override
  String get vaultKindTokenExpiresToday => 'O token expira hoje';

  @override
  String get vaultKindTokenExpiresTomorrow => 'O token expira amanhã';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'O token expira em $days dias',
      one: 'O token expira em $days dia',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'O token expira em $date';
  }

  @override
  String get vaultFormTitleNew => 'Novo fichário';

  @override
  String get vaultFormTitleEdit => 'Editar fichário';

  @override
  String get vaultFormMissing => 'Este fichário não existe mais.';

  @override
  String get vaultFormUnsupported =>
      'Este tipo de fichário não é compatível com esta versão. Atualize o FlatPlan para abri-lo.';

  @override
  String get vaultFormSelectFolder => 'Selecionar pasta do fichário';

  @override
  String get vaultFormFolderDefault =>
      'Armazenado dentro do aplicativo até você escolher uma pasta.';

  @override
  String get vaultFormChooseFolder => 'Escolher pasta…';

  @override
  String get vaultFormStoredOnDevice =>
      'Este fichário está armazenado dentro do aplicativo neste dispositivo.';

  @override
  String get connectAddressMissing =>
      'Informe primeiro o endereço do servidor.';

  @override
  String get connectTokenMissing => 'Informe primeiro um token de acesso.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'O GitLab rejeitou este token. Verifique-o e tente novamente.',
      'github': 'O GitHub rejeitou este token. Verifique-o e tente novamente.',
      'other': 'O servidor rejeitou este token. Verifique-o e tente novamente.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'Você pode ler este repositório, mas não fazer push para ele.';

  @override
  String get connectRepositoryArchived =>
      'Este repositório está arquivado, então não é possível fazer push para ele.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Este token pode ler, mas não gravar. Crie um token com Contents: Read and write.',
      'other':
          'Este token pode ler, mas não gravar. Crie um token com Repository: Read and Write.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'Este token classic não tem acesso a repositórios privados. Crie um token fine-grained com o botão abaixo.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'Este token legacy precisa do escopo “api”. Crie um novo token com esse escopo ou um token fine-grained com as permissões listadas abaixo.';

  @override
  String connectNoGiteaApi({required String address}) {
    return 'Nenhuma API do Gitea ou do Forgejo foi encontrada em $address. Verifique o endereço.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'O servidor redireciona para $server. Use esse endereço em vez do atual.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'Este servidor usa a versão $version; o FlatPlan precisa do Gitea ou do Forgejo 1.$minimumMinor ou mais recente.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return '$host respondeu com $status. Tente novamente em instantes.';
  }

  @override
  String get connectRemoteRateLimited =>
      'O GitHub pediu que o FlatPlan reduzisse o ritmo. Tente novamente em instantes.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Erro inesperado: $detail';
  }

  @override
  String get connectFolderChecking => 'Verificando a pasta…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos de período encontrados',
      one: '$count arquivo de período encontrado',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'Ainda não há arquivos de período aqui; eles serão criados na primeira sincronização';

  @override
  String get connectFolderMissing =>
      'Pasta não encontrada; ela será criada na primeira sincronização';

  @override
  String get connectFolderNewRepository =>
      'Repositório novo; o branch será criado na primeira sincronização';

  @override
  String get connectFolderUnreadable => 'Não foi possível ler a pasta';

  @override
  String get connectListHintPublicRepository =>
      'Repositório público? Cole owner/repo.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'Este token não tem repositórios privados. Escolha um em “Repository access” ao criar o token ou cole owner/repo.';

  @override
  String get remoteFormConnect => 'Conectar';

  @override
  String get remoteFormTokenStored => 'Token armazenado';

  @override
  String get remoteFormReplaceToken => 'Substituir token';

  @override
  String get remoteFormConnected => 'Conectado';

  @override
  String get remoteFormTokenVerified => 'Token verificado';

  @override
  String get remoteFormHttpAllowed =>
      'http:// é permitido para servidores internos.';

  @override
  String get remoteFormTokenHelpTitle => 'Como criar um token';

  @override
  String get remoteFormStepToken => 'Token';

  @override
  String get remoteFormStepRepository => 'Repositório';

  @override
  String get remoteFormStepLocation => 'Localização';

  @override
  String get remoteFormLocation => 'Localização';

  @override
  String get remoteFormChangeLocationHint =>
      'Para usar outro repositório ou outra pasta, crie um novo fichário.';

  @override
  String get remoteFormTrustedCertificate => 'Certificado confiável';

  @override
  String get remoteFormTrustAgain => 'Confiar novamente';

  @override
  String get remoteFormBranch => 'Branch';

  @override
  String get remoteFormBranchWillBeCreated =>
      'Será criado na primeira sincronização';

  @override
  String get remoteFormRepository => 'Repositório';

  @override
  String get remoteFormFolder => 'Pasta';

  @override
  String get remoteFormFolderHelper =>
      'Se ficar em branco, será usada a raiz do repositório.';

  @override
  String get vaultFormName => 'Nome';

  @override
  String get vaultFormNameRequired => 'Dê um nome ao fichário.';

  @override
  String get vaultFormCreateVault => 'Criar fichário';

  @override
  String get remoteFormBack => 'Voltar';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'Não foi possível salvar o fichário: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'Não foi possível ler o token armazenado: $detail';
  }

  @override
  String get remoteFormTrustTitle => 'Confiar neste certificado?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return '$host apresentou um certificado em que o seu sistema não confia.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Titular: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Somente este certificado específico será aceito. Compare a impressão digital com a do seu servidor antes de confiar nele.';

  @override
  String get remoteFormTrustConfirm => 'Confiar';

  @override
  String get gitlabFormSelfHosted => 'Instância auto-hospedada';

  @override
  String get gitlabFormInstanceUrl => 'URL da instância';

  @override
  String get gitlabFormProject => 'Projeto';

  @override
  String get gitlabFormProjectHint =>
      'Digite um nome para buscar ou cole group/repo';

  @override
  String get gitlabFormAvatarsForbidden =>
      'Para mostrar os logotipos dos projetos, o token precisa da permissão Avatar: Read; no lugar deles, aparecem as iniciais.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (recomendado)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. Em “Group and project access”, escolha o repositório do fichário e conceda Project: Read, Branch: Read, Repository: Read e Commit: Create; adicione Avatar: Read para ver os logotipos dos projetos. Na aba User, conceda Project: Read. Disponível em todos os planos a partir do GitLab 19.2.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Escopo “api”. Necessário em instâncias anteriores ao GitLab 18.10. Os administradores podem bloquear tokens legacy a partir de uma data definida por eles; nesse caso, o GitLab responde com as permissões fine-grained que devem ser usadas no lugar.';

  @override
  String get giteaFormServerUrl => 'URL do servidor';

  @override
  String get giteaFormToken => 'Token de acesso';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'Conectado a $server';
  }

  @override
  String get giteaFormRepositoryHint =>
      'Digite um nome para buscar ou cole owner/repo';

  @override
  String get giteaFormPublicRepositoryHint =>
      'Repositório público? Digite o nome dele ou cole owner/repo.';

  @override
  String get giteaFormTokenHelp =>
      'Em User settings → Applications, gere um novo token. Dê um nome a ele, defina “Repository and organization access” como “All” (ou, se o servidor oferecer essa opção, escolha os repositórios de que o fichário precisa) e defina a permissão “repository” como leitura e gravação. Nada mais é necessário. O token é exibido uma única vez; copie-o antes de sair da página.';

  @override
  String get githubFormCreateToken => 'Criar um token no GitHub';

  @override
  String get githubFormConnected => 'Conectado ao GitHub';

  @override
  String get githubFormRepositoryHint => 'Filtre pelo nome ou cole owner/repo';

  @override
  String get githubFormTokenHelpTitle => 'Do que o token precisa';

  @override
  String get githubFormTokenHelp =>
      'Em “Repository access”, escolha “Only select repositories” e selecione o repositório do seu orçamento. “Contents: Read and write” já está definido. Você pode alterar a validade, até “No expiration”. Clique em “Generate token” e cole o token aqui: o GitHub o exibe apenas uma vez.';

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
    return 'Etapa $number de $count: $label';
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
