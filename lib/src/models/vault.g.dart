// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vault.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Vault _$VaultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_Vault', json, ($checkedConvert) {
      final val = _Vault(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        location: $checkedConvert(
          'location',
          (v) => VaultLocation.fromJson(v as Map<String, dynamic>),
        ),
        createdAt: $checkedConvert(
          'created_at',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    }, fieldKeyMap: const {'createdAt': 'created_at'});

Map<String, dynamic> _$VaultToJson(_Vault instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'location': instance.location.toJson(),
  'created_at': instance.createdAt.toIso8601String(),
};

LocalVaultLocation _$LocalVaultLocationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('LocalVaultLocation', json, ($checkedConvert) {
      final val = LocalVaultLocation(
        path: $checkedConvert('path', (v) => v as String),
        bookmark: $checkedConvert('bookmark', (v) => v as String?),
        $type: $checkedConvert('type', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {r'$type': 'type'});

Map<String, dynamic> _$LocalVaultLocationToJson(LocalVaultLocation instance) =>
    <String, dynamic>{
      'path': instance.path,
      'bookmark': instance.bookmark,
      'type': instance.$type,
    };

RemoteVaultLocation _$RemoteVaultLocationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RemoteVaultLocation', json, ($checkedConvert) {
      final val = RemoteVaultLocation(
        kind: $checkedConvert('kind', (v) => v as String),
        settings: $checkedConvert(
          'settings',
          (v) => v == null ? const {} : _settingsFromJson(v),
        ),
        secretNames: $checkedConvert(
          'secret_names',
          (v) =>
              (v as List<dynamic>?)?.map((e) => e as String).toList() ??
              const [],
        ),
        $type: $checkedConvert('type', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {'secretNames': 'secret_names', r'$type': 'type'});

Map<String, dynamic> _$RemoteVaultLocationToJson(
  RemoteVaultLocation instance,
) => <String, dynamic>{
  'kind': instance.kind,
  'settings': instance.settings,
  'secret_names': instance.secretNames,
  'type': instance.$type,
};
