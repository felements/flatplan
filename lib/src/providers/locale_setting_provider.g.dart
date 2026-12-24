// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_setting_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The store the language setting reads and writes; tests override it.

@ProviderFor(localeSettingsService)
final localeSettingsServiceProvider = LocaleSettingsServiceProvider._();

/// The store the language setting reads and writes; tests override it.

final class LocaleSettingsServiceProvider
    extends
        $FunctionalProvider<
          LocaleSettingsService,
          LocaleSettingsService,
          LocaleSettingsService
        >
    with $Provider<LocaleSettingsService> {
  /// The store the language setting reads and writes; tests override it.
  LocaleSettingsServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localeSettingsServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localeSettingsServiceHash();

  @$internal
  @override
  $ProviderElement<LocaleSettingsService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  LocaleSettingsService create(Ref ref) {
    return localeSettingsService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(LocaleSettingsService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<LocaleSettingsService>(value),
    );
  }
}

String _$localeSettingsServiceHash() =>
    r'b4ebe83401217333fd516b5e143a87daf3b5bcf0';

/// Exposes and manages the app language the user picked.
///
/// The state is `null` while the app follows the system language ("System").

@ProviderFor(LocaleSetting)
final localeSettingProvider = LocaleSettingProvider._();

/// Exposes and manages the app language the user picked.
///
/// The state is `null` while the app follows the system language ("System").
final class LocaleSettingProvider
    extends $AsyncNotifierProvider<LocaleSetting, Locale?> {
  /// Exposes and manages the app language the user picked.
  ///
  /// The state is `null` while the app follows the system language ("System").
  LocaleSettingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'localeSettingProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$localeSettingHash();

  @$internal
  @override
  LocaleSetting create() => LocaleSetting();
}

String _$localeSettingHash() => r'a49b38e60b79c1ed8bee4394d9938fcc204f0fc7';

/// Exposes and manages the app language the user picked.
///
/// The state is `null` while the app follows the system language ("System").

abstract class _$LocaleSetting extends $AsyncNotifier<Locale?> {
  FutureOr<Locale?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Locale?>, Locale?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Locale?>, Locale?>,
              AsyncValue<Locale?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
