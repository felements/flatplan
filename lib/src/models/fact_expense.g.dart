// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fact_expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_FactExpense _$FactExpenseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_FactExpense', json, ($checkedConvert) {
  final val = _FactExpense(
    id: $checkedConvert('id', (v) => v as String),
    amount: $checkedConvert('amount', (v) => (v as num).toDouble()),
    description: $checkedConvert('description', (v) => v as String?),
    timestamp: $checkedConvert('timestamp', (v) => DateTime.parse(v as String)),
    linkedPlannedExpenseId: $checkedConvert(
      'linked_planned_expense_id',
      (v) => v as String?,
    ),
  );
  return val;
}, fieldKeyMap: const {'linkedPlannedExpenseId': 'linked_planned_expense_id'});

Map<String, dynamic> _$FactExpenseToJson(_FactExpense instance) =>
    <String, dynamic>{
      'id': instance.id,
      'amount': instance.amount,
      'description': instance.description,
      'timestamp': instance.timestamp.toIso8601String(),
      'linked_planned_expense_id': instance.linkedPlannedExpenseId,
    };
