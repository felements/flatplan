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
  String get dashboardCheckAgain => 'Yeniden kontrol et';

  @override
  String get dashboardEmptyFolderHint =>
      'Klasörü bilerek boşalttıysanız FlatPlan bu klasörde baştan başlayabilir.';

  @override
  String get dashboardUseEmptyFolder => 'Bu klasörü olduğu gibi kullan';

  @override
  String get commonPlannedExceedsLimit => 'Planlanan giderler limiti aşıyor';

  @override
  String get commonPlannedIncomeExceedsExpected =>
      'Planlanan gelirler beklenen tutarı aşıyor';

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
  String get categoryTilePlannedIncomeReceived => 'Planlanan gelir: alındı';

  @override
  String get categoryTilePlannedIncomePending => 'Planlanan gelir: bekliyor';

  @override
  String get categoryTilePlannedIncomeOverdue => 'Planlanan gelir: gecikmiş';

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
      other: 'Arşivde $count dönem dosyası kopyası var',
      one: 'Arşivde $count dönem dosyası kopyası var',
    );
    return '$_temp0';
  }

  @override
  String get periodCopiesViewDetails => 'Kopyaları göster';

  @override
  String get periodCopyListHintLocal =>
      'Bu dosyaların her biri bir dönemin ikinci sürümünü içerir: dosyayı ya bir senkronizasyon programı ya da dönem aynı anda iki yerde değiştirildiğinde FlatPlan oluşturmuştur. FlatPlan, dönemi ana dosyasından gösterir ve kopyaları hiçbir zaman silmez. Her kopyayı dönemle karşılaştırın, eksik olanları FlatPlan\'a girin, ardından kopyayı arşiv klasöründen silin.';

  @override
  String get periodCopyListHintRemote =>
      'Bu dosyaların her biri bir dönemin ikinci sürümünü içerir: dosyayı, dönem aynı anda iki yerde değiştirildiğinde FlatPlan oluşturmuştur. FlatPlan, dönemi ana dosyasından gösterir ve kopyaları hiçbir zaman silmez. Her kopyayı dönemle karşılaştırın, eksik olanları FlatPlan\'a girin, ardından kopyayı arşivin sunucudaki klasöründen silin: FlatPlan, sonraki senkronizasyonda kopyayı bu cihazdan kaldırır.';

  @override
  String periodCopyOf({
    required String period,
    required String copyChanged,
    required String mainFile,
    required String mainChanged,
  }) {
    return '“$period” döneminin kopyası, son değişiklik: $copyChanged · FlatPlan\'ın gösterdiği dosya: $mainFile, son değişiklik: $mainChanged';
  }

  @override
  String get periodCopySameAsMain =>
      'Dönemle aynı verileri içeriyor: silebilirsiniz.';

  @override
  String periodSaveUnsaved({required String period, required String reason}) {
    return '“$period” dönemindeki değişiklikler henüz kaydedilmedi: $reason. FlatPlan bu değişiklikleri saklıyor ve mümkün olduğunda kaydedecek.';
  }

  @override
  String periodSaveReasonFolderMissing({required String path}) {
    return '“$path” arşiv klasörü bulunamıyor';
  }

  @override
  String periodSaveReasonVaultEmptied({required String path}) {
    return '“$path” arşiv klasöründe artık hiç dönem dosyası yok';
  }

  @override
  String get periodSaveReasonVaultUnavailable => 'arşiv açılamıyor';

  @override
  String periodSaveKeptMine({required String period, required String file}) {
    return '“$period” dönemi başka bir yerde de değiştirildi. Sizin sürümünüz kaydedildi; diğer sürüm $file dosyasında saklanıyor.';
  }

  @override
  String periodSaveKeptTheirs({required String period, required String file}) {
    return '“$period” dönemi başka bir yerde sizden sonra değiştirildi ve şimdi o sürüm gösteriliyor. Sizin değişikliğiniz $file dosyasında saklanıyor.';
  }

  @override
  String periodSaveSavedAside({
    required String mainFile,
    required String period,
    required String file,
  }) {
    return '$mainFile dosyası okunamadı veya sürekli değişiyordu; bu nedenle “$period” dönemindeki değişikliğiniz onun yerine $file dosyasına kaydedildi.';
  }

  @override
  String periodSaveFailed({required String period, required String reason}) {
    return '“$period” dönemindeki değişiklikler henüz kaydedilemedi: $reason. FlatPlan bu değişiklikleri saklıyor ve yeniden deneyecek.';
  }

  @override
  String get periodSaveNotResponding =>
      'Arşiv klasörü yanıt vermiyor. FlatPlan değişikliklerinizi saklıyor ve klasör yanıt verdiğinde kaydedecek.';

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
  String get categoryDetailRemovePlannedIncomeTitle =>
      'Planlanan gelir silinsin mi?';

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
  String get categoryDetailIncomeCommentLabel => 'Not / Kaynak (isteğe bağlı)';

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
      'Bu kategori başka bir yerde silindi, bu nedenle değişiklik uygulanmadı';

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
    return '“$name” dönemi oluşturulmadı: $reason';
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
  String get plannedIncomeTitleEdit => 'Planlanan geliri düzenle';

  @override
  String get plannedExpenseTitleNew => 'Yeni planlanan gider';

  @override
  String get plannedIncomeTitleNew => 'Yeni planlanan gelir';

  @override
  String get plannedExpenseDescriptionLabel => 'Açıklama';

  @override
  String get plannedExpenseDescriptionHint => 'ör. Kira, Sigorta';

  @override
  String get plannedIncomeDescriptionHint => 'ör. Maaş, Prim';

  @override
  String get plannedExpenseAmountLabel => 'Tutar';

  @override
  String get plannedExpenseAmountHint => 'ör. 150,00';

  @override
  String get plannedExpenseDueDateTitle => 'Son ödeme tarihi';

  @override
  String get plannedIncomeDueDateTitle => 'Beklenen tarih';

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
  String plannedIncomeUpdated({required String description}) {
    return '“$description” adlı planlanan gelir güncellendi';
  }

  @override
  String get plannedExpenseRemovedElsewhere =>
      'Bu planlanan gider başka bir yerde silindi, bu nedenle değişiklik uygulanmadı';

  @override
  String get plannedIncomeRemovedElsewhere =>
      'Bu planlanan gelir başka bir yerde silindi, bu nedenle değişiklik uygulanmadı';

  @override
  String plannedExpenseAdded({required String description}) {
    return '“$description” adlı planlanan gider eklendi';
  }

  @override
  String plannedIncomeAdded({required String description}) {
    return '“$description” adlı planlanan gelir eklendi';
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
  String statsChartTooltipExpected({required String amount}) {
    return 'beklenen  $amount';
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
    return '“$path” arşiv klasöründe artık hiç dönem dosyası yok. Klasör bir diskte veya ağ paylaşımındaysa diski ya da paylaşımı yeniden bağlayın.';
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
    return 'S3 sunucusu $accessKeyId erişim anahtarını tanımıyor. Anahtarı arşiv ayarlarından yenisiyle değiştirin.';
  }

  @override
  String syncProblemS3SignatureMismatch({required String accessKeyId}) {
    return 'S3 sunucusu $accessKeyId erişim anahtarının imzasını kabul etmedi: gizli anahtar yanlış veya bir proxy sunucusu istekleri değiştiriyor. Anahtarı arşiv ayarlarından kontrol edin.';
  }

  @override
  String syncProblemS3AccessDenied({
    required String operation,
    required String location,
  }) {
    String _temp0 = intl.Intl.selectLogic(operation, {
      'list':
          'Erişim anahtarının $location konumunda dosyaları listeleme izni yok. Anahtara bu izni verin veya anahtarı arşiv ayarlarından kontrol edin.',
      'read':
          'Erişim anahtarının $location konumunda okuma izni yok. Anahtara bu izni verin veya anahtarı arşiv ayarlarından kontrol edin.',
      'write':
          'Erişim anahtarının $location konumunda yazma izni yok. Anahtara bu izni verin veya anahtarı arşiv ayarlarından kontrol edin.',
      'other':
          'Erişim anahtarının $location konumunda silme izni yok. Anahtara bu izni verin veya anahtarı arşiv ayarlarından kontrol edin.',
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
          'Erişim anahtarının $location konumunda dosyaları listeleme izni yok ($detail). Anahtara bu izni verin veya anahtarı arşiv ayarlarından kontrol edin.',
      'read':
          'Erişim anahtarının $location konumunda okuma izni yok ($detail). Anahtara bu izni verin veya anahtarı arşiv ayarlarından kontrol edin.',
      'write':
          'Erişim anahtarının $location konumunda yazma izni yok ($detail). Anahtara bu izni verin veya anahtarı arşiv ayarlarından kontrol edin.',
      'other':
          'Erişim anahtarının $location konumunda silme izni yok ($detail). Anahtara bu izni verin veya anahtarı arşiv ayarlarından kontrol edin.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemS3BucketMissing({required String bucket}) {
    return '$bucket adlı bucket bulunamadı. Silinmiş olabilir veya erişim anahtarı onu göremiyor olabilir.';
  }

  @override
  String syncProblemS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return '$bucket adlı bucket $region bölgesinde. Bu bölgeyle ve bölgenin uç noktasıyla yeni bir arşiv oluşturun.';
  }

  @override
  String syncProblemS3WrongRegionUnnamed({required String bucket}) {
    return 'Sunucu, $bucket adlı bucket için gelen istekleri başka bir adrese yönlendiriyor. Uç noktayı ve bölgeyi kontrol edin, ardından doğru bilgilerle yeni bir arşiv oluşturun.';
  }

  @override
  String syncProblemS3ClockSkewed({required String host}) {
    return '$host sunucusu, bu cihazın saati yanlış olduğu için isteği reddetti. Tarihi ve saati düzeltin, ardından yeniden senkronize edin.';
  }

  @override
  String syncProblemS3PartialListing({required String location}) {
    return 'Sunucu, $location konumunun yalnızca bir kısmını listeledi; bu nedenle FlatPlan bu konumu senkronize etmeyecek. Sunucuyu kontrol edin veya daha az dosya içeren bir klasör kullanın.';
  }

  @override
  String syncProblemS3FolderMarkerMissing({required String location}) {
    return '$location konumunda .flatplan-vault işaret dosyası artık yok: klasör boşaltılmış veya yerine başka bir klasör konmuş, bir yaşam döngüsü kuralı klasördeki dosyaları silmiş ya da anahtar artık başka bir bucket görüyor. FlatPlan bu klasörü senkronize etmeyecek, bu nedenle bu cihazdan hiçbir şey silinmeyecek. Klasördeki dosyaları silen tüm yaşam döngüsü kurallarını kapatın, ardından bu klasör için yeni bir arşiv oluşturun.';
  }

  @override
  String syncProblemS3FolderMarkerReplaced({required String location}) {
    return '$location konumundaki klasör artık başka bir arşive ait: .flatplan-vault işaret dosyası değişmiş. FlatPlan bu klasörü senkronize etmeyecek. Bu klasör için yeni bir arşiv oluşturun.';
  }

  @override
  String syncProblemS3ObjectTooLarge({
    required String location,
    required int megabytes,
  }) {
    return '$location dosyasının boyutu $megabytes MB; bu, FlatPlan\'ın yazdığı her dosyadan daha büyük. Dosyayı arşiv klasörünün dışına taşıyın.';
  }

  @override
  String syncProblemS3ObjectNotText({required String location}) {
    return '$location bir metin dosyası değil, bu nedenle bütçe dosyası olamaz. Dosyayı arşiv klasörünün dışına taşıyın.';
  }

  @override
  String syncProblemS3UnexpectedAnswer({
    required String fault,
    required String value,
  }) {
    String _temp0 = intl.Intl.selectLogic(fault, {
      'notAListing':
          'Sunucu, klasördeki dosyaların listesi yerine $value yanıtını verdi. Uç noktayı ve adreslemeyi kontrol edin.',
      'otherBucket':
          'Sunucu, bu arşivin kullandığı bucket yerine başka bir bucket içeriğini listeledi: $value. Uç noktayı ve adreslemeyi kontrol edin.',
      'otherPrefix':
          'Sunucu, istenen klasör yerine başka bir klasörü listeledi ($value).',
      'noTruncationFlag':
          'Sunucunun verdiği listede, listenin devamı olup olmadığı belirtilmiyor.',
      'entryIncomplete':
          'Sunucunun verdiği listede adı, sürümü veya boyutu belirtilmemiş bir dosya var.',
      'subfolderIncomplete':
          'Sunucunun verdiği listede adı belirtilmemiş bir alt klasör var.',
      'keyOutsideFolder':
          'Sunucunun verdiği listede klasörün dışında kalan bir öğe var: $value.',
      'probeObjectExists':
          'Sunucu, yeni ve rastgele bir ad verilen test dosyasının zaten var olduğunu bildiriyor; bu nedenle var olan bir dosyanın üzerine yazılmasını reddedeceğine güvenilemez.',
      'other': 'Sunucunun yanıtı okunamıyor.',
    });
    return '$_temp0 FlatPlan, güvenemediği bir yanıtla senkronizasyon yapmaz.';
  }

  @override
  String connectS3FieldMissing({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint': 'Önce uç noktayı girin.',
      'region': 'Önce bölgeyi girin.',
      'bucket': 'Önce bucket adını girin.',
      'accessKeyId': 'Önce erişim anahtarı kimliğini girin.',
      'secretAccessKey': 'Önce gizli erişim anahtarını girin.',
      'other': 'Önce tüm alanları doldurun.',
    });
    return '$_temp0';
  }

  @override
  String connectS3FieldInvalid({required String field}) {
    String _temp0 = intl.Intl.selectLogic(field, {
      'endpoint':
          'Uç noktayı https://host veya https://host:port biçiminde girin; sonuna hiçbir şey eklemeyin.',
      'region':
          'Bölge yalnızca harf, rakam, nokta, kısa çizgi ve alt çizgi içerebilir, örneğin eu-west-3.',
      'bucket':
          'Bucket adı yalnızca harf, rakam, nokta, kısa çizgi ve alt çizgi içerebilir; tek başına “.” veya “..” olamaz.',
      'folder': 'Klasör yolundaki hiçbir ad “.” veya “..” olamaz.',
      'accessKeyId': 'Erişim anahtarı kimliği boşluk veya eğik çizgi içermez.',
      'other': 'Bu alanı kontrol edin.',
    });
    return '$_temp0';
  }

  @override
  String connectS3VirtualHostUnsuitable({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ipOrLocalhost':
          '“Bucket ana makine adında” seçeneği, bucket adını sunucunun ana makine adının önüne ekler; IP adresinde veya localhost kullanıldığında bu mümkün değildir. “Bucket URL yolunda” seçeneğini kullanın.',
      'capitals':
          '“Bucket ana makine adında” seçeneği, bucket adını ana makine adına ekler; ana makine adı ise büyük harf veya alt çizgi içeremez. “Bucket URL yolunda” seçeneğini kullanın.',
      'other':
          'Bucket adında nokta varsa “Bucket ana makine adında” seçeneğiyle oluşan adres, sunucunun https sertifikasıyla eşleşmez. “Bucket URL yolunda” seçeneğini kullanın.',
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
          'Sunucu, $accessKeyId erişim anahtarı kimliğini tanımıyor. Kontrol edip yeniden deneyin.',
      'other':
          'Sunucu imzayı kabul etmedi: gizli erişim anahtarı $accessKeyId kimliğine ait değil veya bir proxy sunucusu istekleri değiştiriyor. Kontrol edip yeniden deneyin.',
    });
    return '$_temp0';
  }

  @override
  String connectS3TlsTryHttp({required String host, required String detail}) {
    return '$host sunucusuyla güvenli bağlantı kurulamadı ($detail). Sunucu https kullanmıyorsa uç noktayı, başına http:// ekleyerek yazın.';
  }

  @override
  String get connectS3KeyReadOnly =>
      'Bu anahtar klasörü okuyabiliyor ancak klasöre yazamıyor. Anahtara bu klasörde nesne yazma ve silme izni verin veya başka bir anahtar kullanın.';

  @override
  String connectS3KeyReadOnlyDetail({required String detail}) {
    return 'Bu anahtar klasörü okuyabiliyor ancak klasöre yazamıyor ($detail). Anahtara bu klasörde nesne yazma ve silme izni verin veya başka bir anahtar kullanın.';
  }

  @override
  String get connectS3KeyCannotDelete =>
      'Bu anahtar klasöre yazabiliyor ancak klasörden silemiyor; FlatPlan için ikisi de gerekli. Test, klasörde adı .flatplan-probe ile başlayan bir dosya bıraktı; FlatPlan bu dosyayı yok sayar, dosyayı silebilirsiniz.';

  @override
  String connectS3KeyCannotDeleteDetail({required String detail}) {
    return 'Bu anahtar klasöre yazabiliyor ancak klasörden silemiyor ($detail); FlatPlan için ikisi de gerekli. Test, klasörde adı .flatplan-probe ile başlayan bir dosya bıraktı; FlatPlan bu dosyayı yok sayar, dosyayı silebilirsiniz.';
  }

  @override
  String connectS3MarkerUnreadable({required String detail}) {
    return 'Bu klasörde FlatPlan\'ın yazmadığı bir .flatplan-vault dosyası var (dosyanın başlangıcı: “$detail”). Başka bir klasör kullanın.';
  }

  @override
  String get connectS3OtherVault =>
      'Bu anahtar, arşivin klasörüne değil başka bir klasöre erişiyor: o klasörde .flatplan-vault dosyası yok veya dosya başka bir arşive ait. Bu arşivin kullandığı bucket için geçerli bir anahtar kullanın.';

  @override
  String connectS3WrongRegion({
    required String bucket,
    required String region,
  }) {
    return '$bucket adlı bucket $region bölgesinde. Bu bölgeyi girin; sağlayıcının her bölge için ayrı bir uç noktası varsa bu bölgenin uç noktasını da girin.';
  }

  @override
  String connectS3WrongRegionUnnamed({required String bucket}) {
    return 'Sunucu, $bucket adlı bucket için gelen istekleri başka bir adrese yönlendiriyor. Uç noktayı ve bölgeyi kontrol edin.';
  }

  @override
  String get vaultKindS3 => 'S3 uyumlu depolama';

  @override
  String get s3FormEndpoint => 'Uç nokta';

  @override
  String get s3FormRegion => 'Bölge';

  @override
  String get s3FormAddressing => 'Adresleme';

  @override
  String get s3FormAddressingPath => 'Bucket URL yolunda (uç nokta/bucket)';

  @override
  String get s3FormAddressingVirtualHost =>
      'Bucket ana makine adında (bucket.uç nokta)';

  @override
  String get s3FormBucket => 'Bucket';

  @override
  String get s3FormFolderHelper => 'Boş bırakılırsa bucket tümüyle kullanılır.';

  @override
  String get s3FormAccessKeyId => 'Erişim anahtarı kimliği';

  @override
  String get s3FormSecretAccessKey => 'Gizli erişim anahtarı';

  @override
  String get s3FormHelpTitle => 'Bu bilgiler nerede bulunur?';

  @override
  String get s3FormHelpAws =>
      'Amazon S3: bucket bölgesinin uç noktası, örneğin https://s3.eu-central-1.amazonaws.com. Politikası, bucket üzerinde klasörün ön eki için s3:ListBucket; klasördeki nesneler üzerinde ise s3:GetObject, s3:PutObject ve s3:DeleteObject izni veren bir IAM kullanıcısının erişim anahtarını kullanın. Başka bir şey gerekmez.';

  @override
  String get s3FormHelpR2 =>
      'Cloudflare R2: uç nokta https://<hesap kimliği>.r2.cloudflarestorage.com, bölge ise auto. Object Read & Write iznine sahip, yalnızca bu bucket için geçerli bir R2 API tokeni oluşturun.';

  @override
  String get s3FormHelpB2 =>
      'Backblaze B2: uç nokta, bucket sayfasında gösterildiği gibi https://s3.<bölge>.backblazeb2.com. Yalnızca bu bucket için geçerli bir uygulama anahtarı oluşturun. B2, bir dosyanın üzerine yazılan tüm sürümlerini, bir yaşam döngüsü kuralı bunları silene kadar saklar.';

  @override
  String get s3FormHelpSelfHosted =>
      'Garage, SeaweedFS, MinIO ve kendi barındırdığınız diğer sunucular: genellikle “Bucket URL yolunda” seçeneği ve sunucu ayarlarında belirtilen bölge.';

  @override
  String get s3FormHelpLifecycle =>
      'Bir yaşam döngüsü kuralının klasördeki dosyaları silmesine asla izin vermeyin: böyle bir kural, bütçe dosyalarını tüm cihazlardan siler ve FlatPlan bunu ancak .flatplan-vault işaret dosyası da yok olunca fark eder.';

  @override
  String s3FormOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Klasörde $count başka dosya daha var, onlar da senkronize edilecek.',
      one: 'Klasörde $count başka dosya daha var, o da senkronize edilecek.',
    );
    return '$_temp0';
  }

  @override
  String get s3ConditionsUnchecked =>
      'Bu sunucu, aynı anda yapılan değişiklikleri denetlemiyor. Aynı dönemi iki cihazda aynı anda düzenlemekten kaçının.';

  @override
  String get s3FormKeyStored => 'Anahtar kayıtlı';

  @override
  String get s3FormReplaceKey => 'Anahtarı değiştir';

  @override
  String get s3FormChangeLocationHint =>
      'Farklı bir bucket veya klasör kullanmak için yeni bir arşiv oluşturun.';

  @override
  String s3FormLocationDetail({
    required String region,
    required String addressing,
  }) {
    String _temp0 = intl.Intl.selectLogic(addressing, {
      'path': 'bucket URL yolunda',
      'other': 'bucket ana makine adında',
    });
    return 'Bölge: $region · $_temp0';
  }

  @override
  String s3FormStoredKeyUnreadable({required String detail}) {
    return 'Kayıtlı anahtar okunamadı: $detail';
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
      'Kullanıcı adı veya uygulama parolası sunucu tarafından reddedildi. Arşiv ayarlarından yenileriyle değiştirin.';

  @override
  String syncProblemWebDavFolderMissing({required String folder}) {
    return '$folder klasörü sunucuda yok. Klasör, bağlı olmayan bir diskteyse diski bağlayın.';
  }

  @override
  String syncProblemWebDavMarkerMissing({required String marker}) {
    return 'Klasörde bu arşivin $marker işaret dosyası artık yok. Klasör, bağlı olmayan bir diskteyse diski bağlayın. Aksi takdirde arşiv ayarlarını açıp klasörü kontrol edin; arşivi kaldırmayın, henüz senkronize edilmemiş değişiklikleri içeriyor.';
  }

  @override
  String syncProblemWebDavVersionMissing({required String name}) {
    return 'Sunucu, $name dosyası için sürüm bilgisi (ETag) vermedi; bu nedenle FlatPlan bu dosyayı güvenli biçimde senkronize edemiyor.';
  }

  @override
  String syncProblemWebDavFileUnusable({
    required String reason,
    required String name,
  }) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'notText':
          '$name bir metin dosyası değil. Dosyayı arşiv klasörünün dışına taşıyın.',
      'tooLarge':
          '$name dosyasının boyutu 4 MB sınırını aşıyor. Dosyayı arşiv klasörünün dışına taşıyın.',
      'other':
          'FlatPlan, $name adlı bir dosyayı saklayamıyor. Dosyayı sunucuda yeniden adlandırın.',
    });
    return '$_temp0';
  }

  @override
  String syncProblemWebDavWriteRefused({required int status}) {
    return 'Sunucu, bu klasördeki dosyaların değiştirilmesini reddetti (HTTP $status). Hesabın bu klasöre yazma izni olduğunu kontrol edin.';
  }

  @override
  String get syncProblemWebDavStorageFull =>
      'Sunucuda bu klasör için yer kalmadı.';

  @override
  String get connectWebDavAddressMissing => 'Önce klasör adresini girin.';

  @override
  String get connectWebDavUserMissing => 'Kullanıcı adını girin.';

  @override
  String get connectWebDavPasswordMissing => 'Uygulama parolasını girin.';

  @override
  String get connectWebDavAddressInvalid =>
      'Bu bir klasör adresi değil. Adresin başına https:// ve sunucu adını yazın.';

  @override
  String get connectWebDavCredentialsRejected =>
      'Bu kullanıcı adı veya uygulama parolası sunucu tarafından reddedildi. Kontrol edip yeniden deneyin.';

  @override
  String connectWebDavNotWebDav({required String address}) {
    return '$address adresinde yanıt veren bir WebDAV klasörü yok. Adresi kontrol edin.';
  }

  @override
  String connectWebDavRedirects({required String location}) {
    return 'Bu adres, $location adresine yönlendiriyor.';
  }

  @override
  String get connectWebDavUseAddress => 'Bu adresi kullan';

  @override
  String get connectWebDavReadOnly =>
      'Bu hesap klasörü okuyabiliyor ancak içindeki dosyaları değiştiremiyor.';

  @override
  String connectWebDavUnsafe({required String reason}) {
    String _temp0 = intl.Intl.selectLogic(reason, {
      'ignoresIfNoneMatch':
          'Sunucu, zaten var olan bir dosyanın üzerine yazıyor. FlatPlan bu sunucuyla güvenli biçimde senkronizasyon yapamaz.',
      'ignoresIfMatch':
          'Sunucu, bir dosyayı değiştirirken dosya sürümlerini dikkate almıyor. FlatPlan bu sunucuyla güvenli biçimde senkronizasyon yapamaz.',
      'hidesDotFiles':
          'Sunucu, adı noktayla başlayan dosyaları listelemiyor. FlatPlan bu sunucuyla güvenli biçimde senkronizasyon yapamaz.',
      'noVersions':
          'Sunucu, dosya sürümlerini (ETags) bildirmiyor. FlatPlan bu sunucuyla güvenli biçimde senkronizasyon yapamaz.',
      'weakVersions':
          'Sunucu yalnızca güvenilir olmayan dosya sürümleri bildiriyor; bunun nedeni çoğu zaman sunucu saatinin geri kalmasıdır. FlatPlan bu sunucuyla güvenli biçimde senkronizasyon yapamaz.',
      'tagsDiffer':
          'Sunucu, aynı dosya için farklı sürümler bildiriyor. FlatPlan bu sunucuyla güvenli biçimde senkronizasyon yapamaz.',
      'other':
          'Sunucu, güncel sürümü belirtildiği hâlde bir dosyanın değiştirilmesini reddediyor. FlatPlan bu sunucuyla güvenli biçimde senkronizasyon yapamaz.',
    });
    return '$_temp0';
  }

  @override
  String connectWebDavParentMissing({required String parent}) {
    return '$parent klasörü de yok. Adresi kontrol edin.';
  }

  @override
  String get connectWebDavMarkerMissing =>
      'Bu klasörde bu arşivin işaret dosyası yok. Arşivin oluşturulduğu hesabı kullanın.';

  @override
  String get webDavFormAddress => 'Klasör adresi';

  @override
  String get webDavFormAddressHelpTitle => 'Adres nerede bulunur?';

  @override
  String get webDavFormAddressHelp =>
      'Nextcloud\'da “Files” uygulamasını açın ve sol altta “Files settings” seçeneğine tıklayın. “WebDAV URL” değerini kopyalayıp sonuna klasörün adını ekleyin, örneğin …/remote.php/dav/files/alice/Budget. Diğer sunucularda klasörün tam WebDAV adresini kullanın.';

  @override
  String get webDavFormUserName => 'Kullanıcı adı';

  @override
  String get webDavFormPassword => 'Uygulama parolası';

  @override
  String get webDavFormPasswordHelpTitle =>
      'Uygulama parolası nasıl oluşturulur?';

  @override
  String get webDavFormPasswordHelp =>
      'Nextcloud\'da “Personal settings” sayfasını, ardından “Security” bölümünü açın. “Devices & sessions” altında bir uygulama adı girin ve “Create new app password” düğmesine basın; orada gösterilen kullanıcı adını ve parolayı kullanın. Diğer sunucularda kendi parolanızı veya sunucu destekliyorsa bir uygulama parolası kullanın.';

  @override
  String get webDavFormStepSignIn => 'Oturum açma';

  @override
  String get webDavFormStepVault => 'Arşiv';

  @override
  String get webDavFormSignedIn => 'oturum açıldı';

  @override
  String webDavFolderPeriodFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dönem dosyası bulundu',
      one: '$count dönem dosyası bulundu',
    );
    return '$_temp0';
  }

  @override
  String webDavFolderOtherFiles({required int count}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count başka .yaml veya .md dosyası var, onlar da senkronize edilecek',
      one: '$count başka .yaml veya .md dosyası var, o da senkronize edilecek',
    );
    return '$_temp0';
  }

  @override
  String get webDavFolderEmpty => 'Bu klasör boş.';

  @override
  String get webDavFolderMissing => 'Bu klasör henüz yok.';

  @override
  String get webDavFormCreateFolder => 'Klasör oluştur';

  @override
  String webDavFormProbeLeftover({required int count, required String names}) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'FlatPlan şu test dosyalarını silemedi: $names. Bu dosyaları silebilirsiniz.',
      one:
          'FlatPlan, $names adlı test dosyasını silemedi. Bu dosyayı silebilirsiniz.',
    );
    return '$_temp0';
  }

  @override
  String get webDavFormPasswordStored => 'Uygulama parolası kayıtlı.';

  @override
  String get webDavFormReplacePassword => 'Parolayı değiştir';

  @override
  String webDavFormPasswordUnreadable({required String detail}) {
    return 'Kayıtlı parola okunamadı: $detail';
  }

  @override
  String get webDavFormChangeLocationHint =>
      'Farklı bir klasör kullanmak için yeni bir arşiv oluşturun.';

  @override
  String syncProblemWebDavVersionsWeak({required String name}) {
    return 'Sunucu, $name dosyası için hâlâ güvenilir olmayan bir sürüm bildiriyor; bunun nedeni çoğu zaman sunucu saatinin geri kalmasıdır. FlatPlan daha sonra yeniden deneyecek.';
  }

  @override
  String get webDavFormCheckFolder => 'Klasörü kontrol et';

  @override
  String get webDavFormMarkerFound => 'Klasörde bu arşivin işaret dosyası var.';

  @override
  String get webDavFormMarkerMissing =>
      'Klasörde bu arşivin işaret dosyası yok.';

  @override
  String get webDavFormUseFolder => 'Bu klasörü bu arşiv için kullan';

  @override
  String get webDavFormUseFolderHint =>
      'FlatPlan bu arşivdeki her dosyayı bu klasörle karşılaştıracak: yalnızca bir tarafta bulunan dosyalar diğer tarafa kopyalanacak, iki tarafta farklı olan dosyaların ise her iki sürümü de saklanacak.';

  @override
  String get webDavFormFolderTaken =>
      'Kaydettiğinizde bu klasör yeniden arşivin klasörü olacak.';
}
