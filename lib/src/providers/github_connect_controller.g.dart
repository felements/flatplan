// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'github_connect_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.

@ProviderFor(gitHubApiFactory)
final gitHubApiFactoryProvider = GitHubApiFactoryProvider._();

/// How the connect flow builds an API client. Tests override this with a
/// factory over a `MockClient`.

final class GitHubApiFactoryProvider
    extends
        $FunctionalProvider<
          GitHubApiFactory,
          GitHubApiFactory,
          GitHubApiFactory
        >
    with $Provider<GitHubApiFactory> {
  /// How the connect flow builds an API client. Tests override this with a
  /// factory over a `MockClient`.
  GitHubApiFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'gitHubApiFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$gitHubApiFactoryHash();

  @$internal
  @override
  $ProviderElement<GitHubApiFactory> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GitHubApiFactory create(Ref ref) {
    return gitHubApiFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GitHubApiFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GitHubApiFactory>(value),
    );
  }
}

String _$gitHubApiFactoryHash() => r'658241118a53beea4c4c68589f6380ce44fc60e4';
