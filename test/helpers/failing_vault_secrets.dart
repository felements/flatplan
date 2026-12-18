import 'package:flatplan/src/storage/vault_secrets.dart';

/// A [VaultSecrets] whose [read] always fails, to prove a form surfaces the
/// failure instead of hanging on a blank token section forever.
class ThrowingVaultSecrets implements VaultSecrets {
  @override
  Future<String?> read(String vaultId, String name) =>
      throw StateError('keychain locked');

  @override
  Future<void> write(String vaultId, String name, String value) async {}

  @override
  Future<void> deleteAll(String vaultId, List<String> names) async {}
}

/// A [VaultSecrets] that refuses every write, to prove a failed save is
/// reported with the reason and leaves the form open.
class RefusingVaultSecrets implements VaultSecrets {
  @override
  Future<String?> read(String vaultId, String name) async => null;

  @override
  Future<void> write(String vaultId, String name, String value) =>
      throw StateError('keychain refused the write');

  @override
  Future<void> deleteAll(String vaultId, List<String> names) async {}
}
