// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_setting_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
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

String _$localeSettingHash() => r'40739726e0845aa1edc1760d2f93271bf4cfce2f';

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
