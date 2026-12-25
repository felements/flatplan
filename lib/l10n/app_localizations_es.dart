// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get languageName => 'Español';

  @override
  String get shellNavToday => 'Hoy';

  @override
  String get shellNavStats => 'Estadísticas';

  @override
  String get shellNextPeriod => 'Siguiente periodo';

  @override
  String get shellNavSettings => 'Ajustes';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsVaultTitle => 'Archivador';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Error al abrir el archivador: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return 'Tipo de archivador: $kind';
  }

  @override
  String get settingsVaultHint =>
      'Un archivador es una carpeta de archivos de periodo. Puedes cambiar de archivador o gestionar tus archivadores desde la parte inferior de la barra lateral.';

  @override
  String get settingsManageVaults => 'Gestionar archivadores';

  @override
  String get settingsLanguageTitle => 'Idioma';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'Sistema ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'FlatPlan usa el idioma del sistema, a menos que elijas uno aquí.';

  @override
  String get settingsAiTitle => 'Datos para análisis con IA';

  @override
  String get settingsAiStatsToggle => 'Generar estadísticas del periodo actual';

  @override
  String get settingsAiStatsHint =>
      'Con cada cambio, guarda una instantánea current_stats.md junto a tus archivos de periodo, lista para analizar tus gastos con IA. Al desactivar esta opción, el archivo se elimina.';

  @override
  String get settingsTrackingTitle => 'Seguimiento activo';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Periodo actual: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Moneda principal: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Total de categorías: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'No hay ningún periodo activo.';

  @override
  String get settingsNoPeriodHint =>
      'Para empezar el seguimiento, tienes que generar o cargar una plantilla de periodo.';

  @override
  String get settingsAboutTitle => 'Acerca de';

  @override
  String get settingsAboutDescription =>
      'FlatPlan es una aplicación de presupuestos que trabaja ante todo con datos locales.';

  @override
  String settingsVersion({required String version}) {
    return 'Versión: $version';
  }

  @override
  String get settingsLicenses => 'Licencias de código abierto';

  @override
  String get dashboardGreetingMorning => 'Buenos días';

  @override
  String get dashboardGreetingAfternoon => 'Buenas tardes';

  @override
  String get dashboardGreetingEvening => 'Hola';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Última modificación: $date';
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
      other: '$count días restantes',
      one: '$count día restante',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Acciones del periodo';

  @override
  String get dashboardEditPeriod => 'Editar periodo';

  @override
  String get dashboardManageCategories => 'Gestionar categorías';

  @override
  String get dashboardBudgetTitle => 'Presupuesto total (previsto)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return 'de $amount';
  }

  @override
  String get dashboardBudgetTooltip =>
      'El total de tus gastos previstos en comparación con tus ingresos previstos. Los colores indican el margen de seguridad del presupuesto previsto.';

  @override
  String get dashboardSpentTitle => 'Total gastado (real)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return 'frente a $amount de ingresos';
  }

  @override
  String get dashboardSpentTooltip =>
      'El total de tus gastos reales hasta ahora en comparación con los ingresos que realmente has recibido. Los colores indican el margen de seguridad actual de tus gastos.';

  @override
  String get dashboardOverBudgetTitle => 'Exceso de gasto';

  @override
  String get dashboardOverBudgetNone =>
      'todas las categorías dentro del límite';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$over de $total categorías por encima del límite',
      one: '$over de $total categoría por encima del límite',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'Cuánto superas lo previsto: la suma de lo gastado en cada categoría por encima de su propio límite. Las categorías que siguen por debajo de su límite no lo compensan, así que este es el dinero que tuviste que conseguir más allá de lo previsto.';

  @override
  String get dashboardFreeMoneyTitle => 'Dinero disponible';

  @override
  String get dashboardFreeMoneySubtitle => 'ingresos reales – gastos previstos';

  @override
  String get dashboardFreeMoneyTooltip =>
      'El saldo libre del que realmente dispones en este momento. Se calcula restando a los ingresos realmente recibidos el total de los gastos previstos que requiere el periodo.';

  @override
  String get dashboardSectionMandatory => 'Gastos obligatorios';

  @override
  String get dashboardSectionOptional => 'Gastos opcionales';

  @override
  String get dashboardSectionIncomes => 'Ingresos';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'alrededor de una compra cada $days días',
      one: 'alrededor de una compra al día',
    );
    return 'normalmente $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'promedio de $rate/día; a este ritmo, $overshoot de exceso de gasto';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'promedio de $rate/día, dentro del presupuesto';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'promedio de $average/día; previsto: $planned/día';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'promedio de $average/día';
  }

  @override
  String get dashboardSyncAttention =>
      'La sincronización requiere tu atención.';

  @override
  String get dashboardWelcomeTitle => 'Te damos la bienvenida a FlatPlan';

  @override
  String get dashboardNoPeriod =>
      'No hay ningún periodo de seguimiento activo.';

  @override
  String get dashboardCreateFirstPeriod => 'Crear el primer periodo';

  @override
  String get dashboardVaultUnavailable => 'Archivador no disponible';

  @override
  String get dashboardOpenVaultSettings => 'Abrir los ajustes del archivador';

  @override
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit =>
      'Los gastos previstos superan el límite';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return '$amount / día restante';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return '$amount por compra sin superar el límite';
  }

  @override
  String get categoryTilePlannedCompleted => 'Gasto previsto: completado';

  @override
  String get categoryTilePlannedPending => 'Gasto previsto: pendiente';

  @override
  String get categoryTilePlannedOverdue => 'Gasto previsto: vencido';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron leer $count archivos de periodo',
      one: 'No se pudo leer $count archivo de periodo',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'Ver detalles';

  @override
  String get periodLoadListHint =>
      'Estos archivos están en la carpeta de periodos, pero no se pudieron leer. No se han modificado: corrígelos o quítalos y reinicia la aplicación.';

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
    return 'línea $line, columna $column: $detail';
  }

  @override
  String get periodLoadNotAMapping =>
      'el nivel superior no es un conjunto de líneas «clave: valor»';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'línea $line: falta el campo «$field»';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'línea $line: campo «$field» no válido: $detail';
  }

  @override
  String get tagChipNoComment => 'Sin comentario';

  @override
  String get topTagsTitle => 'Etiquetas principales';

  @override
  String get topTagsTooltip =>
      'Gasto por #etiqueta en los comentarios de los pagos: en este periodo y en total en todos los periodos. Un pago con varias etiquetas cuenta íntegramente en cada una de ellas.';

  @override
  String get topTagsPeriodColumn => 'periodo';

  @override
  String get topTagsTotalColumn => 'total';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonAdd => 'Añadir';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Escribe un número, p. ej., $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Error: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Periodo no encontrado.';

  @override
  String get categoryDetailCategoryNotFound => 'Categoría no encontrada.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Gastado: $spent / Límite: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Recibido: $received / Esperado: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'Extra: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Restante: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'pagado: $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'recibido: $amount';
  }

  @override
  String get categoryDetailEdit => 'Editar';

  @override
  String get categoryDetailRemove => 'Eliminar';

  @override
  String get categoryDetailRemovePlannedTitle => '¿Eliminar el gasto previsto?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return 'Se eliminará «$description», junto con cualquier registro real vinculado.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Eliminar ingreso';

  @override
  String get categoryDetailRemoveExpense => 'Eliminar gasto';

  @override
  String get categoryDetailAmountLabel => 'Importe';

  @override
  String get categoryDetailCommentLabel => 'Comentario / comercio (opcional)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Ingresos previstos';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Gastos previstos';

  @override
  String get categoryDetailActualIncomeTitle => 'Ingresos reales';

  @override
  String get categoryDetailActualSpendingTitle => 'Gastos reales';

  @override
  String get categoryDetailNoPlannedIncomes => 'No hay ingresos previstos.';

  @override
  String get categoryDetailNoPlannedExpenses => 'No hay gastos previstos.';

  @override
  String get categoryDetailNoActualIncome => 'Aún no hay ingresos reales.';

  @override
  String get categoryDetailNoActualSpending => 'Aún no hay gastos reales.';

  @override
  String get budgetScalePerDayLeft => 'por día restante';

  @override
  String get budgetScaleAveragedPerDay => 'promedio por día';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return 'previsto: $amount / día';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return '$amount / día';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount por encima del límite';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Según tus últimos $count periodos.',
      one: 'Según $count periodo anterior.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'por compra sin superar el límite';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'compra habitual: $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'compra típica';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'Límite $amount';
  }

  @override
  String get budgetScaleBudgetRow => 'Presupuesto';

  @override
  String get budgetScaleForecastRow => 'Proyección';

  @override
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  }) {
    return 'Al ritmo del periodo anterior, $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return '$amount de exceso de gasto';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return '$amount por debajo del límite';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Gastado $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Los pequeños gastos representaron hasta el $share % del presupuesto en tus últimos $count periodos.',
      one:
          'Los pequeños gastos representaron hasta el $share % del presupuesto en $count periodo anterior.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Pequeños gastos $amount · $share % del límite';
  }

  @override
  String get budgetScaleReserveUsedUp => 'Reserva para pequeños gastos agotada';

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
      other: 'cada $daysString días',
      one: 'cada día',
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
    return 'Restante $amount ≈ $count × $typical · según $_temp0';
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
    return 'Restante $amount < 1 × $typical · según $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Marcar como pagado';

  @override
  String get plannedPaymentTitleReceived => 'Marcar como recibido';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Previsto: $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Importe pagado';

  @override
  String get plannedPaymentAmountReceived => 'Importe recibido';

  @override
  String get plannedPaymentConfirmPaid => 'Marcar como pagado';

  @override
  String get plannedPaymentConfirmReceived => 'Marcar como recibido';

  @override
  String get categoryEditorBackTooltip => 'Volver al periodo';

  @override
  String get categoryEditorTitle => 'Gestionar categorías';

  @override
  String get categoryEditorAddCategory => 'Añadir categoría';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categorías configuradas',
      one: '$count categoría configurada',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'Aún no hay categorías';

  @override
  String get categoryEditorEmptyHint => 'Usa «Añadir categoría» para empezar.';

  @override
  String get categoryEditorDeleteTitle => 'Eliminar categoría';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return '¿Seguro que quieres eliminar «$name»? Se perderán todos los gastos previstos y registrados de esta categoría.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return '¿Seguro que quieres eliminar «$name»? Se perderán todos los ingresos previstos y registrados de esta categoría.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Eliminar';

  @override
  String categoryEditorDeleted({required String name}) {
    return 'Categoría «$name» eliminada';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Obligatorio';

  @override
  String get categoryEditorBadgeOptional => 'Opcional';

  @override
  String get categoryEditorBadgeIncome => 'Ingreso';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return 'Límite: $amount';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return 'Esperado: $amount';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip =>
      'Presupuesto diario activado';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gastos previstos',
      one: '$count gasto previsto',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingresos previstos',
      one: '$count ingreso previsto',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Eliminar categoría';

  @override
  String get categoryDialogTitleEdit => 'Editar categoría';

  @override
  String get categoryDialogTitleNew => 'Nueva categoría';

  @override
  String get categoryDialogNameLabel => 'Nombre de la categoría';

  @override
  String get categoryDialogNameHint => 'p. ej., Supermercado, Alquiler';

  @override
  String get categoryDialogDescriptionLabel => 'Descripción (opcional)';

  @override
  String get categoryDialogLimitLabel => 'Límite de gasto (opcional)';

  @override
  String get categoryDialogExpectedLabel => 'Importe esperado (opcional)';

  @override
  String get categoryDialogLimitHint => 'p. ej., 500,00';

  @override
  String get categoryDialogTypeLabel => 'Tipo de categoría';

  @override
  String get categoryDialogTypeMandatory => 'Gasto obligatorio';

  @override
  String get categoryDialogTypeOptional => 'Gasto opcional';

  @override
  String get categoryDialogTypeIncome => 'Ingreso';

  @override
  String get categoryDialogDailyAllowance => 'Presupuesto diario';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Muestra el presupuesto restante por día de esta categoría.';

  @override
  String get categoryDialogThresholdLabel => 'Umbral de compra grande';

  @override
  String get categoryDialogThresholdHelper =>
      'Los importes iguales o superiores a este valor cuentan como compra; los inferiores, como pequeños gastos ocasionales. Déjalo vacío para no mostrar el consejo por compra.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Según tu historial, se sugiere $amount: los importes iguales o superiores a este valor cuentan como compra; los inferiores, como pequeños gastos ocasionales. Déjalo vacío para no mostrar el consejo por compra.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return 'Categoría «$name» actualizada';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'This category was removed elsewhere, so the change was not applied';

  @override
  String categoryDialogAdded({required String name}) {
    return 'Categoría «$name» añadida';
  }

  @override
  String periodDialogCreated({required String name}) {
    return 'Periodo «$name» creado.';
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
    return 'Cambio al periodo $name completado.';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return 'Periodo «$name» actualizado.';
  }

  @override
  String get periodDialogStartDate => 'Fecha de inicio:';

  @override
  String get periodDialogEditTitle => 'Editar periodo';

  @override
  String get periodDialogNameLabel => 'Nombre del periodo';

  @override
  String get periodDialogEditPreviousEnds =>
      'El periodo anterior terminará el día antes de esta fecha de inicio.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'Con esta fecha, el periodo cambia de posición respecto a $names. Los periodos siguen el orden de sus fechas de inicio, así que el orden de la barra lateral y el periodo actual pueden cambiar.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '«$name»';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest y $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'Crear el primer periodo';

  @override
  String get periodDialogCreateFirstNameLabel =>
      'Nombre del periodo (p. ej., Febrero de 2026)';

  @override
  String get periodDialogCurrencyLabel => 'Moneda principal (p. ej., EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'La fecha de fin se calcula automáticamente: 30 días desde el inicio o hasta que empiece el siguiente periodo.';

  @override
  String get periodDialogCreateConfirm => 'Crear';

  @override
  String get periodDialogGenerateTitle => 'Generar el siguiente periodo';

  @override
  String get periodDialogGenerateNameLabel =>
      'Nombre del nuevo periodo (p. ej., Marzo de 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'Las categorías y los pagos previstos recurrentes se trasladan desde «$template». Los pagos únicos y los gastos reales no se trasladan.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'El periodo anterior terminará automáticamente el día antes de esta fecha de inicio.';

  @override
  String get periodDialogGenerateConfirm => 'Generar';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': 'día $day de cada mes',
      'two': 'día $day de cada mes',
      'few': 'día $day de cada mes',
      'other': 'día $day de cada mes',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Editar gasto previsto';

  @override
  String get plannedExpenseTitleNew => 'Nuevo gasto previsto';

  @override
  String get plannedExpenseDescriptionLabel => 'Descripción';

  @override
  String get plannedExpenseDescriptionHint => 'p. ej., Alquiler, Seguro';

  @override
  String get plannedExpenseAmountLabel => 'Importe';

  @override
  String get plannedExpenseAmountHint => 'p. ej., 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Fecha de vencimiento';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'Día del mes';

  @override
  String get plannedExpenseDueTypeExact => 'Fecha exacta';

  @override
  String get plannedExpenseDayLabel => 'Día (1-31)';

  @override
  String get plannedExpenseDateLabel => 'Fecha';

  @override
  String get plannedExpenseDatePlaceholder => 'Selecciona una fecha';

  @override
  String plannedExpenseUpdated({required String description}) {
    return 'Gasto previsto «$description» actualizado';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Gasto previsto «$description» añadido';
  }

  @override
  String get statsTitle => 'Estadísticas';

  @override
  String get statsNoPeriods => 'Aún no hay periodos que mostrar en el gráfico.';

  @override
  String get statsAllPeriods => 'Todos los periodos';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Rango de periodos';

  @override
  String get statsRangeFromTo => 'Desde – hasta';

  @override
  String get statsRangeApply => 'Aplicar';

  @override
  String get statsSubjectAll => 'Todo (gastado e ingresado)';

  @override
  String get statsGroupTotals => 'TOTALES';

  @override
  String get statsGroupExpenses => 'GASTOS';

  @override
  String get statsGroupIncome => 'INGRESOS';

  @override
  String get statsGroupTags => 'ETIQUETAS';

  @override
  String get statsSearchHint => 'Buscar…';

  @override
  String get statsLineSpent => 'Gastado';

  @override
  String get statsLineEarned => 'Ingresado';

  @override
  String get statsNoPeriodsInRange => 'No hay periodos en este rango.';

  @override
  String get statsNothingRecorded =>
      'No hay nada registrado para estos elementos en este rango.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagos',
      one: '$count pago',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'No hay nada registrado en este periodo.';

  @override
  String get statsPaymentsClose => 'Cerrar';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'límite  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return 'No se pudo establecer una conexión segura con $host: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$host no respondió en $seconds s.',
      one: '$host no respondió en $seconds s.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return 'No se pudo conectar con $host: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return '$host respondió con $status; se volverá a intentar más tarde.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub pidió a FlatPlan que redujera el ritmo; se volverá a intentar más tarde.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab rechazó el token. Reemplázalo en los ajustes del archivador.',
      'github':
          'GitHub rechazó el token. Reemplázalo en los ajustes del archivador.',
      'other':
          'El servidor rechazó el token. Reemplázalo en los ajustes del archivador.',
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
          'GitLab rechazó el token: $reason. Reemplázalo en los ajustes del archivador.',
      'github':
          'GitHub rechazó el token: $reason. Reemplázalo en los ajustes del archivador.',
      'other':
          'El servidor rechazó el token: $reason. Reemplázalo en los ajustes del archivador.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return 'El certificado de $host no es de confianza o ha cambiado. Márcalo como de confianza en los ajustes del archivador.';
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
      'gitlab': 'Respuesta inesperada de GitLab: $detail',
      'github': 'Respuesta inesperada de GitHub: $detail',
      'other': 'Respuesta inesperada del servidor: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab no devolvió el ID de blob de $path';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub redirige a $location.',
      'other': 'El servidor redirige a $location.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRedirectedNoLocation({
    required String provider,
    required int status,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub respondió con HTTP $status sin indicar el destino.',
      'other': 'El servidor respondió con HTTP $status sin indicar el destino.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return 'El repositorio $repository ahora se llama $newName. Crea un archivador nuevo para él.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return 'El repositorio $repository cambió de ubicación. Crea un archivador nuevo para él.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'No se encontró el repositorio $repository, o el token no puede verlo. Es posible que haya cambiado de nombre o que se haya eliminado.',
      'other':
          'No se encontró el repositorio $repository. Es posible que haya cambiado de nombre o que se haya eliminado.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return '$repository ya no es el repositorio con el que se creó este archivador. Crea un archivador nuevo.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return '$repository está archivado en GitHub, así que no se puede hacer push en él.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return 'No se encontró la rama «$branch» en $repository.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '«$path» es un archivo, no una carpeta.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub solo devolvió una parte del contenido de «$folder», así que FlatPlan no sincronizará esta carpeta.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab rechazó el push a la rama «$branch»: $detail. Usa otra rama o un token con el rol Maintainer.',
      'github':
          'GitHub rechazó el push a la rama «$branch»: $detail. Comprueba que el token tenga Contents: Read and write y que la rama no esté protegida.',
      'other':
          'El servidor rechazó el push a la rama «$branch»: $detail. Comprueba que el token tenga write:repository y que la rama no esté protegida.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'El repositorio remoto siguió cambiando durante la sincronización; se volverá a intentar más tarde.';

  @override
  String get syncProblemUnknown => 'Algo salió mal.';

  @override
  String get syncStatusSyncing => 'Sincronizando…';

  @override
  String get syncStatusOffline => 'Sin conexión';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios pendientes',
      one: '$count cambio pendiente',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Error de sincronización';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Error de sincronización: $problem';
  }

  @override
  String get syncStatusNever => 'Aún sin sincronizar';

  @override
  String get syncStatusSyncedNow => 'Sincronizado hace un momento';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Sincronizado hace $minutes min',
      one: 'Sincronizado hace $minutes min',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Sincronizado hace $hours h',
      one: 'Sincronizado hace $hours h',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Sincronizado hace $days días',
      one: 'Sincronizado hace $days día',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Requiere atención';

  @override
  String get vaultSwitcherTooltip => 'Cambiar de archivador';

  @override
  String get vaultSwitcherManage => 'Gestionar archivadores…';

  @override
  String get vaultsDefaultName => 'Mi presupuesto';

  @override
  String get vaultsLastNotRemovable =>
      'El último archivador no se puede quitar.';

  @override
  String get vaultAccessKindUnsupported =>
      'Este tipo de archivador no es compatible con esta versión.';

  @override
  String get vaultAccessSecretMissing =>
      'Vuelve a iniciar sesión en este archivador desde sus ajustes.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return 'No se encontró la carpeta «$path». Vuelve a elegirla en los ajustes del archivador.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan no pudo abrir «$path»: acceso denegado. Vuelve a elegir la carpeta en los ajustes del archivador.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan no pudo abrir «$path» ($detail). Vuelve a elegir la carpeta en los ajustes del archivador.';
  }

  @override
  String get vaultAccessOpenFailed => 'No se pudo abrir este archivador.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'No se pudo abrir este archivador: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'No se pudo leer tu lista de archivadores. Se movió a $file y se creó una lista nueva. Tus archivos de periodo siguen intactos.';
  }

  @override
  String get vaultBannerDismiss => 'Ocultar';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hay $count cambios pendientes de sincronizar.',
      one: 'Hay $count cambio pendiente de sincronizar.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Abrir los ajustes del archivador';

  @override
  String vaultRemoveTitle({required String name}) {
    return '¿Quitar «$name»?';
  }

  @override
  String get vaultRemoveBody =>
      'FlatPlan olvidará este archivador. Tus archivos no se eliminan.';

  @override
  String get vaultRemoveConfirm => 'Quitar';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return 'No se pudo quitar «$name»: $detail';
  }

  @override
  String get vaultRemoveAction => 'Quitar';

  @override
  String get vaultListTitle => 'Archivadores';

  @override
  String get vaultListNewVault => 'Nuevo archivador';

  @override
  String get vaultListCurrent => 'Actual';

  @override
  String get vaultListNeedsAttention => 'Requiere atención';

  @override
  String get vaultListSyncNow => 'Sincronizar ahora';

  @override
  String get vaultListEdit => 'Editar';

  @override
  String get vaultKindLocal => 'Carpeta local';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'No compatible ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'El token expiró el $date';
  }

  @override
  String get vaultKindTokenExpiresToday => 'El token expira hoy';

  @override
  String get vaultKindTokenExpiresTomorrow => 'El token expira mañana';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'El token expira en $days días',
      one: 'El token expira en $days día',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'El token expira el $date';
  }

  @override
  String get vaultFormTitleNew => 'Nuevo archivador';

  @override
  String get vaultFormTitleEdit => 'Editar archivador';

  @override
  String get vaultFormMissing => 'Este archivador ya no existe.';

  @override
  String get vaultFormUnsupported =>
      'Este tipo de archivador no es compatible con esta versión. Actualiza FlatPlan para abrirlo.';

  @override
  String get vaultFormSelectFolder => 'Seleccionar la carpeta del archivador';

  @override
  String get vaultFormFolderDefault =>
      'Se guarda dentro de la aplicación hasta que elijas una carpeta.';

  @override
  String get vaultFormChooseFolder => 'Elegir carpeta…';

  @override
  String get vaultFormStoredOnDevice =>
      'Este archivador se guarda dentro de la aplicación en este dispositivo.';

  @override
  String get connectAddressMissing =>
      'Escribe primero la dirección del servidor.';

  @override
  String get connectTokenMissing => 'Escribe primero un token de acceso.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab': 'GitLab rechazó este token. Compruébalo e inténtalo de nuevo.',
      'github': 'GitHub rechazó este token. Compruébalo e inténtalo de nuevo.',
      'other':
          'El servidor rechazó este token. Compruébalo e inténtalo de nuevo.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'Puedes leer este repositorio, pero no hacer push en él.';

  @override
  String get connectRepositoryArchived =>
      'Este repositorio está archivado, así que no se puede hacer push en él.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Este token puede leer, pero no escribir. Crea un token con Contents: Read and write.',
      'other':
          'Este token puede leer, pero no escribir. Crea un token con Repository: Read and Write.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'Este token classic no puede acceder a repositorios privados. Crea un token fine-grained con el botón de abajo.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'Este token legacy necesita el ámbito «api». Crea un token nuevo con ese ámbito o un token fine-grained con los permisos indicados abajo.';

  @override
  String connectNoGiteaApi({required String address}) {
    return 'No se encontró ninguna API de Gitea o Forgejo en $address. Comprueba la dirección.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'El servidor redirige a $server. Usa esa dirección en su lugar.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'Este servidor usa la versión $version; FlatPlan necesita Gitea o Forgejo 1.$minimumMinor o posterior.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return '$host respondió con $status. Inténtalo de nuevo en un momento.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub pidió a FlatPlan que redujera el ritmo. Inténtalo de nuevo en un momento.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Error inesperado: $detail';
  }

  @override
  String get connectFolderChecking => 'Comprobando la carpeta…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos de periodo encontrados',
      one: '$count archivo de periodo encontrado',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'Aún no hay archivos de periodo aquí; se crearán en la primera sincronización';

  @override
  String get connectFolderMissing =>
      'Carpeta no encontrada; se creará en la primera sincronización';

  @override
  String get connectFolderNewRepository =>
      'Repositorio nuevo; la rama se creará en la primera sincronización';

  @override
  String get connectFolderUnreadable => 'No se pudo leer la carpeta';

  @override
  String get connectListHintPublicRepository =>
      '¿Repositorio público? Pega owner/repo.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'Este token no tiene acceso a repositorios privados. Elige uno en «Repository access» al crear el token, o pega owner/repo.';

  @override
  String get remoteFormConnect => 'Conectar';

  @override
  String get remoteFormTokenStored => 'Token guardado';

  @override
  String get remoteFormReplaceToken => 'Reemplazar token';

  @override
  String get remoteFormConnected => 'Conectado';

  @override
  String get remoteFormTokenVerified => 'Token verificado';

  @override
  String get remoteFormHttpAllowed =>
      'Se permite http:// para servidores internos.';

  @override
  String get remoteFormTokenHelpTitle => 'Cómo crear un token';

  @override
  String get remoteFormStepToken => 'Token';

  @override
  String get remoteFormStepRepository => 'Repositorio';

  @override
  String get remoteFormStepLocation => 'Ubicación';

  @override
  String get remoteFormLocation => 'Ubicación';

  @override
  String get remoteFormChangeLocationHint =>
      'Para usar otro repositorio u otra carpeta, crea un archivador nuevo.';

  @override
  String get remoteFormTrustedCertificate => 'Certificado de confianza';

  @override
  String get remoteFormTrustAgain => 'Volver a confiar';

  @override
  String get remoteFormBranch => 'Rama';

  @override
  String get remoteFormBranchWillBeCreated =>
      'Se creará en la primera sincronización';

  @override
  String get remoteFormRepository => 'Repositorio';

  @override
  String get remoteFormFolder => 'Carpeta';

  @override
  String get remoteFormFolderHelper =>
      'Si está vacía, se usa la raíz del repositorio.';

  @override
  String get vaultFormName => 'Nombre';

  @override
  String get vaultFormNameRequired => 'Dale un nombre al archivador.';

  @override
  String get vaultFormCreateVault => 'Crear archivador';

  @override
  String get remoteFormBack => 'Atrás';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'No se pudo guardar el archivador: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'No se pudo leer el token guardado: $detail';
  }

  @override
  String get remoteFormTrustTitle => '¿Confiar en este certificado?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return '$host presentó un certificado en el que tu sistema no confía.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Sujeto: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Se aceptará este certificado y ningún otro. Compara la huella digital con la de tu servidor antes de confiar en él.';

  @override
  String get remoteFormTrustConfirm => 'Confiar';

  @override
  String get gitlabFormSelfHosted => 'Instancia autoalojada';

  @override
  String get gitlabFormInstanceUrl => 'URL de la instancia';

  @override
  String get gitlabFormProject => 'Proyecto';

  @override
  String get gitlabFormProjectHint => 'Busca un proyecto o pega group/repo';

  @override
  String get gitlabFormAvatarsForbidden =>
      'Para ver los logotipos de los proyectos, el token necesita el permiso Avatar: Read; en su lugar se muestran las iniciales.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (recomendado)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. En «Group and project access», elige el repositorio del archivador y luego concede Project: Read, Branch: Read, Repository: Read y Commit: Create; añade Avatar: Read para ver los logotipos de los proyectos. En la pestaña User, concede Project: Read. Disponible en todos los planes a partir de GitLab 19.2.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Ámbito «api». Necesario en instancias anteriores a GitLab 18.10. Los administradores pueden bloquear los tokens legacy a partir de una fecha que ellos fijan; en ese caso, GitLab responde con los permisos fine-grained que hay que usar en su lugar.';

  @override
  String get giteaFormServerUrl => 'URL del servidor';

  @override
  String get giteaFormToken => 'Token de acceso';

  @override
  String giteaFormConnectedTo({required String server}) {
    return 'Conectado a $server';
  }

  @override
  String get giteaFormRepositoryHint =>
      'Busca un repositorio o pega owner/repo';

  @override
  String get giteaFormPublicRepositoryHint =>
      '¿Repositorio público? Escribe su nombre o pega owner/repo.';

  @override
  String get giteaFormTokenHelp =>
      'En User settings → Applications, genera un token nuevo. Dale un nombre, configura «Repository and organization access» en «All» (o, si el servidor lo permite, en los repositorios que necesita el archivador) y pon el permiso «repository» en lectura y escritura. No hace falta nada más. El token se muestra una sola vez: cópialo antes de salir de la página.';

  @override
  String get githubFormCreateToken => 'Crear un token en GitHub';

  @override
  String get githubFormConnected => 'Conectado a GitHub';

  @override
  String get githubFormRepositoryHint => 'Filtra la lista o pega owner/repo';

  @override
  String get githubFormTokenHelpTitle => 'Qué necesita el token';

  @override
  String get githubFormTokenHelp =>
      'En «Repository access», elige «Only select repositories» y selecciona el repositorio de tu presupuesto. «Contents: Read and write» ya está configurado. Puedes cambiar la fecha de expiración, hasta «No expiration». Haz clic en «Generate token» y pega aquí el token: GitHub lo muestra una sola vez.';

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
    return 'Paso $number de $count: $label';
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
