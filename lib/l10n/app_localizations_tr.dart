// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get languageName => 'Türkçe';

  @override
  String get shellNavToday => 'Bugün';

  @override
  String get shellNavStats => 'İstatistikler';

  @override
  String get shellNextPeriod => 'Sonraki dönem';

  @override
  String get shellNavSettings => 'Ayarlar';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsVaultTitle => 'Arşiv';

  @override
  String settingsVaultOpenError({required String detail}) {
    return 'Arşiv açılırken hata oluştu: $detail';
  }

  @override
  String settingsRemoteVaultLocation({required String kind}) {
    return '$kind arşivi';
  }

  @override
  String get settingsVaultHint =>
      'Arşiv, dönem dosyalarının bulunduğu bir klasördür. Kenar çubuğunun altından arşiv değiştirebilir veya arşivleri yönetebilirsiniz.';

  @override
  String get settingsManageVaults => 'Arşivleri yönet';

  @override
  String get settingsLanguageTitle => 'Dil';

  @override
  String settingsLanguageSystem({required String language}) {
    return 'Sistem ($language)';
  }

  @override
  String get settingsLanguageHint =>
      'Buradan bir dil seçmediğiniz sürece FlatPlan sistem dilinizi kullanır.';

  @override
  String get settingsAiTitle => 'Yapay zekâ analizi verileri';

  @override
  String get settingsAiStatsToggle => 'Mevcut dönemin istatistiklerini oluştur';

  @override
  String get settingsAiStatsHint =>
      'Her değişiklikte dönem dosyalarınızın yanına, güncel durumu içeren ve yapay zekâ ile harcama analizinde kullanılmaya hazır bir current_stats.md dosyası yazar. Kapattığınızda dosya silinir.';

  @override
  String get settingsTrackingTitle => 'Etkin takip';

  @override
  String settingsCurrentPeriod({required String name}) {
    return 'Mevcut dönem: $name';
  }

  @override
  String settingsBaseCurrency({required String value}) {
    return 'Ana para birimi: $value';
  }

  @override
  String settingsTotalCategories({required String value}) {
    return 'Toplam kategori: $value';
  }

  @override
  String get settingsNoPeriodTitle => 'Etkin dönem bulunamadı.';

  @override
  String get settingsNoPeriodHint =>
      'Takibe başlamak için bir dönem şablonu oluşturmanız veya yüklemeniz gerekiyor.';

  @override
  String get settingsAboutTitle => 'Hakkında';

  @override
  String get settingsAboutDescription =>
      'FlatPlan, verilerinizi öncelikle kendi cihazınızda tutan bir bütçe uygulamasıdır.';

  @override
  String settingsVersion({required String version}) {
    return 'Sürüm: $version';
  }

  @override
  String get settingsLicenses => 'Açık kaynak lisansları';

  @override
  String get dashboardGreetingMorning => 'Günaydın';

  @override
  String get dashboardGreetingAfternoon => 'İyi günler';

  @override
  String get dashboardGreetingEvening => 'İyi akşamlar';

  @override
  String dashboardGreetingSubtitle({
    required String greeting,
    required String date,
  }) {
    return '$greeting • Son düzenleme: $date';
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
      other: '$count gün kaldı',
      one: '$count gün kaldı',
    );
    return '$_temp0';
  }

  @override
  String dashboardPeriodLength({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '$count gün',
    );
    return '$_temp0';
  }

  @override
  String get dashboardPeriodActions => 'Dönem işlemleri';

  @override
  String get dashboardEditPeriod => 'Dönemi düzenle';

  @override
  String get dashboardManageCategories => 'Kategorileri yönet';

  @override
  String get dashboardBudgetTitle => 'Toplam bütçe (plan)';

  @override
  String dashboardBudgetOf({required String amount}) {
    return '$amount üzerinden';
  }

  @override
  String get dashboardBudgetTooltip =>
      'Planlanan gelirinize kıyasla planlanan giderlerinizin toplamı. Renkler, planlanan bütçenizin güvenlik payını gösterir.';

  @override
  String get dashboardSpentTitle => 'Toplam harcanan (gerçekleşen)';

  @override
  String dashboardSpentVsIncome({required String amount}) {
    return '$amount gelire karşılık';
  }

  @override
  String get dashboardSpentTooltip =>
      'Gerçekleşen gelirinize kıyasla şimdiye kadar gerçekleşen toplam harcamanız. Renkler, mevcut harcamanızın güvenlik payını gösterir.';

  @override
  String get dashboardOverBudgetTitle => 'Bütçe aşımı';

  @override
  String get dashboardOverBudgetNone => 'tüm kategoriler limit dahilinde';

  @override
  String dashboardOverBudgetCount({required int over, required int total}) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total kategoriden $over tanesi limitin üzerinde',
      one: '$total kategoriden $over tanesi limitin üzerinde',
    );
    return '$_temp0';
  }

  @override
  String get dashboardOverBudgetTooltip =>
      'Planı ne kadar aştığınız: her kategoride kendi limitinin üzerinde harcanan tutarların toplamı. Limitinin altında kalan kategoriler bu aşımı dengelemez; dolayısıyla bu, plana ek olarak bulmak zorunda kaldığınız paradır.';

  @override
  String get dashboardFreeMoneyTitle => 'Kullanılabilir para';

  @override
  String get dashboardFreeMoneySubtitle =>
      'gerçekleşen gelir – planlanan giderler';

  @override
  String get dashboardFreeMoneyTooltip =>
      'Şu anda gerçekten serbestçe kullanabileceğiniz net tutar. Gerçekleşen gelirden, dönem için gerekli planlanan giderlerin toplamı çıkarılarak hesaplanır.';

  @override
  String get dashboardSectionMandatory => 'Zorunlu giderler';

  @override
  String get dashboardSectionOptional => 'İsteğe bağlı giderler';

  @override
  String get dashboardSectionIncomes => 'Gelirler';

  @override
  String dashboardTypicalLine({required String amount, required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'yaklaşık $days günde bir',
      one: 'yaklaşık günde bir',
    );
    return 'genellikle $amount, $_temp0';
  }

  @override
  String dashboardTrendOver({required String rate, required String overshoot}) {
    return 'günlük ortalama $rate – tahmini aşım $overshoot';
  }

  @override
  String dashboardTrendWithin({required String rate}) {
    return 'günlük ortalama $rate – bütçe dahilinde';
  }

  @override
  String dashboardPastPace({required String average, required String planned}) {
    return 'günlük ortalama $average, gün başına planlanan $planned';
  }

  @override
  String dashboardPastPaceUnplanned({required String average}) {
    return 'günlük ortalama $average';
  }

  @override
  String get dashboardSyncAttention =>
      'Senkronizasyon dikkatinizi gerektiriyor.';

  @override
  String get dashboardWelcomeTitle => 'FlatPlan\'a hoş geldiniz';

  @override
  String get dashboardNoPeriod => 'Etkin bir takip dönemi bulunamadı.';

  @override
  String get dashboardCreateFirstPeriod => 'İlk dönemi oluştur';

  @override
  String get dashboardVaultUnavailable => 'Arşiv kullanılamıyor';

  @override
  String get dashboardOpenVaultSettings => 'Arşiv ayarlarını aç';

  @override
  String get dashboardCheckAgain => 'Check again';

  @override
  String get dashboardEmptyFolderHint =>
      'If you emptied the folder on purpose, FlatPlan can start again in it.';

  @override
  String get dashboardUseEmptyFolder => 'Use this folder as it is';

  @override
  String get commonPlannedExceedsLimit => 'Planlanan giderler limiti aşıyor';

  @override
  String categoryTileDailyLeft({required String amount}) {
    return 'gün başına $amount kaldı';
  }

  @override
  String categoryTileSafePerShop({required String amount}) {
    return 'alışveriş başına $amount harcanabilir';
  }

  @override
  String get categoryTilePlannedCompleted => 'Planlanan gider: tamamlandı';

  @override
  String get categoryTilePlannedPending => 'Planlanan gider: bekliyor';

  @override
  String get categoryTilePlannedOverdue => 'Planlanan gider: gecikmiş';

  @override
  String periodLoadBanner({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dönem dosyası okunamadı',
      one: '$count dönem dosyası okunamadı',
    );
    return '$_temp0';
  }

  @override
  String get periodLoadViewDetails => 'Ayrıntıları göster';

  @override
  String get periodLoadListHint =>
      'Bu dosyalar dönemler klasöründe bulunuyor ancak okunamadı. Dosyalara dokunulmadı – düzeltin veya klasörden kaldırın, ardından uygulamayı yeniden başlatın.';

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
    return 'satır $line, sütun $column: $detail';
  }

  @override
  String get periodLoadNotAMapping =>
      'en üst düzey, anahtar: değer satırlarından oluşmuyor';

  @override
  String periodLoadFieldMissing({required int line, required String field}) {
    return 'satır $line: “$field” alanı eksik';
  }

  @override
  String periodLoadFieldInvalid({
    required int line,
    required String field,
    required String detail,
  }) {
    return 'satır $line: “$field” alanı geçersiz: $detail';
  }

  @override
  String get tagChipNoComment => 'Not yok';

  @override
  String get topTagsTitle => 'Öne çıkan etiketler';

  @override
  String get topTagsTooltip =>
      'Ödeme notlarındaki her #etiket için harcama: bu dönemde ve tüm dönemlerin toplamında. Birden fazla etiketi olan bir ödeme, etiketlerinin her birinde tam tutarıyla sayılır.';

  @override
  String get topTagsPeriodColumn => 'dönem';

  @override
  String get topTagsTotalColumn => 'toplam';

  @override
  String get commonCancel => 'İptal';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonAdd => 'Ekle';

  @override
  String commonAmountInvalid({required String example}) {
    return 'Bir sayı girin, ör. $example';
  }

  @override
  String commonLoadError({required String detail}) {
    return 'Hata: $detail';
  }

  @override
  String get commonPeriodNotFound => 'Dönem bulunamadı.';

  @override
  String get categoryDetailCategoryNotFound => 'Kategori bulunamadı.';

  @override
  String categoryDetailSummaryExpense({
    required String spent,
    required String limit,
  }) {
    return 'Harcanan: $spent / Limit: $limit';
  }

  @override
  String categoryDetailSummaryIncome({
    required String received,
    required String expected,
  }) {
    return 'Alınan: $received / Beklenen: $expected';
  }

  @override
  String categoryDetailExtra({required String amount}) {
    return 'Fazla: $amount';
  }

  @override
  String categoryDetailRemaining({required String amount}) {
    return 'Kalan: $amount';
  }

  @override
  String categoryDetailPaidAmount({required String amount}) {
    return 'ödenen $amount';
  }

  @override
  String categoryDetailReceivedAmount({required String amount}) {
    return 'alınan $amount';
  }

  @override
  String get categoryDetailEdit => 'Düzenle';

  @override
  String get categoryDetailRemove => 'Sil';

  @override
  String get categoryDetailRemovePlannedTitle => 'Planlanan gider silinsin mi?';

  @override
  String categoryDetailRemovePlannedBody({required String description}) {
    return '“$description” kaydı ve varsa ona bağlı gerçekleşen ödeme silinecek.';
  }

  @override
  String get categoryDetailRemoveIncome => 'Geliri sil';

  @override
  String get categoryDetailRemoveExpense => 'Gideri sil';

  @override
  String get categoryDetailAmountLabel => 'Tutar';

  @override
  String get categoryDetailCommentLabel => 'Not / Satıcı (isteğe bağlı)';

  @override
  String get categoryDetailPlannedIncomesTitle => 'Planlanan gelirler';

  @override
  String get categoryDetailPlannedExpensesTitle => 'Planlanan giderler';

  @override
  String get categoryDetailActualIncomeTitle => 'Gerçekleşen gelir';

  @override
  String get categoryDetailActualSpendingTitle => 'Gerçekleşen harcama';

  @override
  String get categoryDetailNoPlannedIncomes => 'Planlanan gelir yok.';

  @override
  String get categoryDetailNoPlannedExpenses => 'Planlanan gider yok.';

  @override
  String get categoryDetailNoActualIncome => 'Henüz gerçekleşen gelir yok.';

  @override
  String get categoryDetailNoActualSpending => 'Henüz gerçekleşen harcama yok.';

  @override
  String get budgetScalePerDayLeft => 'gün başına kalan';

  @override
  String get budgetScaleAveragedPerDay => 'günlük ortalama';

  @override
  String budgetScalePlannedPerDay({required String amount}) {
    return 'gün başına planlanan $amount';
  }

  @override
  String budgetScaleAmountPerDay({required String amount}) {
    return 'günde $amount';
  }

  @override
  String budgetScaleOverLimit({required String amount}) {
    return '$amount limit aşımı';
  }

  @override
  String budgetScaleBasedOnPeriods({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Son $count döneminize dayanır.',
      one: 'Son $count döneminize dayanır.',
    );
    return '$_temp0';
  }

  @override
  String get budgetScaleSafePerShop => 'alışveriş başına harcanabilir';

  @override
  String budgetScaleUsualShop({required String amount}) {
    return 'olağan alışveriş $amount';
  }

  @override
  String get budgetScaleTypicalPurchase => 'tipik harcama';

  @override
  String budgetScaleLimit({required String amount}) {
    return 'Limit $amount';
  }

  @override
  String get budgetScaleBudgetRow => 'Bütçe';

  @override
  String get budgetScaleForecastRow => 'Tahmin';

  @override
  String budgetScaleForecast({
    required String rate,
    required String projected,
    required String verdict,
  }) {
    return 'Önceki dönemin harcama hızıyla $rate → $projected · $verdict';
  }

  @override
  String budgetScaleOverBudget({required String amount}) {
    return '$amount bütçe aşımı';
  }

  @override
  String budgetScaleUnderLimit({required String amount}) {
    return 'limitin $amount altında';
  }

  @override
  String budgetScaleSpent({required String amount}) {
    return 'Harcanan $amount';
  }

  @override
  String budgetScaleReserveTooltip({required int share, required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Son $count döneminizde küçük harcamaların bütçedeki payı en fazla %$share oldu.',
      one:
          'Son $count döneminizde küçük harcamaların bütçedeki payı en fazla %$share oldu.',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleReserve({required String amount, required int share}) {
    return 'Küçük harcamalar $amount · limitteki payı %$share';
  }

  @override
  String get budgetScaleReserveUsedUp =>
      'Küçük harcamalar için ayrılan tutar tükendi';

  @override
  String budgetScaleShops({
    required String amount,
    required String trips,
    required String basket,
    required String cadence,
  }) {
    return 'Alışverişler $amount = $trips × $basket · $cadence';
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
      other: '$daysString günde bir',
      one: 'günde bir',
    );
    return '$_temp0';
  }

  @override
  String budgetScaleRemaining({required String amount}) {
    return 'Kalan $amount';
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
      other: '$purchases geçmiş harcamaya göre',
      one: '$purchases geçmiş harcamaya göre',
    );
    return 'Kalan $amount ≈ $count × $typical · $_temp0';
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
      other: '$purchases geçmiş harcamaya göre',
      one: '$purchases geçmiş harcamaya göre',
    );
    return 'Kalan $amount < 1 × $typical · $_temp0';
  }

  @override
  String get plannedPaymentTitlePaid => 'Ödendi olarak işaretle';

  @override
  String get plannedPaymentTitleReceived => 'Alındı olarak işaretle';

  @override
  String plannedPaymentPlanned({required String amount}) {
    return 'Planlanan $amount';
  }

  @override
  String get plannedPaymentAmountPaid => 'Ödenen tutar';

  @override
  String get plannedPaymentAmountReceived => 'Alınan tutar';

  @override
  String get plannedPaymentConfirmPaid => 'Ödendi olarak işaretle';

  @override
  String get plannedPaymentConfirmReceived => 'Alındı olarak işaretle';

  @override
  String get categoryEditorBackTooltip => 'Döneme dön';

  @override
  String get categoryEditorTitle => 'Kategorileri yönet';

  @override
  String get categoryEditorAddCategory => 'Kategori ekle';

  @override
  String categoryEditorCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kategori tanımlı',
      one: '$count kategori tanımlı',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorEmptyTitle => 'Henüz kategori yok';

  @override
  String get categoryEditorEmptyHint =>
      'Başlamak için “Kategori ekle” düğmesine dokunun.';

  @override
  String get categoryEditorDeleteTitle => 'Kategoriyi sil';

  @override
  String categoryEditorDeleteBodyExpense({required String name}) {
    return '“$name” kategorisini silmek istediğinizden emin misiniz? Bu kategorideki tüm planlanan ve kaydedilen giderler kaybolacak.';
  }

  @override
  String categoryEditorDeleteBodyIncome({required String name}) {
    return '“$name” kategorisini silmek istediğinizden emin misiniz? Bu kategorideki tüm planlanan ve kaydedilen gelirler kaybolacak.';
  }

  @override
  String get categoryEditorDeleteConfirm => 'Sil';

  @override
  String categoryEditorDeleted({required String name}) {
    return '“$name” kategorisi silindi';
  }

  @override
  String get categoryEditorBadgeMandatory => 'Zorunlu';

  @override
  String get categoryEditorBadgeOptional => 'İsteğe bağlı';

  @override
  String get categoryEditorBadgeIncome => 'Gelir';

  @override
  String categoryEditorLimitBadge({required String amount}) {
    return 'Limit: $amount';
  }

  @override
  String categoryEditorExpectedBadge({required String amount}) {
    return '$amount bekleniyor';
  }

  @override
  String get categoryEditorDailyAllowanceTooltip => 'Günlük bütçe etkin';

  @override
  String categoryEditorPlannedExpensesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planlanan gider',
      one: '$count planlanan gider',
    );
    return '$_temp0';
  }

  @override
  String categoryEditorPlannedIncomesTooltip({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planlanan gelir',
      one: '$count planlanan gelir',
    );
    return '$_temp0';
  }

  @override
  String get categoryEditorDeleteTooltip => 'Kategoriyi sil';

  @override
  String get categoryDialogTitleEdit => 'Kategoriyi düzenle';

  @override
  String get categoryDialogTitleNew => 'Yeni kategori';

  @override
  String get categoryDialogNameLabel => 'Kategori adı';

  @override
  String get categoryDialogNameHint => 'ör. Market, Kira';

  @override
  String get categoryDialogDescriptionLabel => 'Açıklama (isteğe bağlı)';

  @override
  String get categoryDialogLimitLabel => 'Harcama limiti (isteğe bağlı)';

  @override
  String get categoryDialogExpectedLabel => 'Beklenen tutar (isteğe bağlı)';

  @override
  String get categoryDialogLimitHint => 'ör. 500,00';

  @override
  String get categoryDialogTypeLabel => 'Kategori türü';

  @override
  String get categoryDialogTypeMandatory => 'Zorunlu gider';

  @override
  String get categoryDialogTypeOptional => 'İsteğe bağlı gider';

  @override
  String get categoryDialogTypeIncome => 'Gelir';

  @override
  String get categoryDialogDailyAllowance => 'Günlük bütçe';

  @override
  String get categoryDialogDailyAllowanceHint =>
      'Bu kategori için gün başına kalan bütçeyi gösterir.';

  @override
  String get categoryDialogThresholdLabel => 'Büyük alışveriş eşiği';

  @override
  String get categoryDialogThresholdHelper =>
      'Bu tutar ve üzeri alışveriş, altı ise küçük harcama sayılır. Alışveriş başına öneri istemiyorsanız boş bırakın.';

  @override
  String categoryDialogThresholdHelperSuggested({required String amount}) {
    return 'Geçmişinize göre önerilen: $amount – bu tutar ve üzeri alışveriş, altı ise küçük harcama sayılır. Alışveriş başına öneri istemiyorsanız boş bırakın.';
  }

  @override
  String categoryDialogUpdated({required String name}) {
    return '“$name” kategorisi güncellendi';
  }

  @override
  String get categoryDialogRemovedElsewhere =>
      'This category was removed elsewhere, so the change was not applied';

  @override
  String categoryDialogAdded({required String name}) {
    return '“$name” kategorisi eklendi';
  }

  @override
  String periodDialogCreated({required String name}) {
    return '“$name” dönemi oluşturuldu.';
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
    return '$name dönemine başarıyla geçildi.';
  }

  @override
  String periodDialogUpdated({required String name}) {
    return '“$name” dönemi güncellendi.';
  }

  @override
  String get periodDialogStartDate => 'Başlangıç tarihi:';

  @override
  String get periodDialogEditTitle => 'Dönemi düzenle';

  @override
  String get periodDialogNameLabel => 'Dönem adı';

  @override
  String get periodDialogEditPreviousEnds =>
      'Önceki dönem, bu başlangıç tarihinden bir gün önce sona erecek.';

  @override
  String periodDialogEditMovesPast({required String names}) {
    return 'Bu değişiklik, dönemin diğer dönemlere göre yerini değiştirir: $names. Dönemler başlangıç tarihine göre sıralanır; bu nedenle kenar çubuğundaki sıra ve mevcut dönem değişebilir.';
  }

  @override
  String periodDialogQuotedName({required String name}) {
    return '“$name”';
  }

  @override
  String periodDialogNamesAnd({required String rest, required String last}) {
    return '$rest ve $last';
  }

  @override
  String get periodDialogCreateFirstTitle => 'İlk dönemi oluştur';

  @override
  String get periodDialogCreateFirstNameLabel => 'Dönem adı (ör. Şubat 2026)';

  @override
  String get periodDialogCurrencyLabel => 'Ana para birimi (ör. EUR, USD)';

  @override
  String get periodDialogCreateFirstEndDate =>
      'Bitiş tarihi otomatik olarak hesaplanır: başlangıçtan itibaren 30 gün veya sonraki dönem başlayana kadar.';

  @override
  String get periodDialogCreateConfirm => 'Oluştur';

  @override
  String get periodDialogGenerateTitle => 'Sonraki dönemi oluştur';

  @override
  String get periodDialogGenerateNameLabel =>
      'Yeni dönemin adı (ör. Mart 2026)';

  @override
  String periodDialogGenerateCarriedOver({required String template}) {
    return 'Kategoriler ve yinelenen planlanan ödemeler “$template” döneminden devredilir. Tek seferlik ödemeler ve harcamalar devredilmez.';
  }

  @override
  String get periodDialogGeneratePreviousEnds =>
      'Önceki dönem, bu başlangıç tarihinden bir gün önce otomatik olarak sona erecek.';

  @override
  String get periodDialogGenerateConfirm => 'Oluştur';

  @override
  String plannedExpenseDueDayOfMonth({
    required int day,
    required String ordinal,
  }) {
    String _temp0 = intl.Intl.selectLogic(ordinal, {
      'one': 'ayın $day. günü',
      'two': 'ayın $day. günü',
      'few': 'ayın $day. günü',
      'other': 'ayın $day. günü',
    });
    return '$_temp0';
  }

  @override
  String get plannedExpenseTitleEdit => 'Planlanan gideri düzenle';

  @override
  String get plannedExpenseTitleNew => 'Yeni planlanan gider';

  @override
  String get plannedExpenseDescriptionLabel => 'Açıklama';

  @override
  String get plannedExpenseDescriptionHint => 'ör. Kira, Sigorta';

  @override
  String get plannedExpenseAmountLabel => 'Tutar';

  @override
  String get plannedExpenseAmountHint => 'ör. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Son ödeme tarihi';

  @override
  String get plannedExpenseDueTypeDayOfMonth => 'Ayın günü';

  @override
  String get plannedExpenseDueTypeExact => 'Belirli bir tarih';

  @override
  String get plannedExpenseDayLabel => 'Gün (1-31)';

  @override
  String get plannedExpenseDateLabel => 'Tarih';

  @override
  String get plannedExpenseDatePlaceholder => 'Tarih seçin';

  @override
  String plannedExpenseUpdated({required String description}) {
    return '“$description” adlı planlanan gider güncellendi';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'This planned expense was removed elsewhere, so the change was not applied';

  @override
  String plannedExpenseAdded({required String description}) {
    return '“$description” adlı planlanan gider eklendi';
  }

  @override
  String get statsTitle => 'İstatistikler';

  @override
  String get statsNoPeriods => 'Henüz grafikte gösterilecek dönem yok.';

  @override
  String get statsAllPeriods => 'Tüm dönemler';

  @override
  String statsRangeSpan({required String start, required String end}) {
    return '$start – $end';
  }

  @override
  String get statsRangeTitle => 'Dönem aralığı';

  @override
  String get statsRangeFromTo => 'Başlangıç – bitiş';

  @override
  String get statsRangeApply => 'Uygula';

  @override
  String get statsSubjectAll => 'Tümü (harcanan ve kazanılan)';

  @override
  String get statsGroupTotals => 'TOPLAMLAR';

  @override
  String get statsGroupExpenses => 'GİDERLER';

  @override
  String get statsGroupIncome => 'GELİRLER';

  @override
  String get statsGroupTags => 'ETİKETLER';

  @override
  String get statsSearchHint => 'Ara…';

  @override
  String get statsLineSpent => 'Harcanan';

  @override
  String get statsLineEarned => 'Kazanılan';

  @override
  String get statsNoPeriodsInRange => 'Bu aralıkta dönem yok.';

  @override
  String get statsNothingRecorded =>
      'Bu aralıkta seçili öğeler için kayıt yok.';

  @override
  String statsPaymentCount({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ödeme',
      one: '$count ödeme',
    );
    return '$_temp0';
  }

  @override
  String get statsPaymentsEmpty => 'Bu dönemde kayıt yok.';

  @override
  String get statsPaymentsClose => 'Kapat';

  @override
  String statsChartTooltipLimit({required String amount}) {
    return 'limit  $amount';
  }

  @override
  String syncProblemTls({required String host, required String detail}) {
    return '$host sunucusuyla güvenli bağlantı kurulamadı: $detail';
  }

  @override
  String syncProblemTimeout({required String host, required int seconds}) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$host sunucusu $seconds sn içinde yanıt vermedi.',
      one: '$host sunucusu $seconds sn içinde yanıt vermedi.',
    );
    return '$_temp0';
  }

  @override
  String syncProblemNetwork({required String host, required String detail}) {
    return '$host sunucusuna ulaşılamadı: $detail';
  }

  @override
  String syncProblemBusy({required String host, required int status}) {
    return '$host sunucusu $status yanıtı verdi; daha sonra yeniden denenecek.';
  }

  @override
  String get syncProblemRateLimited =>
      'GitHub, FlatPlan\'dan yavaşlamasını istedi; daha sonra yeniden denenecek.';

  @override
  String syncProblemAuthRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'Token GitLab tarafından reddedildi. Arşiv ayarlarından yenisiyle değiştirin.',
      'github':
          'Token GitHub tarafından reddedildi. Arşiv ayarlarından yenisiyle değiştirin.',
      'other':
          'Token sunucu tarafından reddedildi. Arşiv ayarlarından yenisiyle değiştirin.',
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
          'Token GitLab tarafından reddedildi: $reason. Arşiv ayarlarından yenisiyle değiştirin.',
      'github':
          'Token GitHub tarafından reddedildi: $reason. Arşiv ayarlarından yenisiyle değiştirin.',
      'other':
          'Token sunucu tarafından reddedildi: $reason. Arşiv ayarlarından yenisiyle değiştirin.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemCertificate({required String host}) {
    return '$host sunucusunun sertifikası güvenilir değil veya değişmiş. Sertifikaya güvenmek için arşiv ayarlarını açın.';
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
      'gitlab': 'GitLab beklenmeyen bir yanıt verdi: $detail',
      'github': 'GitHub beklenmeyen bir yanıt verdi: $detail',
      'other': 'Sunucu beklenmeyen bir yanıt verdi: $detail',
    });
    return '$_temp0';
  }

  @override
  String syncProblemBlobIdMissing({required String path}) {
    return 'GitLab, $path dosyası için blob kimliği döndürmedi';
  }

  @override
  String syncProblemRedirected({
    required String provider,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github': 'GitHub, $location adresine yönlendiriyor.',
      'other': 'Sunucu, $location adresine yönlendiriyor.',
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
          'GitHub, HTTP $status yanıtı verdi ancak nereye yönlendirdiğini belirtmedi.',
      'other':
          'Sunucu, HTTP $status yanıtı verdi ancak nereye yönlendirdiğini belirtmedi.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRenamed({
    required String repository,
    required String newName,
  }) {
    return '$repository deposunun adı $newName olarak değiştirildi. Bu depo için yeni bir arşiv oluşturun.';
  }

  @override
  String syncProblemMoved({required String repository}) {
    return '$repository deposu taşındı. Bu depo için yeni bir arşiv oluşturun.';
  }

  @override
  String syncProblemRepositoryMissing({
    required String provider,
    required String repository,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          '$repository deposu bulunamadı veya token bu depoyu göremiyor. Depo yeniden adlandırılmış veya silinmiş olabilir.',
      'other':
          '$repository deposu bulunamadı. Depo yeniden adlandırılmış veya silinmiş olabilir.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemRepositoryReplaced({required String repository}) {
    return '$repository artık bu arşivin oluşturulduğu depo değil. Yeni bir arşiv oluşturun.';
  }

  @override
  String syncProblemRepositoryArchived({required String repository}) {
    return '$repository deposu GitHub\'da arşivlenmiş, bu nedenle depoya hiçbir değişiklik gönderilemez.';
  }

  @override
  String syncProblemBranchMissing({
    required String branch,
    required String repository,
  }) {
    return '“$branch” dalı $repository deposunda bulunamadı.';
  }

  @override
  String syncProblemNotAFolder({required String path}) {
    return '“$path” bir klasör değil, dosya.';
  }

  @override
  String syncProblemPartialListing({required String folder}) {
    return 'GitHub, “$folder” klasörünün yalnızca bir kısmını listeledi; bu nedenle FlatPlan bu klasörü senkronize etmeyecek.';
  }

  @override
  String syncProblemPushRefused({
    required String provider,
    required String branch,
    required String detail,
  }) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'GitLab, “$branch” dalına değişiklik gönderilmesini reddetti: $detail. Başka bir dal veya Maintainer rolüne sahip bir token kullanın.',
      'github':
          'GitHub, “$branch” dalına değişiklik gönderilmesini reddetti: $detail. Token için Contents: Read and write izninin verildiğini ve dalın korumalı olmadığını kontrol edin.',
      'other':
          'Sunucu, “$branch” dalına değişiklik gönderilmesini reddetti: $detail. Token için write:repository izninin verildiğini ve dalın korumalı olmadığını kontrol edin.',
    });
    return '$_temp0';
  }

  @override
  String get syncProblemKeptChanging =>
      'Uzak depo senkronizasyon sırasında sürekli değişti; daha sonra yeniden denenecek.';

  @override
  String get syncProblemUnknown => 'Bir sorun oluştu.';

  @override
  String get syncStatusSyncing => 'Senkronize ediliyor…';

  @override
  String get syncStatusOffline => 'Çevrimdışı';

  @override
  String syncStatusPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değişiklik bekliyor',
      one: '$count değişiklik bekliyor',
    );
    return '$_temp0';
  }

  @override
  String get syncStatusFailed => 'Senkronizasyon başarısız oldu';

  @override
  String syncStatusFailedWith({required String problem}) {
    return 'Senkronizasyon başarısız oldu: $problem';
  }

  @override
  String get syncStatusNever => 'Henüz senkronize edilmedi';

  @override
  String get syncStatusSyncedNow => 'Az önce senkronize edildi';

  @override
  String syncStatusSyncedMinutes({required int minutes}) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes dk önce senkronize edildi',
      one: '$minutes dk önce senkronize edildi',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedHours({required int hours}) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours sa önce senkronize edildi',
      one: '$hours sa önce senkronize edildi',
    );
    return '$_temp0';
  }

  @override
  String syncStatusSyncedDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days gün önce senkronize edildi',
      one: '$days gün önce senkronize edildi',
    );
    return '$_temp0';
  }

  @override
  String get vaultSwitcherNeedsAttention => 'Dikkat gerektiriyor';

  @override
  String get vaultSwitcherTooltip => 'Arşiv değiştir';

  @override
  String get vaultSwitcherManage => 'Arşivleri yönet…';

  @override
  String get vaultsDefaultName => 'Bütçem';

  @override
  String get vaultsLastNotRemovable => 'Son arşiv kaldırılamaz.';

  @override
  String get vaultAccessKindUnsupported =>
      'Bu arşiv türü bu sürümde desteklenmiyor.';

  @override
  String get vaultAccessSecretMissing =>
      'Arşiv ayarlarından bu arşivde yeniden oturum açın.';

  @override
  String vaultAccessFolderMissing({required String path}) {
    return '“$path” klasörü bulunamadı. Klasörü arşiv ayarlarından yeniden seçin.';
  }

  @override
  String vaultFolderEmptied({required String path}) {
    return 'The vault folder \"$path\" has no period files any more. If it is on a disk or a network share, connect it again.';
  }

  @override
  String vaultAccessFolderDenied({required String path}) {
    return 'FlatPlan “$path” klasörünü açamadı: erişim reddedildi. Klasörü arşiv ayarlarından yeniden seçin.';
  }

  @override
  String vaultAccessFolderDeniedDetail({
    required String path,
    required String detail,
  }) {
    return 'FlatPlan “$path” klasörünü açamadı ($detail). Klasörü arşiv ayarlarından yeniden seçin.';
  }

  @override
  String get vaultAccessOpenFailed => 'Bu arşiv açılamadı.';

  @override
  String vaultAccessOpenFailedDetail({required String detail}) {
    return 'Bu arşiv açılamadı: $detail';
  }

  @override
  String vaultBannerBrokenRegistry({required String file}) {
    return 'Arşiv listeniz okunamadı. Liste $file dosyasına taşındı ve yeni bir liste oluşturuldu. Dönem dosyalarınıza dokunulmadı.';
  }

  @override
  String get vaultBannerDismiss => 'Kapat';

  @override
  String vaultBannerPending({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değişiklik senkronize edilmeyi bekliyor.',
      one: '$count değişiklik senkronize edilmeyi bekliyor.',
    );
    return '$_temp0';
  }

  @override
  String get vaultBannerOpenSettings => 'Arşiv ayarlarını aç';

  @override
  String vaultRemoveTitle({required String name}) {
    return '“$name” arşivi kaldırılsın mı?';
  }

  @override
  String get vaultRemoveBody =>
      'Bu arşiv FlatPlan\'dan kaldırılacak. Dosyalarınız silinmez.';

  @override
  String get vaultRemoveConfirm => 'Kaldır';

  @override
  String vaultRemoveFailed({required String name, required String detail}) {
    return '“$name” arşivi kaldırılamadı: $detail';
  }

  @override
  String get vaultRemoveAction => 'Kaldır';

  @override
  String get vaultListTitle => 'Arşivler';

  @override
  String get vaultListNewVault => 'Yeni arşiv';

  @override
  String get vaultListCurrent => 'Kullanımda';

  @override
  String get vaultListNeedsAttention => 'Dikkat gerektiriyor';

  @override
  String get vaultListSyncNow => 'Şimdi senkronize et';

  @override
  String get vaultListEdit => 'Düzenle';

  @override
  String get vaultKindLocal => 'Yerel klasör';

  @override
  String vaultKindUnsupported({required String kind}) {
    return 'Desteklenmeyen ($kind)';
  }

  @override
  String vaultKindTokenExpired({required String date}) {
    return 'Token süresi $date tarihinde doldu';
  }

  @override
  String get vaultKindTokenExpiresToday => 'Token süresi bugün doluyor';

  @override
  String get vaultKindTokenExpiresTomorrow => 'Token süresi yarın doluyor';

  @override
  String vaultKindTokenExpiresInDays({required int days}) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Token süresi $days gün sonra doluyor',
      one: 'Token süresi $days gün sonra doluyor',
    );
    return '$_temp0';
  }

  @override
  String vaultKindTokenExpiresOn({required String date}) {
    return 'Token süresi $date tarihinde doluyor';
  }

  @override
  String get vaultFormTitleNew => 'Yeni arşiv';

  @override
  String get vaultFormTitleEdit => 'Arşivi düzenle';

  @override
  String get vaultFormMissing => 'Bu arşiv artık yok.';

  @override
  String get vaultFormUnsupported =>
      'Bu arşiv türü bu sürümde desteklenmiyor. Açmak için FlatPlan\'ı güncelleyin.';

  @override
  String get vaultFormSelectFolder => 'Arşiv klasörünü seç';

  @override
  String get vaultFormFolderDefault =>
      'Klasör seçilene kadar uygulamanın içinde saklanır.';

  @override
  String get vaultFormChooseFolder => 'Klasör seç…';

  @override
  String get vaultFormStoredOnDevice =>
      'Bu arşiv bu cihazda, uygulamanın içinde saklanıyor.';

  @override
  String get connectAddressMissing => 'Önce sunucu adresini girin.';

  @override
  String get connectTokenMissing => 'Önce bir erişim tokeni girin.';

  @override
  String connectTokenRejected({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'gitlab':
          'Bu token GitLab tarafından reddedildi. Kontrol edip yeniden deneyin.',
      'github':
          'Bu token GitHub tarafından reddedildi. Kontrol edip yeniden deneyin.',
      'other':
          'Bu token sunucu tarafından reddedildi. Kontrol edip yeniden deneyin.',
    });
    return '$_temp0';
  }

  @override
  String get connectCannotPush =>
      'Bu depoyu okuyabilirsiniz ancak depoya değişiklik gönderemezsiniz.';

  @override
  String get connectRepositoryArchived =>
      'Bu depo sunucuda arşivlenmiş, bu nedenle depoya hiçbir değişiklik gönderilemez.';

  @override
  String connectTokenReadOnly({required String provider}) {
    String _temp0 = intl.Intl.selectLogic(provider, {
      'github':
          'Bu token okuyabiliyor ancak yazamıyor. Contents: Read and write iznine sahip bir token oluşturun.',
      'other':
          'Bu token okuyabiliyor ancak yazamıyor. Repository: Read and Write iznine sahip bir token oluşturun.',
    });
    return '$_temp0';
  }

  @override
  String get connectClassicTokenWithoutRepo =>
      'Bu classic token özel depolara erişemiyor. Aşağıdaki düğmeyle bir fine-grained token oluşturun.';

  @override
  String get connectLegacyTokenWithoutApi =>
      'Bu legacy token için “api” kapsamı gerekiyor. Bu kapsama sahip yeni bir token veya aşağıda listelenen izinlere sahip bir fine-grained token oluşturun.';

  @override
  String connectNoGiteaApi({required String address}) {
    return '$address adresinde Gitea veya Forgejo API\'si bulunamadı. Adresi kontrol edin.';
  }

  @override
  String connectServerRedirects({required String server}) {
    return 'Sunucu, $server adresine yönlendiriyor. Bunun yerine o adresi kullanın.';
  }

  @override
  String connectServerTooOld({
    required String version,
    required int minimumMinor,
  }) {
    return 'Bu sunucuda $version sürümü çalışıyor; FlatPlan için Gitea veya Forgejo 1.$minimumMinor ya da daha yeni bir sürüm gerekiyor.';
  }

  @override
  String connectRemoteBusy({required String host, required int status}) {
    return '$host sunucusu $status yanıtı verdi. Biraz sonra yeniden deneyin.';
  }

  @override
  String get connectRemoteRateLimited =>
      'GitHub, FlatPlan\'dan yavaşlamasını istedi. Biraz sonra yeniden deneyin.';

  @override
  String connectUnexpected({required String detail}) {
    return 'Beklenmeyen hata: $detail';
  }

  @override
  String get connectFolderChecking => 'Klasör kontrol ediliyor…';

  @override
  String connectFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dönem dosyası bulundu',
      one: '$count dönem dosyası bulundu',
    );
    return '$_temp0';
  }

  @override
  String get connectFolderEmpty =>
      'Burada henüz dönem dosyası yok, ilk senkronizasyonda oluşturulacak';

  @override
  String get connectFolderMissing =>
      'Klasör bulunamadı, ilk senkronizasyonda oluşturulacak';

  @override
  String get connectFolderNewRepository =>
      'Yeni depo; dal ilk senkronizasyonda oluşturulacak';

  @override
  String get connectFolderUnreadable => 'Klasör okunamadı';

  @override
  String get connectListHintPublicRepository =>
      'Depo herkese açık mı? owner/repo yolunu yapıştırın.';

  @override
  String get connectListHintNoPrivateRepositories =>
      'Bu token ile erişilebilen özel depo yok. Token oluştururken “Repository access” altında bir depo seçin veya owner/repo yolunu yapıştırın.';

  @override
  String get remoteFormConnect => 'Bağlan';

  @override
  String get remoteFormTokenStored => 'Token kayıtlı';

  @override
  String get remoteFormReplaceToken => 'Token değiştir';

  @override
  String get remoteFormConnected => 'Bağlandı';

  @override
  String get remoteFormTokenVerified => 'Token doğrulandı';

  @override
  String get remoteFormHttpAllowed =>
      'Dahili sunucular için http:// kullanılabilir.';

  @override
  String get remoteFormTokenHelpTitle => 'Token nasıl oluşturulur?';

  @override
  String get remoteFormStepToken => 'Token';

  @override
  String get remoteFormStepRepository => 'Depo';

  @override
  String get remoteFormStepLocation => 'Konum';

  @override
  String get remoteFormLocation => 'Konum';

  @override
  String get remoteFormChangeLocationHint =>
      'Farklı bir depo veya klasör kullanmak için yeni bir arşiv oluşturun.';

  @override
  String get remoteFormTrustedCertificate => 'Güvenilen sertifika';

  @override
  String get remoteFormTrustAgain => 'Yeniden güven';

  @override
  String get remoteFormBranch => 'Dal';

  @override
  String get remoteFormBranchWillBeCreated =>
      'İlk senkronizasyonda oluşturulacak';

  @override
  String get remoteFormRepository => 'Depo';

  @override
  String get remoteFormFolder => 'Klasör';

  @override
  String get remoteFormFolderHelper =>
      'Boş bırakılırsa deponun kök klasörü kullanılır.';

  @override
  String get vaultFormName => 'Ad';

  @override
  String get vaultFormNameRequired => 'Arşive bir ad verin.';

  @override
  String get vaultFormCreateVault => 'Arşiv oluştur';

  @override
  String get remoteFormBack => 'Geri';

  @override
  String vaultFormSaveFailed({required String detail}) {
    return 'Arşiv kaydedilemedi: $detail';
  }

  @override
  String remoteFormStoredTokenUnreadable({required String detail}) {
    return 'Kayıtlı token okunamadı: $detail';
  }

  @override
  String get remoteFormTrustTitle => 'Bu sertifikaya güvenilsin mi?';

  @override
  String remoteFormTrustIntro({required String host}) {
    return '$host sunucusu, sisteminizin güvenmediği bir sertifika sundu.';
  }

  @override
  String remoteFormTrustSubject({required String subject}) {
    return 'Konu: $subject';
  }

  @override
  String remoteFormTrustFingerprint({required String fingerprint}) {
    return 'SHA-256: $fingerprint';
  }

  @override
  String get remoteFormTrustWarning =>
      'Yalnızca bu sertifika kabul edilecek. Güvenmeden önce parmak izini sunucunuzdakiyle karşılaştırın.';

  @override
  String get remoteFormTrustConfirm => 'Güven';

  @override
  String get gitlabFormSelfHosted => 'Kendi barındırdığınız sunucu';

  @override
  String get gitlabFormInstanceUrl => 'Sunucu URL\'si';

  @override
  String get gitlabFormProject => 'Proje';

  @override
  String get gitlabFormProjectHint =>
      'Aramak için yazın veya group/repo yolunu yapıştırın';

  @override
  String get gitlabFormAvatarsForbidden =>
      'Proje logoları için token üzerinde Avatar: Read izni gerekiyor; logoların yerine baş harfler gösteriliyor.';

  @override
  String get gitlabFormFineGrainedTitle => 'Fine-grained token (önerilen)';

  @override
  String get gitlabFormFineGrainedHelp =>
      'User settings → Access → Personal access tokens → Generate token → Fine-grained. “Group and project access” altında arşivin deposunu seçin, ardından Project: Read, Branch: Read, Repository: Read ve Commit: Create izinlerini verin; proje logolarını görmek için Avatar: Read iznini de ekleyin. User sekmesinde Project: Read iznini verin. GitLab 19.2 sürümünden itibaren tüm planlarda kullanılabilir.';

  @override
  String get gitlabFormLegacyTitle => 'Legacy token';

  @override
  String get gitlabFormLegacyHelp =>
      'Kapsam: “api”. GitLab 18.10 sürümünden eski sunucularda gereklidir. Yöneticiler, belirledikleri bir tarihten sonra legacy token kullanımını engelleyebilir; bu durumda GitLab, yanıtında bunun yerine kullanılacak fine-grained izinleri bildirir.';

  @override
  String get giteaFormServerUrl => 'Sunucu URL\'si';

  @override
  String get giteaFormToken => 'Erişim tokeni';

  @override
  String giteaFormConnectedTo({required String server}) {
    return '$server sunucusuna bağlandı';
  }

  @override
  String get giteaFormRepositoryHint =>
      'Aramak için yazın veya owner/repo yolunu yapıştırın';

  @override
  String get giteaFormPublicRepositoryHint =>
      'Depo herkese açık mı? Adını yazın veya owner/repo yolunu yapıştırın.';

  @override
  String get giteaFormTokenHelp =>
      'User settings → Applications sayfasında yeni bir token oluşturun. Bir ad verin, “Repository and organization access” ayarında “All” seçeneğini (veya sunucu izin veriyorsa yalnızca arşivin ihtiyaç duyduğu depoları) seçin ve “repository” iznini okuma ve yazma olarak ayarlayın. Başka bir şey gerekmez. Token yalnızca bir kez gösterilir; sayfadan ayrılmadan önce kopyalayın.';

  @override
  String get githubFormCreateToken => 'GitHub\'da token oluştur';

  @override
  String get githubFormConnected => 'GitHub\'a bağlandı';

  @override
  String get githubFormRepositoryHint =>
      'Filtrelemek için yazın veya owner/repo yolunu yapıştırın';

  @override
  String get githubFormTokenHelpTitle => 'Token için gerekenler';

  @override
  String get githubFormTokenHelp =>
      '“Repository access” altında “Only select repositories” seçeneğini işaretleyin ve bütçenizin deposunu seçin. “Contents: Read and write” izni zaten ayarlıdır. Geçerlilik süresini “No expiration” seçeneğine kadar değiştirebilirsiniz. “Generate token” düğmesine basın ve oluşturulan token değerini buraya yapıştırın: GitHub bunu yalnızca bir kez gösterir.';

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
    return '$count adımdan $number. adım: $label';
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
