// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'due_date.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Exact _$ExactFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_Exact', json, ($checkedConvert) {
      final val = _Exact(
        date: $checkedConvert('date', (v) => DateTime.parse(v as String)),
        $type: $checkedConvert('type', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {r'$type': 'type'});

Map<String, dynamic> _$ExactToJson(_Exact instance) => <String, dynamic>{
  'date': instance.date.toIso8601String(),
  'type': instance.$type,
};

_DayOfMonth _$DayOfMonthFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_DayOfMonth', json, ($checkedConvert) {
      final val = _DayOfMonth(
        day: $checkedConvert('day', (v) => (v as num).toInt()),
        $type: $checkedConvert('type', (v) => v as String?),
      );
      return val;
    }, fieldKeyMap: const {r'$type': 'type'});

Map<String, dynamic> _$DayOfMonthToJson(_DayOfMonth instance) =>
    <String, dynamic>{'day': instance.day, 'type': instance.$type};
