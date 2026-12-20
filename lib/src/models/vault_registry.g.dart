// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault_registry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VaultRegistry _$VaultRegistryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_VaultRegistry', json, ($checkedConvert) {
      final val = _VaultRegistry(
        version: $checkedConvert('version', (v) => (v as num?)?.toInt() ?? 1),
        lastSelectedVaultId: $checkedConvert(
          'last_selected_vault_id',
          (v) => v as String?,
        ),
        vaults: $checkedConvert(
          'vaults',
          (v) =>
              (v as List<dynamic>?)
                  ?.map((e) => Vault.fromJson(e as Map<String, dynamic>))
                  .toList() ??
              const [],
        ),
      );
      return val;
    }, fieldKeyMap: const {'lastSelectedVaultId': 'last_selected_vault_id'});

Map<String, dynamic> _$VaultRegistryToJson(_VaultRegistry instance) =>
    <String, dynamic>{
      'version': instance.version,
      'last_selected_vault_id': instance.lastSelectedVaultId,
      'vaults': instance.vaults.map((e) => e.toJson()).toList(),
    };
