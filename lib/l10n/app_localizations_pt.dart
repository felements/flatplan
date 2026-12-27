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
  String get dashboardCheckAgain => 'Verificar novamente';

  @override
  String get dashboardEmptyFolderHint =>
      'Se você esvaziou a pasta de propósito, o FlatPlan pode recomeçar do zero nela.';

  @override
  String get dashboardUseEmptyFolder => 'Usar esta pasta como está';

  @override
  String get commonPlannedExceedsLimit =>
      'As despesas planejadas ultrapassam o limite';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'As receitas planejadas ultrapassam o valor previsto';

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
  String get categoryTilePlannedIncomeReceived => 'Receita planejada: recebida';

  @override
  String get categoryTilePlannedIncomePending => 'Receita planejada: pendente';

  @override
  String get categoryTilePlannedIncomeOverdue => 'Receita planejada: vencida';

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
      other: 'Há $count cópias de arquivos de período no fichário',
      one: 'Há $count cópia de um arquivo de período no fichário',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'Ver cópias';

  @override
  String get periodCopyListHintLocal =>
      'Cada um destes arquivos contém uma segunda versão de um período: ela foi criada por um programa de sincronização ou pelo FlatPlan quando o período foi alterado em dois lugares ao mesmo tempo. O FlatPlan mostra o período a partir do arquivo principal e nunca exclui uma cópia. Compare cada cópia com o período, insira no FlatPlan o que estiver faltando e depois exclua a cópia que está na pasta do fichário.';

  @override
  String get periodCopyListHintRemote =>
      'Cada um destes arquivos contém uma segunda versão de um período: ela foi criada pelo FlatPlan quando o período foi alterado em dois lugares ao mesmo tempo. O FlatPlan mostra o período a partir do arquivo principal e nunca exclui uma cópia. Compare cada cópia com o período, insira no FlatPlan o que estiver faltando e depois exclua a cópia que está na pasta do fichário no servidor: o FlatPlan a removerá deste dispositivo na próxima sincronização.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Cópia de “$period”, alterada em $copyChanged · o FlatPlan mostra $mainFile, alterado em $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Contém os mesmos dados que o período: você pode excluí-la.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'As alterações em “$period” ainda não foram salvas: $reason. O FlatPlan guarda essas alterações e vai salvá-las quando for possível.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'a pasta “$path” do fichário não foi encontrada';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'a pasta “$path” do fichário não contém mais arquivos de período';
  }

  @override
  String get periodSaveReasonVaultUnavailable =>
      'não é possível abrir o fichário';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return 'O período “$period” também foi alterado em outro lugar. Sua versão foi salva; a outra foi mantida em $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return 'O período “$period” foi alterado em outro lugar mais recentemente, e é essa versão que está sendo exibida. Sua alteração foi mantida em $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return 'Não foi possível ler $mainFile ou o arquivo não parava de mudar, então sua alteração em “$period” foi salva em outro arquivo: $file.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Ainda não foi possível salvar as alterações em “$period”: $reason. O FlatPlan guarda essas alterações e tentará novamente.';
  }

  @override
  String get periodSaveNotResponding =>
      'A pasta do fichário não está respondendo. O FlatPlan guarda suas alterações e vai salvá-las quando a pasta voltar a responder.';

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
  String get categoryDetailRemovePlannedIncomeTitle =>
      'Excluir receita planejada?';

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
  String get categoryDetailIncomeCommentLabel =>
      'Comentário / Origem (opcional)';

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
      'Esta categoria foi excluída em outro lugar, então a alteração não foi aplicada';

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
    return 'O período “$name” não foi criado: $reason';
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
  String get plannedIncomeTitleEdit => 'Editar receita planejada';

  @override
  String get plannedExpenseTitleNew => 'Nova despesa planejada';

  @override
  String get plannedIncomeTitleNew => 'Nova receita planejada';

  @override
  String get plannedExpenseDescriptionLabel => 'Descrição';

  @override
  String get plannedExpenseDescriptionHint => 'Ex.: Aluguel, Seguro';

  @override
  String get plannedIncomeDescriptionHint => 'Ex.: Salário, Bônus';

  @override
  String get plannedExpenseAmountLabel => 'Valor';

  @override
  String get plannedExpenseAmountHint => 'Ex.: 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Vencimento';

  @override
  String get plannedIncomeDueDateTitle => 'Data prevista';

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
  String plannedIncomeUpdated({required String description}) {
    return 'Receita planejada “$description” atualizada';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'Esta despesa planejada foi excluída em outro lugar, então a alteração não foi aplicada';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'Esta receita planejada foi excluída em outro lugar, então a alteração não foi aplicada';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Despesa planejada “$description” adicionada';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'Receita planejada “$description” adicionada';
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
  String statsChartTooltipExpected({required String amount}) {
    return 'previsto  $amount';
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
    return 'A pasta “$path” do fichário não contém mais arquivos de período. Se ela estiver em um disco ou em um compartilhamento de rede, conecte-o novamente.';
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
    return 'O servidor S3 não reconhece a chave de acesso $accessKeyId. Substitua-a nas configurações do fichário.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'O servidor S3 não aceitou a assinatura da chave de acesso $accessKeyId: a chave secreta está incorreta ou um proxy altera as solicitações. Verifique a chave nas configurações do fichário.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'A chave de acesso não tem permissão para listar o conteúdo de $location. Conceda essa permissão a ela ou verifique a chave nas configurações do fichário.',
      'read':
          'A chave de acesso não tem permissão para ler $location. Conceda essa permissão a ela ou verifique a chave nas configurações do fichário.',
      'write':
          'A chave de acesso não tem permissão para gravar em $location. Conceda essa permissão a ela ou verifique a chave nas configurações do fichário.',
      'other':
          'A chave de acesso não tem permissão para excluir $location. Conceda essa permissão a ela ou verifique a chave nas configurações do fichário.',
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
          'A chave de acesso não tem permissão para listar o conteúdo de $location ($detail). Conceda essa permissão a ela ou verifique a chave nas configurações do fichário.',
      'read':
          'A chave de acesso não tem permissão para ler $location ($detail). Conceda essa permissão a ela ou verifique a chave nas configurações do fichário.',
      'write':
          'A chave de acesso não tem permissão para gravar em $location ($detail). Conceda essa permissão a ela ou verifique a chave nas configurações do fichário.',
      'other':
          'A chave de acesso não tem permissão para excluir $location ($detail). Conceda essa permissão a ela ou verifique a chave nas configurações do fichário.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'O bucket $bucket não foi encontrado. Ele pode ter sido excluído, ou a chave de acesso não consegue vê-lo.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'O bucket $bucket está na região $region. Crie um novo fichário com essa região e o endpoint dela.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'O servidor redireciona o bucket $bucket para outro endereço. Verifique o endpoint e a região e crie um novo fichário com os valores corretos.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return '$host recusou a solicitação porque o relógio deste dispositivo está errado. Corrija a data e a hora e sincronize novamente.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'O servidor listou o conteúdo de $location apenas em parte, então o FlatPlan não vai sincronizar essa pasta. Verifique o servidor ou use uma pasta com menos arquivos.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'O arquivo marcador .flatplan-vault não está mais em $location: a pasta foi esvaziada ou substituída, uma regra de ciclo de vida excluiu os arquivos dela, ou a chave agora vê outro bucket. O FlatPlan não vai sincronizar essa pasta, então nada é removido deste dispositivo. Desative qualquer regra de ciclo de vida que exclua os arquivos da pasta e depois crie um novo fichário para a pasta.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return '$location agora pertence a outro fichário: o arquivo marcador .flatplan-vault mudou. O FlatPlan não vai sincronizar essa pasta. Crie um novo fichário para ela.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return '$location tem $megabytes MB, mais do que qualquer arquivo gravado pelo FlatPlan. Mova o arquivo para fora da pasta do fichário.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return '$location não é um arquivo de texto, então não pode ser um arquivo de orçamento. Mova-o para fora da pasta do fichário.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'O servidor respondeu com $value em vez da lista de arquivos da pasta. Verifique o endpoint e o endereçamento.',
      'otherBucket':
          'O servidor listou o conteúdo do bucket $value em vez do bucket deste fichário. Verifique o endpoint e o endereçamento.',
      'otherPrefix':
          'O servidor listou o conteúdo de uma pasta ($value) diferente da solicitada.',
      'noTruncationFlag':
          'A lista enviada pelo servidor não informa se continua.',
      'entryIncomplete':
          'Na lista do servidor há um arquivo em que falta o nome, a versão ou o tamanho.',
      'subfolderIncomplete': 'Na lista do servidor há uma subpasta sem nome.',
      'keyOutsideFolder':
          'A lista do servidor contém $value, que está fora da pasta.',
      'probeObjectExists':
          'O servidor informa que já existe um arquivo de teste com um nome novo e aleatório, então não é possível confiar que ele impeça que um arquivo seja sobrescrito.',
      'other': 'Não é possível ler a resposta do servidor.',
    });
    return '$_temp0 O FlatPlan não sincroniza nada com base em uma resposta em que não pode confiar.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Informe primeiro o endpoint.',
      'region': 'Informe primeiro a região.',
      'bucket': 'Informe primeiro o nome do bucket.',
      'accessKeyId': 'Informe primeiro o ID da chave de acesso.',
      'secretAccessKey': 'Informe primeiro a chave de acesso secreta.',
      'other': 'Preencha primeiro todos os campos.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Informe o endpoint no formato https://host ou https://host:port, sem nada depois.',
      'region':
          'Uma região tem apenas letras, números, pontos, hifens e sublinhados, como eu-west-3.',
      'bucket':
          'O nome de um bucket tem apenas letras, números, pontos, hifens e sublinhados; . e .. sozinhos não são nomes válidos.',
      'folder':
          'Os nomes . e .. não são permitidos em nenhuma parte do caminho da pasta.',
      'accessKeyId': 'O ID da chave de acesso não tem espaços nem barras.',
      'other': 'Verifique este campo.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'A opção “Bucket no nome do host” coloca o nome do bucket antes do nome do host do servidor, o que não é possível com um endereço IP ou com localhost. Escolha “Bucket no caminho”.',
      'capitals':
          'A opção “Bucket no nome do host” coloca o nome do bucket em um nome de host, que não pode conter letras maiúsculas nem sublinhados. Escolha “Bucket no caminho”.',
      'other':
          'Se o nome do bucket contém pontos, com a opção “Bucket no nome do host” o endereço não corresponde ao certificado https do servidor. Escolha “Bucket no caminho”.',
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
          'O servidor não reconhece o ID da chave de acesso $accessKeyId. Verifique-o e tente novamente.',
      'other':
          'O servidor não aceitou a assinatura: a chave de acesso secreta não corresponde a $accessKeyId ou um proxy altera as solicitações. Verifique-a e tente novamente.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'A conexão segura com $host falhou ($detail). Se o servidor não usa https, digite o endpoint com http:// na frente.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'Esta chave pode ler a pasta, mas não gravar nela. Conceda a ela permissão para gravar e excluir objetos na pasta ou use outra chave.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'Esta chave pode ler a pasta, mas não gravar nela ($detail). Conceda a ela permissão para gravar e excluir objetos na pasta ou use outra chave.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'Esta chave pode gravar na pasta, mas não excluir os arquivos dela, e o FlatPlan precisa das duas permissões. O teste deixou na pasta um arquivo cujo nome começa com .flatplan-probe; o FlatPlan o ignora, e você pode excluí-lo.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'Esta chave pode gravar na pasta, mas não excluir os arquivos dela ($detail), e o FlatPlan precisa das duas permissões. O teste deixou na pasta um arquivo cujo nome começa com .flatplan-probe; o FlatPlan o ignora, e você pode excluí-lo.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'Esta pasta contém um arquivo .flatplan-vault que não foi gravado pelo FlatPlan (ele começa com “$detail”). Use outra pasta.';
  }

  @override
  String get connectS3OtherVault =>
      'Esta chave dá acesso a uma pasta diferente da pasta do fichário: o arquivo .flatplan-vault está ausente ou pertence a outro fichário. Use uma chave para o bucket deste fichário.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'O bucket $bucket está na região $region. Informe essa região e, se o provedor tiver um endpoint por região, também o endpoint dela.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'O servidor redireciona o bucket $bucket para outro endereço. Verifique o endpoint e a região.';
  }

  @override
  String get vaultKindS3 => 'Armazenamento compatível com S3';

  @override
  String get s3FormEndpoint => 'Endpoint';

  @override
  String get s3FormRegion => 'Região';

  @override
  String get s3FormAddressing => 'Endereçamento';

  @override
  String get s3FormAddressingPath => 'Bucket no caminho (endpoint/bucket)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Bucket no nome do host (bucket.endpoint)';

  @override
  String get s3FormBucket => 'Bucket';

  @override
  String get s3FormFolderHelper =>
      'Se ficar em branco, será usado o bucket inteiro.';

  @override
  String get s3FormAccessKeyId => 'ID da chave de acesso';

  @override
  String get s3FormSecretAccessKey => 'Chave de acesso secreta';

  @override
  String get s3FormHelpTitle => 'Onde encontrar estes dados';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: o endpoint da região do bucket, como https://s3.eu-central-1.amazonaws.com. Use a chave de acesso de um usuário do IAM cuja política permita s3:ListBucket no bucket para o prefixo da pasta, e s3:GetObject, s3:PutObject e s3:DeleteObject nos objetos da pasta. Nada mais é necessário.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: o endpoint é https://<ID da conta>.r2.cloudflarestorage.com e a região é auto. Crie um token de API do R2 com a permissão Object Read & Write, limitado ao bucket.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: o endpoint é https://s3.<região>.backblazeb2.com, como mostra a página do bucket. Crie uma chave de aplicativo limitada ao bucket. O B2 mantém todas as versões sobrescritas de um arquivo até que uma regra de ciclo de vida as remova.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO e outros servidores próprios: geralmente “Bucket no caminho” e a região configurada no servidor.';

  @override
  String get s3FormHelpLifecycle =>
      'Nunca deixe uma regra de ciclo de vida excluir os arquivos da pasta: isso apagaria arquivos de orçamento em todos os dispositivos, e o FlatPlan só percebe quando o arquivo marcador .flatplan-vault não existe mais.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'A pasta contém mais $count arquivos, que também serão sincronizados.',
      one: 'A pasta contém mais $count arquivo, que também será sincronizado.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'Este servidor não verifica se há alterações feitas no mesmo momento. Evite editar o mesmo período em dois dispositivos ao mesmo tempo.';

  @override
  String get s3FormKeyStored => 'Chave armazenada';

  @override
  String get s3FormReplaceKey => 'Substituir chave';

  @override
  String get s3FormChangeLocationHint =>
      'Para usar outro bucket ou outra pasta, crie um novo fichário.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'bucket no caminho',
      'other': 'bucket no nome do host',
    });
    return 'Região $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Não foi possível ler a chave armazenada: $detail';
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
      'O servidor rejeitou o nome de usuário ou a senha de aplicativo. Substitua-os nas configurações do fichário.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'A pasta $folder não está no servidor. Se ela estiver em um disco que não está montado, monte o disco.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'A pasta não contém mais o arquivo marcador deste fichário, $marker. Se a pasta estiver em um disco que não está montado, monte o disco. Caso contrário, abra as configurações do fichário e verifique a pasta; não remova o fichário, pois ele contém as alterações ainda não sincronizadas.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'O servidor não informou a versão (ETag) de $name, então o FlatPlan não pode sincronizar esse arquivo com segurança.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          '$name não é um arquivo de texto. Mova-o para fora da pasta do fichário.',
      'tooLarge':
          '$name tem mais de 4 MB. Mova o arquivo para fora da pasta do fichário.',
      'other':
          'O FlatPlan não pode armazenar um arquivo chamado $name. Renomeie-o no servidor.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'O servidor se recusou a alterar arquivos nesta pasta (HTTP $status). Verifique se a conta tem permissão para gravar nela.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'O servidor não tem mais espaço para esta pasta.';

  @override
  String get connectWebDavAddressMissing =>
      'Informe primeiro o endereço da pasta.';

  @override
  String get connectWebDavUserMissing => 'Informe o nome de usuário.';

  @override
  String get connectWebDavPasswordMissing => 'Informe a senha de aplicativo.';

  @override
  String get connectWebDavAddressInvalid =>
      'Este não é o endereço de uma pasta. Ele deve começar com https:// e o nome do servidor.';

  @override
  String get connectWebDavCredentialsRejected =>
      'O servidor rejeitou este nome de usuário ou esta senha de aplicativo. Verifique-os e tente novamente.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'Nenhuma pasta WebDAV responde em $address. Verifique o endereço.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'Este endereço redireciona para $location.';
  }

  @override
  String get connectWebDavUseAddress => 'Usar este endereço';

  @override
  String get connectWebDavReadOnly =>
      'Esta conta pode ler a pasta, mas não alterar os arquivos dela.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'O servidor sobrescreve arquivos que já existem. O FlatPlan não pode sincronizar com este servidor de forma segura.',
      'ignoresIfMatch':
          'O servidor ignora as versões dos arquivos ao alterá-los. O FlatPlan não pode sincronizar com este servidor de forma segura.',
      'hidesDotFiles':
          'O servidor não lista arquivos cujo nome começa com um ponto. O FlatPlan não pode sincronizar com este servidor de forma segura.',
      'noVersions':
          'O servidor não fornece versões dos arquivos (ETags). O FlatPlan não pode sincronizar com este servidor de forma segura.',
      'weakVersions':
          'O servidor fornece apenas versões não confiáveis dos arquivos, muitas vezes porque o relógio dele está atrasado. O FlatPlan não pode sincronizar com este servidor de forma segura.',
      'tagsDiffer':
          'O servidor fornece versões diferentes para o mesmo arquivo. O FlatPlan não pode sincronizar com este servidor de forma segura.',
      'other':
          'O servidor recusa alterações em um arquivo mesmo quando elas partem da versão atual dele. O FlatPlan não pode sincronizar com este servidor de forma segura.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'A pasta $parent também não existe. Verifique o endereço.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'Esta pasta não contém o arquivo marcador deste fichário. Use a conta com a qual o fichário foi criado.';

  @override
  String get webDavFormAddress => 'Endereço da pasta';

  @override
  String get webDavFormAddressHelpTitle => 'Onde encontrar o endereço';

  @override
  String get webDavFormAddressHelp =>
      'No Nextcloud, abra “Files” e escolha “Files settings” no canto inferior esquerdo. Copie a “WebDAV URL” e acrescente o nome da pasta no final, por exemplo, …/remote.php/dav/files/alice/Budget. Em outros servidores, use o endereço WebDAV completo da pasta.';

  @override
  String get webDavFormUserName => 'Nome de usuário';

  @override
  String get webDavFormPassword => 'Senha de aplicativo';

  @override
  String get webDavFormPasswordHelpTitle =>
      'Como criar uma senha de aplicativo';

  @override
  String get webDavFormPasswordHelp =>
      'No Nextcloud, abra “Personal settings” e depois “Security”. Em “Devices & sessions”, digite um nome de aplicativo e escolha “Create new app password”; use o nome de usuário e a senha exibidos. Em outros servidores, use sua senha ou, se o servidor oferecer essa opção, uma senha de aplicativo.';

  @override
  String get webDavFormStepSignIn => 'Login';

  @override
  String get webDavFormStepVault => 'Fichário';

  @override
  String get webDavFormSignedIn => 'login efetuado';

  @override
  String webDavFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos de período encontrados',
      one: '$count arquivo de período encontrado',
    );
    return '$_temp0';
  }

  @override
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mais $count arquivos .yaml ou .md, que também serão sincronizados',
      one: 'Mais $count arquivo .yaml ou .md, que também será sincronizado',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'Esta pasta está vazia.';

  @override
  String get webDavFolderMissing => 'Esta pasta ainda não existe.';

  @override
  String get webDavFormCreateFolder => 'Criar pasta';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'O FlatPlan não conseguiu remover $count arquivos de teste que ele mesmo criou: $names. Você pode excluí-los.',
      one:
          'O FlatPlan não conseguiu remover $count arquivo de teste que ele mesmo criou: $names. Você pode excluí-lo.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored =>
      'A senha de aplicativo está armazenada.';

  @override
  String get webDavFormReplacePassword => 'Substituir senha';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'Não foi possível ler a senha armazenada: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'Para usar outra pasta, crie um novo fichário.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'O servidor continua fornecendo uma versão não confiável de $name, muitas vezes porque o relógio dele está atrasado. O FlatPlan tentará novamente mais tarde.';
  }

  @override
  String get webDavFormCheckFolder => 'Verificar pasta';

  @override
  String get webDavFormMarkerFound =>
      'A pasta contém o arquivo marcador deste fichário.';

  @override
  String get webDavFormMarkerMissing =>
      'A pasta não contém o arquivo marcador deste fichário.';

  @override
  String get webDavFormUseFolder => 'Usar esta pasta para este fichário';

  @override
  String get webDavFormUseFolderHint =>
      'O FlatPlan vai comparar todos os arquivos deste fichário com esta pasta: os arquivos que estiverem em apenas um lado serão copiados para o outro e, onde houver diferenças, as duas versões serão mantidas.';

  @override
  String get webDavFormFolderTaken =>
      'Ao salvar, esta pasta voltará a ser a pasta do fichário.';
}
