// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// A [PeriodRepository] over the open vault. Rebuilds when the vault
/// changes; errors with [VaultUnavailable] when the vault cannot be opened,
/// so nothing ever runs against a placeholder folder.
///
/// On dispose the repository saves what waits, keeps anything it could not
/// save in the vault's notes for the next repository, and stops. That last
/// save starts when the vault closes ([attachRepository]) and is held in
/// [retiringSchedulersProvider], so opening the vault again, resetting its
/// journal or removing it waits for it.

@ProviderFor(periodRepository)
final periodRepositoryProvider = PeriodRepositoryProvider._();

/// A [PeriodRepository] over the open vault. Rebuilds when the vault
/// changes; errors with [VaultUnavailable] when the vault cannot be opened,
/// so nothing ever runs against a placeholder folder.
///
/// On dispose the repository saves what waits, keeps anything it could not
/// save in the vault's notes for the next repository, and stops. That last
/// save starts when the vault closes ([attachRepository]) and is held in
/// [retiringSchedulersProvider], so opening the vault again, resetting its
/// journal or removing it waits for it.

final class PeriodRepositoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<PeriodRepository>,
          PeriodRepository,
          FutureOr<PeriodRepository>
        >
    with $FutureModifier<PeriodRepository>, $FutureProvider<PeriodRepository> {
  /// A [PeriodRepository] over the open vault. Rebuilds when the vault
  /// changes; errors with [VaultUnavailable] when the vault cannot be opened,
  /// so nothing ever runs against a placeholder folder.
  ///
  /// On dispose the repository saves what waits, keeps anything it could not
  /// save in the vault's notes for the next repository, and stops. That last
  /// save starts when the vault closes ([attachRepository]) and is held in
  /// [retiringSchedulersProvider], so opening the vault again, resetting its
  /// journal or removing it waits for it.
  PeriodRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: _neverRetry,
        name: r'periodRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$periodRepositoryHash();

  @$internal
  @override
  $FutureProviderElement<PeriodRepository> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<PeriodRepository> create(Ref ref) {
    return periodRepository(ref);
  }
}

String _$periodRepositoryHash() => r'ddb88e60f9956360456529247c7ef3101e82f32a';
