// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gitea_connect_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.

@ProviderFor(giteaApiFactory)
final giteaApiFactoryProvider = GiteaApiFactoryProvider._();

/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.

final class GiteaApiFactoryProvider
    extends
        $FunctionalProvider<GiteaApiFactory, GiteaApiFactory, GiteaApiFactory>
    with $Provider<GiteaApiFactory> {
  /// How the connect flow builds an API client. Tests override this with a
  /// factory over a `MockClient`.
  GiteaApiFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'giteaApiFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$giteaApiFactoryHash();

  @$internal
  @override
  $ProviderElement<GiteaApiFactory> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GiteaApiFactory create(Ref ref) {
    return giteaApiFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GiteaApiFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GiteaApiFactory>(value),
    );
  }
}

String _$giteaApiFactoryHash() => r'94a2c9a1cffe8935c5a278205621b1c6b5b1f04d';
