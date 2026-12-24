// GENERATED CODE - DO NOT MODIFY BY HAND

part of 's3_connect_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.

@ProviderFor(s3ApiFactory)
final s3ApiFactoryProvider = S3ApiFactoryProvider._();

/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.

final class S3ApiFactoryProvider
    extends $FunctionalProvider<S3ApiFactory, S3ApiFactory, S3ApiFactory>
    with $Provider<S3ApiFactory> {
  /// How the connect flow builds an API client. Tests override this with a
  /// factory over a `MockClient`.
  S3ApiFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r's3ApiFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$s3ApiFactoryHash();

  @$internal
  @override
  $ProviderElement<S3ApiFactory> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  S3ApiFactory create(Ref ref) {
    return s3ApiFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(S3ApiFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<S3ApiFactory>(value),
    );
  }
}

String _$s3ApiFactoryHash() => r'18f09fc5f383e3162a35b056614dd905cd64a3f3';
