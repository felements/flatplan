// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'webdav_connect_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.

@ProviderFor(webDavApiFactory)
final webDavApiFactoryProvider = WebDavApiFactoryProvider._();

/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.

final class WebDavApiFactoryProvider
    extends
        $FunctionalProvider<
          WebDavApiFactory,
          WebDavApiFactory,
          WebDavApiFactory
        >
    with $Provider<WebDavApiFactory> {
  /// How the connect flow builds an API client. Tests override this with a
  /// factory over a `MockClient`.
  WebDavApiFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'webDavApiFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$webDavApiFactoryHash();

  @$internal
  @override
  $ProviderElement<WebDavApiFactory> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WebDavApiFactory create(Ref ref) {
    return webDavApiFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WebDavApiFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WebDavApiFactory>(value),
    );
  }
}

String _$webDavApiFactoryHash() => r'ee9fa641dad79d43407fa674b0aa9360680bfef1';
