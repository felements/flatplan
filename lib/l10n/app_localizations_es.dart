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
  String get dashboardCheckAgain => 'Comprobar de nuevo';

  @override
  String get dashboardEmptyFolderHint =>
      'Si vaciaste la carpeta a propósito, FlatPlan puede empezar de nuevo en ella.';

  @override
  String get dashboardUseEmptyFolder => 'Usar esta carpeta tal como está';

  @override
  String get commonPlannedExceedsLimit =>
      'Los gastos previstos superan el límite';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'Los ingresos previstos superan el importe esperado';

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
  String get categoryTilePlannedIncomeReceived => 'Ingreso previsto: recibido';

  @override
  String get categoryTilePlannedIncomePending => 'Ingreso previsto: pendiente';

  @override
  String get categoryTilePlannedIncomeOverdue => 'Ingreso previsto: vencido';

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
      other: 'Hay $count copias de archivos de periodo en el archivador',
      one: 'Hay $count copia de un archivo de periodo en el archivador',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'Ver copias';

  @override
  String get periodCopyListHintLocal =>
      'Cada uno de estos archivos contiene una segunda versión de un periodo: la creó un programa de sincronización, o FlatPlan cuando el periodo se modificó en dos lugares a la vez. FlatPlan muestra el periodo a partir de su archivo principal y nunca elimina una copia. Compara cada copia con el periodo, añade en FlatPlan lo que falte y luego elimina la copia que está en la carpeta del archivador.';

  @override
  String get periodCopyListHintRemote =>
      'Cada uno de estos archivos contiene una segunda versión de un periodo: la creó FlatPlan cuando el periodo se modificó en dos lugares a la vez. FlatPlan muestra el periodo a partir de su archivo principal y nunca elimina una copia. Compara cada copia con el periodo, añade en FlatPlan lo que falte y luego elimina la copia que está en la carpeta del archivador en el servidor: FlatPlan la quitará de este dispositivo en la próxima sincronización.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return 'Copia de «$period», modificada el $copyChanged · FlatPlan muestra $mainFile, modificado el $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Contiene los mismos datos que el periodo: puedes eliminarla.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return 'Los cambios en «$period» aún no se han guardado: $reason. FlatPlan conserva estos cambios y los guardará cuando sea posible.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return 'no se encuentra la carpeta «$path» del archivador';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return 'la carpeta «$path» del archivador ya no contiene archivos de periodo';
  }

  @override
  String get periodSaveReasonVaultUnavailable =>
      'no se puede abrir el archivador';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return 'El periodo «$period» también se modificó en otro lugar. Se guardó tu versión; la otra se conserva en $file.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return 'El periodo «$period» tiene un cambio más reciente hecho en otro lugar, y esa es la versión que se muestra. Tu cambio se conserva en $file.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return 'No se pudo leer $mainFile o el archivo no dejaba de cambiar, así que tu cambio en «$period» se guardó en otro archivo: $file.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return 'Aún no se han podido guardar los cambios en «$period»: $reason. FlatPlan conserva estos cambios y volverá a intentarlo.';
  }

  @override
  String get periodSaveNotResponding =>
      'La carpeta del archivador no responde. FlatPlan conserva tus cambios y los guardará cuando la carpeta vuelva a responder.';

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
  String get categoryDetailRemovePlannedIncomeTitle =>
      '¿Eliminar el ingreso previsto?';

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
  String get categoryDetailIncomeCommentLabel =>
      'Comentario / origen (opcional)';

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
      'Esta categoría se eliminó en otro lugar, así que el cambio no se aplicó';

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
    return 'No se creó el periodo «$name»: $reason';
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
  String get plannedIncomeTitleEdit => 'Editar ingreso previsto';

  @override
  String get plannedExpenseTitleNew => 'Nuevo gasto previsto';

  @override
  String get plannedIncomeTitleNew => 'Nuevo ingreso previsto';

  @override
  String get plannedExpenseDescriptionLabel => 'Descripción';

  @override
  String get plannedExpenseDescriptionHint => 'p. ej., Alquiler, Seguro';

  @override
  String get plannedIncomeDescriptionHint => 'p. ej., Sueldo, Pensión';

  @override
  String get plannedExpenseAmountLabel => 'Importe';

  @override
  String get plannedExpenseAmountHint => 'p. ej., 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Fecha de vencimiento';

  @override
  String get plannedIncomeDueDateTitle => 'Fecha esperada';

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
  String plannedIncomeUpdated({required String description}) {
    return 'Ingreso previsto «$description» actualizado';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'Este gasto previsto se eliminó en otro lugar, así que el cambio no se aplicó';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'Este ingreso previsto se eliminó en otro lugar, así que el cambio no se aplicó';

  @override
  String plannedExpenseAdded({required String description}) {
    return 'Gasto previsto «$description» añadido';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return 'Ingreso previsto «$description» añadido';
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
  String statsChartTooltipExpected({required String amount}) {
    return 'esperado  $amount';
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
    return 'La carpeta «$path» del archivador ya no contiene archivos de periodo. Si está en un disco o en una unidad de red, vuelve a conectar el disco o la unidad.';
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
    return 'El servidor S3 no reconoce la clave de acceso $accessKeyId. Reemplázala en los ajustes del archivador.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'El servidor S3 no aceptó la firma de la clave de acceso $accessKeyId: la clave secreta es incorrecta o un proxy modifica las solicitudes. Comprueba la clave en los ajustes del archivador.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'La clave de acceso no tiene permiso para listar el contenido de $location. Concédele ese permiso o comprueba la clave en los ajustes del archivador.',
      'read':
          'La clave de acceso no tiene permiso para leer $location. Concédele ese permiso o comprueba la clave en los ajustes del archivador.',
      'write':
          'La clave de acceso no tiene permiso para escribir en $location. Concédele ese permiso o comprueba la clave en los ajustes del archivador.',
      'other':
          'La clave de acceso no tiene permiso para eliminar $location. Concédele ese permiso o comprueba la clave en los ajustes del archivador.',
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
          'La clave de acceso no tiene permiso para listar el contenido de $location ($detail). Concédele ese permiso o comprueba la clave en los ajustes del archivador.',
      'read':
          'La clave de acceso no tiene permiso para leer $location ($detail). Concédele ese permiso o comprueba la clave en los ajustes del archivador.',
      'write':
          'La clave de acceso no tiene permiso para escribir en $location ($detail). Concédele ese permiso o comprueba la clave en los ajustes del archivador.',
      'other':
          'La clave de acceso no tiene permiso para eliminar $location ($detail). Concédele ese permiso o comprueba la clave en los ajustes del archivador.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return 'No se encontró el bucket $bucket. Es posible que se haya eliminado o que la clave de acceso no pueda verlo.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'El bucket $bucket está en la región $region. Crea un archivador nuevo con esa región y su punto de conexión.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'El servidor redirige el bucket $bucket a otra dirección. Comprueba el punto de conexión y la región, y crea un archivador nuevo con los valores correctos.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return '$host rechazó la solicitud porque el reloj de este dispositivo tiene una hora incorrecta. Corrige la fecha y la hora, y vuelve a sincronizar.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'El servidor solo devolvió una parte del contenido de $location, así que FlatPlan no sincronizará esta carpeta. Revisa el servidor o usa una carpeta con menos archivos.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return 'El archivo marcador .flatplan-vault ya no está en $location: la carpeta se vació o se reemplazó, una regla de ciclo de vida eliminó sus archivos, o la clave ahora ve otro bucket. FlatPlan no sincronizará esta carpeta, así que no se elimina nada de este dispositivo. Desactiva cualquier regla de ciclo de vida que elimine los archivos de la carpeta y luego crea un archivador nuevo para la carpeta.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return '$location ahora pertenece a otro archivador: su archivo marcador .flatplan-vault ha cambiado. FlatPlan no sincronizará esta carpeta. Crea un archivador nuevo para ella.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return '$location ocupa $megabytes MB, más que cualquier archivo escrito por FlatPlan. Mueve el archivo fuera de la carpeta del archivador.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return '$location no es un archivo de texto, así que no puede ser un archivo de presupuesto. Muévelo fuera de la carpeta del archivador.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'El servidor respondió con $value en lugar de la lista de archivos de la carpeta. Comprueba el punto de conexión y el direccionamiento.',
      'otherBucket':
          'El servidor devolvió el contenido del bucket $value en lugar del contenido del bucket de este archivador. Comprueba el punto de conexión y el direccionamiento.',
      'otherPrefix':
          'El servidor devolvió el contenido de una carpeta ($value) distinta de la solicitada.',
      'noTruncationFlag':
          'La lista que envió el servidor no indica si continúa.',
      'entryIncomplete':
          'En la lista del servidor hay un archivo al que le falta el nombre, la versión o el tamaño.',
      'subfolderIncomplete':
          'En la lista del servidor hay una subcarpeta sin nombre.',
      'keyOutsideFolder':
          'La lista del servidor contiene $value, que está fuera de la carpeta.',
      'probeObjectExists':
          'El servidor indica que ya existe un archivo de prueba con un nombre nuevo y aleatorio, así que no se puede confiar en que impida sobrescribir un archivo.',
      'other': 'No se puede leer la respuesta del servidor.',
    });
    return '$_temp0 FlatPlan no sincroniza nada a partir de una respuesta en la que no puede confiar.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Escribe primero el punto de conexión.',
      'region': 'Escribe primero la región.',
      'bucket': 'Escribe primero el nombre del bucket.',
      'accessKeyId': 'Escribe primero el ID de clave de acceso.',
      'secretAccessKey': 'Escribe primero la clave de acceso secreta.',
      'other': 'Completa primero todos los campos.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Escribe el punto de conexión con el formato https://host o https://host:port, sin nada después.',
      'region':
          'Una región solo contiene letras, números, puntos, guiones y guiones bajos; por ejemplo, eu-west-3.',
      'bucket':
          'El nombre de un bucket solo contiene letras, números, puntos, guiones y guiones bajos; . y .. por sí solos no son nombres válidos.',
      'folder':
          'Los nombres . y .. no se permiten en ninguna parte de la ruta de la carpeta.',
      'accessKeyId': 'El ID de clave de acceso no contiene espacios ni barras.',
      'other': 'Comprueba este campo.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          'La opción «Bucket en el nombre de host» pone el nombre del bucket delante del nombre de host del servidor, algo imposible con una dirección IP o con localhost. Elige «Bucket en la ruta».',
      'capitals':
          'La opción «Bucket en el nombre de host» incluye el nombre del bucket en un nombre de host, que no puede contener mayúsculas ni guiones bajos. Elige «Bucket en la ruta».',
      'other':
          'Si el nombre del bucket contiene puntos, con la opción «Bucket en el nombre de host» la dirección no coincide con el certificado https del servidor. Elige «Bucket en la ruta».',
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
          'El servidor no reconoce el ID de clave de acceso $accessKeyId. Compruébalo e inténtalo de nuevo.',
      'other':
          'El servidor no aceptó la firma: la clave de acceso secreta no corresponde a $accessKeyId o un proxy modifica las solicitudes. Compruébala e inténtalo de nuevo.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return 'No se pudo establecer una conexión segura con $host ($detail). Si el servidor no usa https, escribe el punto de conexión con http:// delante.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'Esta clave puede leer la carpeta, pero no escribir en ella. Concédele permiso para escribir y eliminar objetos en la carpeta o usa otra clave.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'Esta clave puede leer la carpeta, pero no escribir en ella ($detail). Concédele permiso para escribir y eliminar objetos en la carpeta o usa otra clave.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'Esta clave puede escribir en la carpeta, pero no eliminar los archivos que contiene, y FlatPlan necesita ambos permisos. La prueba dejó en la carpeta un archivo cuyo nombre empieza con .flatplan-probe; FlatPlan lo ignora y puedes eliminarlo.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'Esta clave puede escribir en la carpeta, pero no eliminar los archivos que contiene ($detail), y FlatPlan necesita ambos permisos. La prueba dejó en la carpeta un archivo cuyo nombre empieza con .flatplan-probe; FlatPlan lo ignora y puedes eliminarlo.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'Esta carpeta contiene un archivo .flatplan-vault que FlatPlan no escribió (empieza con «$detail»). Usa otra carpeta.';
  }

  @override
  String get connectS3OtherVault =>
      'Esta clave da acceso a una carpeta distinta de la del archivador: el archivo .flatplan-vault falta o pertenece a otro archivador. Usa una clave para el bucket de este archivador.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return 'El bucket $bucket está en la región $region. Escribe esa región y, si el proveedor tiene un punto de conexión por región, también el de esa región.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'El servidor redirige el bucket $bucket a otra dirección. Comprueba el punto de conexión y la región.';
  }

  @override
  String get vaultKindS3 => 'Almacenamiento compatible con S3';

  @override
  String get s3FormEndpoint => 'Punto de conexión';

  @override
  String get s3FormRegion => 'Región';

  @override
  String get s3FormAddressing => 'Direccionamiento';

  @override
  String get s3FormAddressingPath =>
      'Bucket en la ruta (punto de conexión/bucket)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Bucket en el nombre de host (bucket.punto de conexión)';

  @override
  String get s3FormBucket => 'Bucket';

  @override
  String get s3FormFolderHelper => 'Si está vacía, se usa todo el bucket.';

  @override
  String get s3FormAccessKeyId => 'ID de clave de acceso';

  @override
  String get s3FormSecretAccessKey => 'Clave de acceso secreta';

  @override
  String get s3FormHelpTitle => 'Dónde encontrar estos datos';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: el punto de conexión de la región del bucket, por ejemplo, https://s3.eu-central-1.amazonaws.com. Usa la clave de acceso de un usuario de IAM cuya política permita s3:ListBucket en el bucket para el prefijo de la carpeta, y s3:GetObject, s3:PutObject y s3:DeleteObject en los objetos de la carpeta. No hace falta nada más.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: el punto de conexión es https://<ID de cuenta>.r2.cloudflarestorage.com y la región es auto. Crea un token de API de R2 con el permiso Object Read & Write, limitado al bucket.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: el punto de conexión es https://s3.<región>.backblazeb2.com, tal como aparece en la página del bucket. Crea una clave de aplicación limitada al bucket. B2 conserva todas las versiones sobrescritas de un archivo hasta que una regla de ciclo de vida las elimine.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO y otros servidores propios: normalmente, «Bucket en la ruta» y la región con la que está configurado el servidor.';

  @override
  String get s3FormHelpLifecycle =>
      'Nunca dejes que una regla de ciclo de vida elimine los archivos de la carpeta: borraría archivos de presupuesto en todos los dispositivos, y FlatPlan solo lo detecta cuando el archivo marcador .flatplan-vault ya no está.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'La carpeta contiene además $count archivos más, que también se sincronizarán.',
      one:
          'La carpeta contiene además $count archivo más, que también se sincronizará.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'Este servidor no comprueba si hay cambios hechos al mismo tiempo. Evita editar el mismo periodo en dos dispositivos a la vez.';

  @override
  String get s3FormKeyStored => 'Clave guardada';

  @override
  String get s3FormReplaceKey => 'Reemplazar clave';

  @override
  String get s3FormChangeLocationHint =>
      'Para usar otro bucket u otra carpeta, crea un archivador nuevo.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'bucket en la ruta',
      'other': 'bucket en el nombre de host',
    });
    return 'Región $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'No se pudo leer la clave guardada: $detail';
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
      'El servidor rechazó el nombre de usuario o la contraseña de aplicación. Reemplázalos en los ajustes del archivador.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return 'La carpeta $folder no está en el servidor. Si está en un disco que no está montado, monta el disco.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'La carpeta ya no contiene el archivo marcador de este archivador, $marker. Si la carpeta está en un disco que no está montado, monta el disco. De lo contrario, abre los ajustes del archivador y comprueba la carpeta; no quites el archivador: contiene los cambios que aún no se han sincronizado.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'El servidor no indicó ninguna versión (ETag) de $name, así que FlatPlan no puede sincronizar ese archivo de forma segura.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          '$name no es un archivo de texto. Muévelo fuera de la carpeta del archivador.',
      'tooLarge':
          '$name ocupa más de 4 MB. Mueve el archivo fuera de la carpeta del archivador.',
      'other':
          'FlatPlan no puede guardar un archivo llamado $name. Cámbiale el nombre en el servidor.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'El servidor se negó a modificar archivos en esta carpeta (HTTP $status). Comprueba que la cuenta tenga permiso para escribir en ella.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'Al servidor no le queda espacio para esta carpeta.';

  @override
  String get connectWebDavAddressMissing =>
      'Escribe primero la dirección de la carpeta.';

  @override
  String get connectWebDavUserMissing => 'Escribe el nombre de usuario.';

  @override
  String get connectWebDavPasswordMissing =>
      'Escribe la contraseña de aplicación.';

  @override
  String get connectWebDavAddressInvalid =>
      'Esta no es la dirección de una carpeta. Debe empezar con https:// y el nombre del servidor.';

  @override
  String get connectWebDavCredentialsRejected =>
      'El servidor rechazó este nombre de usuario o esta contraseña de aplicación. Compruébalos e inténtalo de nuevo.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return 'Ninguna carpeta WebDAV responde en $address. Comprueba la dirección.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'Esta dirección redirige a $location.';
  }

  @override
  String get connectWebDavUseAddress => 'Usar esta dirección';

  @override
  String get connectWebDavReadOnly =>
      'Esta cuenta puede leer la carpeta, pero no modificar los archivos que contiene.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'El servidor sobrescribe los archivos que ya existen. FlatPlan no puede sincronizarse de forma segura con este servidor.',
      'ignoresIfMatch':
          'El servidor ignora las versiones de los archivos al modificarlos. FlatPlan no puede sincronizarse de forma segura con este servidor.',
      'hidesDotFiles':
          'El servidor no incluye en sus listas los archivos cuyo nombre empieza con un punto. FlatPlan no puede sincronizarse de forma segura con este servidor.',
      'noVersions':
          'El servidor no proporciona versiones de los archivos (ETags). FlatPlan no puede sincronizarse de forma segura con este servidor.',
      'weakVersions':
          'El servidor solo proporciona versiones poco fiables de los archivos, a menudo porque su reloj está atrasado. FlatPlan no puede sincronizarse de forma segura con este servidor.',
      'tagsDiffer':
          'El servidor proporciona versiones distintas para el mismo archivo. FlatPlan no puede sincronizarse de forma segura con este servidor.',
      'other':
          'El servidor rechaza los cambios en un archivo aunque partan de su versión actual. FlatPlan no puede sincronizarse de forma segura con este servidor.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return 'La carpeta $parent tampoco existe. Comprueba la dirección.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'Esta carpeta no contiene el archivo marcador de este archivador. Usa la cuenta con la que se creó el archivador.';

  @override
  String get webDavFormAddress => 'Dirección de la carpeta';

  @override
  String get webDavFormAddressHelpTitle => 'Dónde encontrar la dirección';

  @override
  String get webDavFormAddressHelp =>
      'En Nextcloud, abre «Files» y elige «Files settings» en la parte inferior izquierda. Copia la «WebDAV URL» y añade al final el nombre de la carpeta, por ejemplo, …/remote.php/dav/files/alice/Budget. En otros servidores, usa la dirección WebDAV completa de la carpeta.';

  @override
  String get webDavFormUserName => 'Nombre de usuario';

  @override
  String get webDavFormPassword => 'Contraseña de aplicación';

  @override
  String get webDavFormPasswordHelpTitle =>
      'Cómo crear una contraseña de aplicación';

  @override
  String get webDavFormPasswordHelp =>
      'En Nextcloud, abre «Personal settings» y luego «Security». En «Devices & sessions», escribe un nombre de aplicación y elige «Create new app password»; usa el nombre de usuario y la contraseña que aparecen. En otros servidores, usa tu contraseña, o una contraseña de aplicación si el servidor ofrece esa opción.';

  @override
  String get webDavFormStepSignIn => 'Inicio de sesión';

  @override
  String get webDavFormStepVault => 'Archivador';

  @override
  String get webDavFormSignedIn => 'sesión iniciada';

  @override
  String webDavFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos de periodo encontrados',
      one: '$count archivo de periodo encontrado',
    );
    return '$_temp0';
  }

  @override
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos .yaml o .md más, que también se sincronizarán',
      one: '$count archivo .yaml o .md más, que también se sincronizará',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'Esta carpeta está vacía.';

  @override
  String get webDavFolderMissing => 'Esta carpeta aún no existe.';

  @override
  String get webDavFormCreateFolder => 'Crear carpeta';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan no pudo eliminar sus archivos de prueba $names. Puedes eliminarlos tú.',
      one:
          'FlatPlan no pudo eliminar su archivo de prueba $names. Puedes eliminarlo tú.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored =>
      'La contraseña de aplicación está guardada.';

  @override
  String get webDavFormReplacePassword => 'Reemplazar contraseña';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'No se pudo leer la contraseña guardada: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'Para usar otra carpeta, crea un archivador nuevo.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'El servidor sigue proporcionando una versión poco fiable de $name, a menudo porque su reloj está atrasado. FlatPlan volverá a intentarlo más tarde.';
  }

  @override
  String get webDavFormCheckFolder => 'Comprobar carpeta';

  @override
  String get webDavFormMarkerFound =>
      'La carpeta contiene el archivo marcador de este archivador.';

  @override
  String get webDavFormMarkerMissing =>
      'La carpeta no contiene el archivo marcador de este archivador.';

  @override
  String get webDavFormUseFolder => 'Usar esta carpeta para este archivador';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan comparará todos los archivos de este archivador con esta carpeta: los archivos que estén solo en un lado se copiarán al otro y, donde haya diferencias, se conservarán ambas versiones.';

  @override
  String get webDavFormFolderTaken =>
      'Al guardar, esta carpeta volverá a ser la carpeta del archivador.';
}
