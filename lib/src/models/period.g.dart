// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'period.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Period _$PeriodFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_Period',
  json,
  ($checkedConvert) {
    final val = _Period(
      id: $checkedConvert('id', (v) => v as String),
      name: $checkedConvert('name', (v) => v as String),
      startDate: $checkedConvert(
        'start_date',
        (v) => DateTime.parse(v as String),
      ),
      baseCurrency: $checkedConvert('base_currency', (v) => v as String),
      lastModified: $checkedConvert(
        'last_modified',
        (v) => DateTime.parse(v as String),
      ),
      categories: $checkedConvert(
        'categories',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => Category.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'startDate': 'start_date',
    'baseCurrency': 'base_currency',
    'lastModified': 'last_modified',
  },
);

Map<String, dynamic> _$PeriodToJson(_Period instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'start_date': instance.startDate.toIso8601String(),
  'base_currency': instance.baseCurrency,
  'last_modified': instance.lastModified.toIso8601String(),
  'categories': instance.categories.map((e) => e.toJson()).toList(),
};
