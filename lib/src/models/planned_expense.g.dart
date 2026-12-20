// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'planned_expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlannedExpense _$PlannedExpenseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('_PlannedExpense', json, ($checkedConvert) {
  final val = _PlannedExpense(
    id: $checkedConvert('id', (v) => v as String),
    description: $checkedConvert('description', (v) => v as String),
    amount: $checkedConvert('amount', (v) => (v as num).toDouble()),
    dueDate: $checkedConvert(
      'due_date',
      (v) => DueDate.fromJson(v as Map<String, dynamic>),
    ),
    isCompleted: $checkedConvert('is_completed', (v) => v as bool? ?? false),
  );
  return val;
}, fieldKeyMap: const {'dueDate': 'due_date', 'isCompleted': 'is_completed'});

Map<String, dynamic> _$PlannedExpenseToJson(_PlannedExpense instance) =>
    <String, dynamic>{
      'id': instance.id,
      'description': instance.description,
      'amount': instance.amount,
      'due_date': instance.dueDate.toJson(),
      'is_completed': instance.isCompleted,
    };
