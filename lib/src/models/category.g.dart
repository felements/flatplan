// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Category _$CategoryFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_Category',
  json,
  ($checkedConvert) {
    final val = _Category(
      id: $checkedConvert('id', (v) => v as String),
      name: $checkedConvert('name', (v) => v as String),
      description: $checkedConvert('description', (v) => v as String?),
      type: $checkedConvert(
        'type',
        (v) =>
            $enumDecodeNullable(_$CategoryTypeEnumMap, v) ??
            CategoryType.optionalExpense,
      ),
      limit: $checkedConvert('limit', (v) => (v as num?)?.toDouble()),
      isDailyAllowance: $checkedConvert(
        'is_daily_allowance',
        (v) => v as bool? ?? false,
      ),
      bigPurchaseThreshold: $checkedConvert(
        'big_purchase_threshold',
        (v) => (v as num?)?.toDouble(),
      ),
      plannedExpenses: $checkedConvert(
        'planned_expenses',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => PlannedExpense.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      ),
      factExpenses: $checkedConvert(
        'fact_expenses',
        (v) =>
            (v as List<dynamic>?)
                ?.map((e) => FactExpense.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'isDailyAllowance': 'is_daily_allowance',
    'bigPurchaseThreshold': 'big_purchase_threshold',
    'plannedExpenses': 'planned_expenses',
    'factExpenses': 'fact_expenses',
  },
);

Map<String, dynamic> _$CategoryToJson(_Category instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'type': _$CategoryTypeEnumMap[instance.type]!,
  'limit': instance.limit,
  'is_daily_allowance': instance.isDailyAllowance,
  'big_purchase_threshold': instance.bigPurchaseThreshold,
  'planned_expenses': instance.plannedExpenses.map((e) => e.toJson()).toList(),
  'fact_expenses': instance.factExpenses.map((e) => e.toJson()).toList(),
};

const _$CategoryTypeEnumMap = {
  CategoryType.mandatoryExpense: 'mandatory_expense',
  CategoryType.optionalExpense: 'optional_expense',
  CategoryType.income: 'income',
};
