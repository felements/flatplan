// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'period_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CategoryStats {

 String get categoryId; String get name; CategoryType get type; double get limit; double get totalSpent; double get totalPlanned; double get remaining; double get heatPercentage; bool get isOverBudget; bool get isDailyAllowance; bool get plannedExceedsLimit; List<PlannedExpenseStatus> get plannedExpenseStatuses; double? get dailyAllowanceAmount;/// What was spent per day across a finished period. Takes the place of
/// [dailyAllowanceAmount], which has nothing left to divide once the
/// period is over.
 double? get averageDailySpent;/// What the budget allowed per day across a finished period, or null
/// when there was no budget to pace against.
 double? get plannedDailyPace;/// Where this period lands at the previous period's rate.
 SpendingTrend? get trend;/// What is safe to spend on the next shop.
 BasketAdvice? get basket;/// A typical purchase and how often the budget affords one. The
/// counterpart to [basket], for categories with no threshold set.
 TypicalPurchase? get typical;
/// Create a copy of CategoryStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryStatsCopyWith<CategoryStats> get copyWith => _$CategoryStatsCopyWithImpl<CategoryStats>(this as CategoryStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CategoryStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryStats&&(identical(other.categoryId, _this.categoryId) || other.categoryId == _this.categoryId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.totalSpent, _this.totalSpent) || other.totalSpent == _this.totalSpent)&&(identical(other.totalPlanned, _this.totalPlanned) || other.totalPlanned == _this.totalPlanned)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining)&&(identical(other.heatPercentage, _this.heatPercentage) || other.heatPercentage == _this.heatPercentage)&&(identical(other.isOverBudget, _this.isOverBudget) || other.isOverBudget == _this.isOverBudget)&&(identical(other.isDailyAllowance, _this.isDailyAllowance) || other.isDailyAllowance == _this.isDailyAllowance)&&(identical(other.plannedExceedsLimit, _this.plannedExceedsLimit) || other.plannedExceedsLimit == _this.plannedExceedsLimit)&&const DeepCollectionEquality().equals(other.plannedExpenseStatuses, _this.plannedExpenseStatuses)&&(identical(other.dailyAllowanceAmount, _this.dailyAllowanceAmount) || other.dailyAllowanceAmount == _this.dailyAllowanceAmount)&&(identical(other.averageDailySpent, _this.averageDailySpent) || other.averageDailySpent == _this.averageDailySpent)&&(identical(other.plannedDailyPace, _this.plannedDailyPace) || other.plannedDailyPace == _this.plannedDailyPace)&&(identical(other.trend, _this.trend) || other.trend == _this.trend)&&(identical(other.basket, _this.basket) || other.basket == _this.basket)&&(identical(other.typical, _this.typical) || other.typical == _this.typical));
}


@override
int get hashCode {
  final _this = this as CategoryStats;
  return Object.hash(runtimeType,_this.categoryId,_this.name,_this.type,_this.limit,_this.totalSpent,_this.totalPlanned,_this.remaining,_this.heatPercentage,_this.isOverBudget,_this.isDailyAllowance,_this.plannedExceedsLimit,const DeepCollectionEquality().hash(_this.plannedExpenseStatuses),_this.dailyAllowanceAmount,_this.averageDailySpent,_this.plannedDailyPace,_this.trend,_this.basket,_this.typical);
}

@override
String toString() {
  final _this = this as CategoryStats;
  return 'CategoryStats(categoryId: ${_this.categoryId}, name: ${_this.name}, type: ${_this.type}, limit: ${_this.limit}, totalSpent: ${_this.totalSpent}, totalPlanned: ${_this.totalPlanned}, remaining: ${_this.remaining}, heatPercentage: ${_this.heatPercentage}, isOverBudget: ${_this.isOverBudget}, isDailyAllowance: ${_this.isDailyAllowance}, plannedExceedsLimit: ${_this.plannedExceedsLimit}, plannedExpenseStatuses: ${_this.plannedExpenseStatuses}, dailyAllowanceAmount: ${_this.dailyAllowanceAmount}, averageDailySpent: ${_this.averageDailySpent}, plannedDailyPace: ${_this.plannedDailyPace}, trend: ${_this.trend}, basket: ${_this.basket}, typical: ${_this.typical})';
}


}

/// @nodoc
abstract mixin class $CategoryStatsCopyWith<$Res>  {
  factory $CategoryStatsCopyWith(CategoryStats value, $Res Function(CategoryStats) _then) = _$CategoryStatsCopyWithImpl;
@useResult
$Res call({
 String categoryId, String name, CategoryType type, double limit, double totalSpent, double totalPlanned, double remaining, double heatPercentage, bool isOverBudget, bool isDailyAllowance, bool plannedExceedsLimit, List<PlannedExpenseStatus> plannedExpenseStatuses, double? dailyAllowanceAmount, double? averageDailySpent, double? plannedDailyPace, SpendingTrend? trend, BasketAdvice? basket, TypicalPurchase? typical
});


$SpendingTrendCopyWith<$Res>? get trend;$BasketAdviceCopyWith<$Res>? get basket;$TypicalPurchaseCopyWith<$Res>? get typical;

}
/// @nodoc
class _$CategoryStatsCopyWithImpl<$Res>
    implements $CategoryStatsCopyWith<$Res> {
  _$CategoryStatsCopyWithImpl(this._self, this._then);

  final CategoryStats _self;
  final $Res Function(CategoryStats) _then;

/// Create a copy of CategoryStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? categoryId = null,Object? name = null,Object? type = null,Object? limit = null,Object? totalSpent = null,Object? totalPlanned = null,Object? remaining = null,Object? heatPercentage = null,Object? isOverBudget = null,Object? isDailyAllowance = null,Object? plannedExceedsLimit = null,Object? plannedExpenseStatuses = null,Object? dailyAllowanceAmount = freezed,Object? averageDailySpent = freezed,Object? plannedDailyPace = freezed,Object? trend = freezed,Object? basket = freezed,Object? typical = freezed,}) {
  return _then(CategoryStats(
categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CategoryType,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as double,totalSpent: null == totalSpent ? _self.totalSpent : totalSpent // ignore: cast_nullable_to_non_nullable
as double,totalPlanned: null == totalPlanned ? _self.totalPlanned : totalPlanned // ignore: cast_nullable_to_non_nullable
as double,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as double,heatPercentage: null == heatPercentage ? _self.heatPercentage : heatPercentage // ignore: cast_nullable_to_non_nullable
as double,isOverBudget: null == isOverBudget ? _self.isOverBudget : isOverBudget // ignore: cast_nullable_to_non_nullable
as bool,isDailyAllowance: null == isDailyAllowance ? _self.isDailyAllowance : isDailyAllowance // ignore: cast_nullable_to_non_nullable
as bool,plannedExceedsLimit: null == plannedExceedsLimit ? _self.plannedExceedsLimit : plannedExceedsLimit // ignore: cast_nullable_to_non_nullable
as bool,plannedExpenseStatuses: null == plannedExpenseStatuses ? _self.plannedExpenseStatuses : plannedExpenseStatuses // ignore: cast_nullable_to_non_nullable
as List<PlannedExpenseStatus>,dailyAllowanceAmount: freezed == dailyAllowanceAmount ? _self.dailyAllowanceAmount : dailyAllowanceAmount // ignore: cast_nullable_to_non_nullable
as double?,averageDailySpent: freezed == averageDailySpent ? _self.averageDailySpent : averageDailySpent // ignore: cast_nullable_to_non_nullable
as double?,plannedDailyPace: freezed == plannedDailyPace ? _self.plannedDailyPace : plannedDailyPace // ignore: cast_nullable_to_non_nullable
as double?,trend: freezed == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as SpendingTrend?,basket: freezed == basket ? _self.basket : basket // ignore: cast_nullable_to_non_nullable
as BasketAdvice?,typical: freezed == typical ? _self.typical : typical // ignore: cast_nullable_to_non_nullable
as TypicalPurchase?,
  ));
}
/// Create a copy of CategoryStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpendingTrendCopyWith<$Res>? get trend {
    if (_self.trend == null) {
    return null;
  }

  return $SpendingTrendCopyWith<$Res>(_self.trend!, (value) {
    return _then(_self.copyWith(trend: value));
  });
}/// Create a copy of CategoryStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BasketAdviceCopyWith<$Res>? get basket {
    if (_self.basket == null) {
    return null;
  }

  return $BasketAdviceCopyWith<$Res>(_self.basket!, (value) {
    return _then(_self.copyWith(basket: value));
  });
}/// Create a copy of CategoryStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TypicalPurchaseCopyWith<$Res>? get typical {
    if (_self.typical == null) {
    return null;
  }

  return $TypicalPurchaseCopyWith<$Res>(_self.typical!, (value) {
    return _then(_self.copyWith(typical: value));
  });
}
}


/// Adds pattern-matching-related methods to [CategoryStats].
extension CategoryStatsPatterns on CategoryStats {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryStats() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryStats value)  $default,){
final _that = this;
switch (_that) {
case _CategoryStats():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryStats value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryStats() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String categoryId,  String name,  CategoryType type,  double limit,  double totalSpent,  double totalPlanned,  double remaining,  double heatPercentage,  bool isOverBudget,  bool isDailyAllowance,  bool plannedExceedsLimit,  List<PlannedExpenseStatus> plannedExpenseStatuses,  double? dailyAllowanceAmount,  double? averageDailySpent,  double? plannedDailyPace,  SpendingTrend? trend,  BasketAdvice? basket,  TypicalPurchase? typical)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryStats() when $default != null:
return $default(_that.categoryId,_that.name,_that.type,_that.limit,_that.totalSpent,_that.totalPlanned,_that.remaining,_that.heatPercentage,_that.isOverBudget,_that.isDailyAllowance,_that.plannedExceedsLimit,_that.plannedExpenseStatuses,_that.dailyAllowanceAmount,_that.averageDailySpent,_that.plannedDailyPace,_that.trend,_that.basket,_that.typical);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String categoryId,  String name,  CategoryType type,  double limit,  double totalSpent,  double totalPlanned,  double remaining,  double heatPercentage,  bool isOverBudget,  bool isDailyAllowance,  bool plannedExceedsLimit,  List<PlannedExpenseStatus> plannedExpenseStatuses,  double? dailyAllowanceAmount,  double? averageDailySpent,  double? plannedDailyPace,  SpendingTrend? trend,  BasketAdvice? basket,  TypicalPurchase? typical)  $default,) {final _that = this;
switch (_that) {
case _CategoryStats():
return $default(_that.categoryId,_that.name,_that.type,_that.limit,_that.totalSpent,_that.totalPlanned,_that.remaining,_that.heatPercentage,_that.isOverBudget,_that.isDailyAllowance,_that.plannedExceedsLimit,_that.plannedExpenseStatuses,_that.dailyAllowanceAmount,_that.averageDailySpent,_that.plannedDailyPace,_that.trend,_that.basket,_that.typical);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String categoryId,  String name,  CategoryType type,  double limit,  double totalSpent,  double totalPlanned,  double remaining,  double heatPercentage,  bool isOverBudget,  bool isDailyAllowance,  bool plannedExceedsLimit,  List<PlannedExpenseStatus> plannedExpenseStatuses,  double? dailyAllowanceAmount,  double? averageDailySpent,  double? plannedDailyPace,  SpendingTrend? trend,  BasketAdvice? basket,  TypicalPurchase? typical)?  $default,) {final _that = this;
switch (_that) {
case _CategoryStats() when $default != null:
return $default(_that.categoryId,_that.name,_that.type,_that.limit,_that.totalSpent,_that.totalPlanned,_that.remaining,_that.heatPercentage,_that.isOverBudget,_that.isDailyAllowance,_that.plannedExceedsLimit,_that.plannedExpenseStatuses,_that.dailyAllowanceAmount,_that.averageDailySpent,_that.plannedDailyPace,_that.trend,_that.basket,_that.typical);case _:
  return null;

}
}

}

/// @nodoc


class _CategoryStats extends CategoryStats {
  const _CategoryStats({required this.categoryId, required this.name, required this.type, required this.limit, required this.totalSpent, required this.totalPlanned, required this.remaining, required this.heatPercentage, required this.isOverBudget, required this.isDailyAllowance, this.plannedExceedsLimit = false,  List<PlannedExpenseStatus> plannedExpenseStatuses = const [], this.dailyAllowanceAmount, this.averageDailySpent, this.plannedDailyPace, this.trend, this.basket, this.typical}): _plannedExpenseStatuses = plannedExpenseStatuses,super._();
  

@override final  String categoryId;
@override final  String name;
@override final  CategoryType type;
@override final  double limit;
@override final  double totalSpent;
@override final  double totalPlanned;
@override final  double remaining;
@override final  double heatPercentage;
@override final  bool isOverBudget;
@override final  bool isDailyAllowance;
@override@JsonKey() final  bool plannedExceedsLimit;
 final  List<PlannedExpenseStatus> _plannedExpenseStatuses;
@override@JsonKey() List<PlannedExpenseStatus> get plannedExpenseStatuses {
  if (_plannedExpenseStatuses is EqualUnmodifiableListView) return _plannedExpenseStatuses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_plannedExpenseStatuses);
}

@override final  double? dailyAllowanceAmount;
/// What was spent per day across a finished period. Takes the place of
/// [dailyAllowanceAmount], which has nothing left to divide once the
/// period is over.
@override final  double? averageDailySpent;
/// What the budget allowed per day across a finished period, or null
/// when there was no budget to pace against.
@override final  double? plannedDailyPace;
/// Where this period lands at the previous period's rate.
@override final  SpendingTrend? trend;
/// What is safe to spend on the next shop.
@override final  BasketAdvice? basket;
/// A typical purchase and how often the budget affords one. The
/// counterpart to [basket], for categories with no threshold set.
@override final  TypicalPurchase? typical;

/// Create a copy of CategoryStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryStatsCopyWith<_CategoryStats> get copyWith => __$CategoryStatsCopyWithImpl<_CategoryStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryStats&&(identical(other.categoryId, categoryId) || other.categoryId == categoryId)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.totalSpent, totalSpent) || other.totalSpent == totalSpent)&&(identical(other.totalPlanned, totalPlanned) || other.totalPlanned == totalPlanned)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.heatPercentage, heatPercentage) || other.heatPercentage == heatPercentage)&&(identical(other.isOverBudget, isOverBudget) || other.isOverBudget == isOverBudget)&&(identical(other.isDailyAllowance, isDailyAllowance) || other.isDailyAllowance == isDailyAllowance)&&(identical(other.plannedExceedsLimit, plannedExceedsLimit) || other.plannedExceedsLimit == plannedExceedsLimit)&&const DeepCollectionEquality().equals(other.plannedExpenseStatuses, _plannedExpenseStatuses)&&(identical(other.dailyAllowanceAmount, dailyAllowanceAmount) || other.dailyAllowanceAmount == dailyAllowanceAmount)&&(identical(other.averageDailySpent, averageDailySpent) || other.averageDailySpent == averageDailySpent)&&(identical(other.plannedDailyPace, plannedDailyPace) || other.plannedDailyPace == plannedDailyPace)&&(identical(other.trend, trend) || other.trend == trend)&&(identical(other.basket, basket) || other.basket == basket)&&(identical(other.typical, typical) || other.typical == typical));
}


@override
int get hashCode {
    return Object.hash(runtimeType,categoryId,name,type,limit,totalSpent,totalPlanned,remaining,heatPercentage,isOverBudget,isDailyAllowance,plannedExceedsLimit,const DeepCollectionEquality().hash(_plannedExpenseStatuses),dailyAllowanceAmount,averageDailySpent,plannedDailyPace,trend,basket,typical);
}

@override
String toString() {
    return 'CategoryStats(categoryId: $categoryId, name: $name, type: $type, limit: $limit, totalSpent: $totalSpent, totalPlanned: $totalPlanned, remaining: $remaining, heatPercentage: $heatPercentage, isOverBudget: $isOverBudget, isDailyAllowance: $isDailyAllowance, plannedExceedsLimit: $plannedExceedsLimit, plannedExpenseStatuses: $plannedExpenseStatuses, dailyAllowanceAmount: $dailyAllowanceAmount, averageDailySpent: $averageDailySpent, plannedDailyPace: $plannedDailyPace, trend: $trend, basket: $basket, typical: $typical)';
}


}

/// @nodoc
abstract mixin class _$CategoryStatsCopyWith<$Res> implements $CategoryStatsCopyWith<$Res> {
  factory _$CategoryStatsCopyWith(_CategoryStats value, $Res Function(_CategoryStats) _then) = __$CategoryStatsCopyWithImpl;
@override @useResult
$Res call({
 String categoryId, String name, CategoryType type, double limit, double totalSpent, double totalPlanned, double remaining, double heatPercentage, bool isOverBudget, bool isDailyAllowance, bool plannedExceedsLimit, List<PlannedExpenseStatus> plannedExpenseStatuses, double? dailyAllowanceAmount, double? averageDailySpent, double? plannedDailyPace, SpendingTrend? trend, BasketAdvice? basket, TypicalPurchase? typical
});


@override $SpendingTrendCopyWith<$Res>? get trend;@override $BasketAdviceCopyWith<$Res>? get basket;@override $TypicalPurchaseCopyWith<$Res>? get typical;

}
/// @nodoc
class __$CategoryStatsCopyWithImpl<$Res>
    implements _$CategoryStatsCopyWith<$Res> {
  __$CategoryStatsCopyWithImpl(this._self, this._then);

  final _CategoryStats _self;
  final $Res Function(_CategoryStats) _then;

/// Create a copy of CategoryStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? categoryId = null,Object? name = null,Object? type = null,Object? limit = null,Object? totalSpent = null,Object? totalPlanned = null,Object? remaining = null,Object? heatPercentage = null,Object? isOverBudget = null,Object? isDailyAllowance = null,Object? plannedExceedsLimit = null,Object? plannedExpenseStatuses = null,Object? dailyAllowanceAmount = freezed,Object? averageDailySpent = freezed,Object? plannedDailyPace = freezed,Object? trend = freezed,Object? basket = freezed,Object? typical = freezed,}) {
  return _then(_CategoryStats(
categoryId: null == categoryId ? _self.categoryId : categoryId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CategoryType,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as double,totalSpent: null == totalSpent ? _self.totalSpent : totalSpent // ignore: cast_nullable_to_non_nullable
as double,totalPlanned: null == totalPlanned ? _self.totalPlanned : totalPlanned // ignore: cast_nullable_to_non_nullable
as double,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as double,heatPercentage: null == heatPercentage ? _self.heatPercentage : heatPercentage // ignore: cast_nullable_to_non_nullable
as double,isOverBudget: null == isOverBudget ? _self.isOverBudget : isOverBudget // ignore: cast_nullable_to_non_nullable
as bool,isDailyAllowance: null == isDailyAllowance ? _self.isDailyAllowance : isDailyAllowance // ignore: cast_nullable_to_non_nullable
as bool,plannedExceedsLimit: null == plannedExceedsLimit ? _self.plannedExceedsLimit : plannedExceedsLimit // ignore: cast_nullable_to_non_nullable
as bool,plannedExpenseStatuses: null == plannedExpenseStatuses ? _self._plannedExpenseStatuses : plannedExpenseStatuses // ignore: cast_nullable_to_non_nullable
as List<PlannedExpenseStatus>,dailyAllowanceAmount: freezed == dailyAllowanceAmount ? _self.dailyAllowanceAmount : dailyAllowanceAmount // ignore: cast_nullable_to_non_nullable
as double?,averageDailySpent: freezed == averageDailySpent ? _self.averageDailySpent : averageDailySpent // ignore: cast_nullable_to_non_nullable
as double?,plannedDailyPace: freezed == plannedDailyPace ? _self.plannedDailyPace : plannedDailyPace // ignore: cast_nullable_to_non_nullable
as double?,trend: freezed == trend ? _self.trend : trend // ignore: cast_nullable_to_non_nullable
as SpendingTrend?,basket: freezed == basket ? _self.basket : basket // ignore: cast_nullable_to_non_nullable
as BasketAdvice?,typical: freezed == typical ? _self.typical : typical // ignore: cast_nullable_to_non_nullable
as TypicalPurchase?,
  ));
}

/// Create a copy of CategoryStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SpendingTrendCopyWith<$Res>? get trend {
    if (_self.trend == null) {
    return null;
  }

  return $SpendingTrendCopyWith<$Res>(_self.trend!, (value) {
    return _then(_self.copyWith(trend: value));
  });
}/// Create a copy of CategoryStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BasketAdviceCopyWith<$Res>? get basket {
    if (_self.basket == null) {
    return null;
  }

  return $BasketAdviceCopyWith<$Res>(_self.basket!, (value) {
    return _then(_self.copyWith(basket: value));
  });
}/// Create a copy of CategoryStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TypicalPurchaseCopyWith<$Res>? get typical {
    if (_self.typical == null) {
    return null;
  }

  return $TypicalPurchaseCopyWith<$Res>(_self.typical!, (value) {
    return _then(_self.copyWith(typical: value));
  });
}
}

/// @nodoc
mixin _$PeriodStats {

 double get totalMandatoryBudget; double get totalMandatorySpent; double get totalOptionalBudget; double get totalOptionalSpent; double get totalBudget; double get totalSpent; double get overallRemaining; double get remainingFreeBalance; double get totalIncome; double get totalFactIncome;/// How far the period is over budget: the sum, across expense
/// categories, of what each spent beyond its own limit. Categories
/// under their limit contribute nothing, so an underspend in one
/// category never hides an overshoot in another.
 double get totalOverspent;/// How many expense categories are over their limit.
 int get overBudgetCount; List<CategoryStats> get categoryStats;
/// Create a copy of PeriodStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PeriodStatsCopyWith<PeriodStats> get copyWith => _$PeriodStatsCopyWithImpl<PeriodStats>(this as PeriodStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PeriodStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PeriodStats&&(identical(other.totalMandatoryBudget, _this.totalMandatoryBudget) || other.totalMandatoryBudget == _this.totalMandatoryBudget)&&(identical(other.totalMandatorySpent, _this.totalMandatorySpent) || other.totalMandatorySpent == _this.totalMandatorySpent)&&(identical(other.totalOptionalBudget, _this.totalOptionalBudget) || other.totalOptionalBudget == _this.totalOptionalBudget)&&(identical(other.totalOptionalSpent, _this.totalOptionalSpent) || other.totalOptionalSpent == _this.totalOptionalSpent)&&(identical(other.totalBudget, _this.totalBudget) || other.totalBudget == _this.totalBudget)&&(identical(other.totalSpent, _this.totalSpent) || other.totalSpent == _this.totalSpent)&&(identical(other.overallRemaining, _this.overallRemaining) || other.overallRemaining == _this.overallRemaining)&&(identical(other.remainingFreeBalance, _this.remainingFreeBalance) || other.remainingFreeBalance == _this.remainingFreeBalance)&&(identical(other.totalIncome, _this.totalIncome) || other.totalIncome == _this.totalIncome)&&(identical(other.totalFactIncome, _this.totalFactIncome) || other.totalFactIncome == _this.totalFactIncome)&&(identical(other.totalOverspent, _this.totalOverspent) || other.totalOverspent == _this.totalOverspent)&&(identical(other.overBudgetCount, _this.overBudgetCount) || other.overBudgetCount == _this.overBudgetCount)&&const DeepCollectionEquality().equals(other.categoryStats, _this.categoryStats));
}


@override
int get hashCode {
  final _this = this as PeriodStats;
  return Object.hash(runtimeType,_this.totalMandatoryBudget,_this.totalMandatorySpent,_this.totalOptionalBudget,_this.totalOptionalSpent,_this.totalBudget,_this.totalSpent,_this.overallRemaining,_this.remainingFreeBalance,_this.totalIncome,_this.totalFactIncome,_this.totalOverspent,_this.overBudgetCount,const DeepCollectionEquality().hash(_this.categoryStats));
}

@override
String toString() {
  final _this = this as PeriodStats;
  return 'PeriodStats(totalMandatoryBudget: ${_this.totalMandatoryBudget}, totalMandatorySpent: ${_this.totalMandatorySpent}, totalOptionalBudget: ${_this.totalOptionalBudget}, totalOptionalSpent: ${_this.totalOptionalSpent}, totalBudget: ${_this.totalBudget}, totalSpent: ${_this.totalSpent}, overallRemaining: ${_this.overallRemaining}, remainingFreeBalance: ${_this.remainingFreeBalance}, totalIncome: ${_this.totalIncome}, totalFactIncome: ${_this.totalFactIncome}, totalOverspent: ${_this.totalOverspent}, overBudgetCount: ${_this.overBudgetCount}, categoryStats: ${_this.categoryStats})';
}


}

/// @nodoc
abstract mixin class $PeriodStatsCopyWith<$Res>  {
  factory $PeriodStatsCopyWith(PeriodStats value, $Res Function(PeriodStats) _then) = _$PeriodStatsCopyWithImpl;
@useResult
$Res call({
 double totalMandatoryBudget, double totalMandatorySpent, double totalOptionalBudget, double totalOptionalSpent, double totalBudget, double totalSpent, double overallRemaining, double remainingFreeBalance, double totalIncome, double totalFactIncome, double totalOverspent, int overBudgetCount, List<CategoryStats> categoryStats
});




}
/// @nodoc
class _$PeriodStatsCopyWithImpl<$Res>
    implements $PeriodStatsCopyWith<$Res> {
  _$PeriodStatsCopyWithImpl(this._self, this._then);

  final PeriodStats _self;
  final $Res Function(PeriodStats) _then;

/// Create a copy of PeriodStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalMandatoryBudget = null,Object? totalMandatorySpent = null,Object? totalOptionalBudget = null,Object? totalOptionalSpent = null,Object? totalBudget = null,Object? totalSpent = null,Object? overallRemaining = null,Object? remainingFreeBalance = null,Object? totalIncome = null,Object? totalFactIncome = null,Object? totalOverspent = null,Object? overBudgetCount = null,Object? categoryStats = null,}) {
  return _then(PeriodStats(
totalMandatoryBudget: null == totalMandatoryBudget ? _self.totalMandatoryBudget : totalMandatoryBudget // ignore: cast_nullable_to_non_nullable
as double,totalMandatorySpent: null == totalMandatorySpent ? _self.totalMandatorySpent : totalMandatorySpent // ignore: cast_nullable_to_non_nullable
as double,totalOptionalBudget: null == totalOptionalBudget ? _self.totalOptionalBudget : totalOptionalBudget // ignore: cast_nullable_to_non_nullable
as double,totalOptionalSpent: null == totalOptionalSpent ? _self.totalOptionalSpent : totalOptionalSpent // ignore: cast_nullable_to_non_nullable
as double,totalBudget: null == totalBudget ? _self.totalBudget : totalBudget // ignore: cast_nullable_to_non_nullable
as double,totalSpent: null == totalSpent ? _self.totalSpent : totalSpent // ignore: cast_nullable_to_non_nullable
as double,overallRemaining: null == overallRemaining ? _self.overallRemaining : overallRemaining // ignore: cast_nullable_to_non_nullable
as double,remainingFreeBalance: null == remainingFreeBalance ? _self.remainingFreeBalance : remainingFreeBalance // ignore: cast_nullable_to_non_nullable
as double,totalIncome: null == totalIncome ? _self.totalIncome : totalIncome // ignore: cast_nullable_to_non_nullable
as double,totalFactIncome: null == totalFactIncome ? _self.totalFactIncome : totalFactIncome // ignore: cast_nullable_to_non_nullable
as double,totalOverspent: null == totalOverspent ? _self.totalOverspent : totalOverspent // ignore: cast_nullable_to_non_nullable
as double,overBudgetCount: null == overBudgetCount ? _self.overBudgetCount : overBudgetCount // ignore: cast_nullable_to_non_nullable
as int,categoryStats: null == categoryStats ? _self.categoryStats : categoryStats // ignore: cast_nullable_to_non_nullable
as List<CategoryStats>,
  ));
}

}


/// Adds pattern-matching-related methods to [PeriodStats].
extension PeriodStatsPatterns on PeriodStats {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PeriodStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PeriodStats() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PeriodStats value)  $default,){
final _that = this;
switch (_that) {
case _PeriodStats():
return $default(_that);}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PeriodStats value)?  $default,){
final _that = this;
switch (_that) {
case _PeriodStats() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double totalMandatoryBudget,  double totalMandatorySpent,  double totalOptionalBudget,  double totalOptionalSpent,  double totalBudget,  double totalSpent,  double overallRemaining,  double remainingFreeBalance,  double totalIncome,  double totalFactIncome,  double totalOverspent,  int overBudgetCount,  List<CategoryStats> categoryStats)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PeriodStats() when $default != null:
return $default(_that.totalMandatoryBudget,_that.totalMandatorySpent,_that.totalOptionalBudget,_that.totalOptionalSpent,_that.totalBudget,_that.totalSpent,_that.overallRemaining,_that.remainingFreeBalance,_that.totalIncome,_that.totalFactIncome,_that.totalOverspent,_that.overBudgetCount,_that.categoryStats);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double totalMandatoryBudget,  double totalMandatorySpent,  double totalOptionalBudget,  double totalOptionalSpent,  double totalBudget,  double totalSpent,  double overallRemaining,  double remainingFreeBalance,  double totalIncome,  double totalFactIncome,  double totalOverspent,  int overBudgetCount,  List<CategoryStats> categoryStats)  $default,) {final _that = this;
switch (_that) {
case _PeriodStats():
return $default(_that.totalMandatoryBudget,_that.totalMandatorySpent,_that.totalOptionalBudget,_that.totalOptionalSpent,_that.totalBudget,_that.totalSpent,_that.overallRemaining,_that.remainingFreeBalance,_that.totalIncome,_that.totalFactIncome,_that.totalOverspent,_that.overBudgetCount,_that.categoryStats);}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double totalMandatoryBudget,  double totalMandatorySpent,  double totalOptionalBudget,  double totalOptionalSpent,  double totalBudget,  double totalSpent,  double overallRemaining,  double remainingFreeBalance,  double totalIncome,  double totalFactIncome,  double totalOverspent,  int overBudgetCount,  List<CategoryStats> categoryStats)?  $default,) {final _that = this;
switch (_that) {
case _PeriodStats() when $default != null:
return $default(_that.totalMandatoryBudget,_that.totalMandatorySpent,_that.totalOptionalBudget,_that.totalOptionalSpent,_that.totalBudget,_that.totalSpent,_that.overallRemaining,_that.remainingFreeBalance,_that.totalIncome,_that.totalFactIncome,_that.totalOverspent,_that.overBudgetCount,_that.categoryStats);case _:
  return null;

}
}

}

/// @nodoc


class _PeriodStats implements PeriodStats {
  const _PeriodStats({required this.totalMandatoryBudget, required this.totalMandatorySpent, required this.totalOptionalBudget, required this.totalOptionalSpent, required this.totalBudget, required this.totalSpent, required this.overallRemaining, required this.remainingFreeBalance, required this.totalIncome, required this.totalFactIncome, required this.totalOverspent, required this.overBudgetCount, required  List<CategoryStats> categoryStats}): _categoryStats = categoryStats;
  

@override final  double totalMandatoryBudget;
@override final  double totalMandatorySpent;
@override final  double totalOptionalBudget;
@override final  double totalOptionalSpent;
@override final  double totalBudget;
@override final  double totalSpent;
@override final  double overallRemaining;
@override final  double remainingFreeBalance;
@override final  double totalIncome;
@override final  double totalFactIncome;
/// How far the period is over budget: the sum, across expense
/// categories, of what each spent beyond its own limit. Categories
/// under their limit contribute nothing, so an underspend in one
/// category never hides an overshoot in another.
@override final  double totalOverspent;
/// How many expense categories are over their limit.
@override final  int overBudgetCount;
 final  List<CategoryStats> _categoryStats;
@override List<CategoryStats> get categoryStats {
  if (_categoryStats is EqualUnmodifiableListView) return _categoryStats;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categoryStats);
}


/// Create a copy of PeriodStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PeriodStatsCopyWith<_PeriodStats> get copyWith => __$PeriodStatsCopyWithImpl<_PeriodStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PeriodStats&&(identical(other.totalMandatoryBudget, totalMandatoryBudget) || other.totalMandatoryBudget == totalMandatoryBudget)&&(identical(other.totalMandatorySpent, totalMandatorySpent) || other.totalMandatorySpent == totalMandatorySpent)&&(identical(other.totalOptionalBudget, totalOptionalBudget) || other.totalOptionalBudget == totalOptionalBudget)&&(identical(other.totalOptionalSpent, totalOptionalSpent) || other.totalOptionalSpent == totalOptionalSpent)&&(identical(other.totalBudget, totalBudget) || other.totalBudget == totalBudget)&&(identical(other.totalSpent, totalSpent) || other.totalSpent == totalSpent)&&(identical(other.overallRemaining, overallRemaining) || other.overallRemaining == overallRemaining)&&(identical(other.remainingFreeBalance, remainingFreeBalance) || other.remainingFreeBalance == remainingFreeBalance)&&(identical(other.totalIncome, totalIncome) || other.totalIncome == totalIncome)&&(identical(other.totalFactIncome, totalFactIncome) || other.totalFactIncome == totalFactIncome)&&(identical(other.totalOverspent, totalOverspent) || other.totalOverspent == totalOverspent)&&(identical(other.overBudgetCount, overBudgetCount) || other.overBudgetCount == overBudgetCount)&&const DeepCollectionEquality().equals(other.categoryStats, _categoryStats));
}


@override
int get hashCode {
    return Object.hash(runtimeType,totalMandatoryBudget,totalMandatorySpent,totalOptionalBudget,totalOptionalSpent,totalBudget,totalSpent,overallRemaining,remainingFreeBalance,totalIncome,totalFactIncome,totalOverspent,overBudgetCount,const DeepCollectionEquality().hash(_categoryStats));
}

@override
String toString() {
    return 'PeriodStats(totalMandatoryBudget: $totalMandatoryBudget, totalMandatorySpent: $totalMandatorySpent, totalOptionalBudget: $totalOptionalBudget, totalOptionalSpent: $totalOptionalSpent, totalBudget: $totalBudget, totalSpent: $totalSpent, overallRemaining: $overallRemaining, remainingFreeBalance: $remainingFreeBalance, totalIncome: $totalIncome, totalFactIncome: $totalFactIncome, totalOverspent: $totalOverspent, overBudgetCount: $overBudgetCount, categoryStats: $categoryStats)';
}


}

/// @nodoc
abstract mixin class _$PeriodStatsCopyWith<$Res> implements $PeriodStatsCopyWith<$Res> {
  factory _$PeriodStatsCopyWith(_PeriodStats value, $Res Function(_PeriodStats) _then) = __$PeriodStatsCopyWithImpl;
@override @useResult
$Res call({
 double totalMandatoryBudget, double totalMandatorySpent, double totalOptionalBudget, double totalOptionalSpent, double totalBudget, double totalSpent, double overallRemaining, double remainingFreeBalance, double totalIncome, double totalFactIncome, double totalOverspent, int overBudgetCount, List<CategoryStats> categoryStats
});




}
/// @nodoc
class __$PeriodStatsCopyWithImpl<$Res>
    implements _$PeriodStatsCopyWith<$Res> {
  __$PeriodStatsCopyWithImpl(this._self, this._then);

  final _PeriodStats _self;
  final $Res Function(_PeriodStats) _then;

/// Create a copy of PeriodStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalMandatoryBudget = null,Object? totalMandatorySpent = null,Object? totalOptionalBudget = null,Object? totalOptionalSpent = null,Object? totalBudget = null,Object? totalSpent = null,Object? overallRemaining = null,Object? remainingFreeBalance = null,Object? totalIncome = null,Object? totalFactIncome = null,Object? totalOverspent = null,Object? overBudgetCount = null,Object? categoryStats = null,}) {
  return _then(_PeriodStats(
totalMandatoryBudget: null == totalMandatoryBudget ? _self.totalMandatoryBudget : totalMandatoryBudget // ignore: cast_nullable_to_non_nullable
as double,totalMandatorySpent: null == totalMandatorySpent ? _self.totalMandatorySpent : totalMandatorySpent // ignore: cast_nullable_to_non_nullable
as double,totalOptionalBudget: null == totalOptionalBudget ? _self.totalOptionalBudget : totalOptionalBudget // ignore: cast_nullable_to_non_nullable
as double,totalOptionalSpent: null == totalOptionalSpent ? _self.totalOptionalSpent : totalOptionalSpent // ignore: cast_nullable_to_non_nullable
as double,totalBudget: null == totalBudget ? _self.totalBudget : totalBudget // ignore: cast_nullable_to_non_nullable
as double,totalSpent: null == totalSpent ? _self.totalSpent : totalSpent // ignore: cast_nullable_to_non_nullable
as double,overallRemaining: null == overallRemaining ? _self.overallRemaining : overallRemaining // ignore: cast_nullable_to_non_nullable
as double,remainingFreeBalance: null == remainingFreeBalance ? _self.remainingFreeBalance : remainingFreeBalance // ignore: cast_nullable_to_non_nullable
as double,totalIncome: null == totalIncome ? _self.totalIncome : totalIncome // ignore: cast_nullable_to_non_nullable
as double,totalFactIncome: null == totalFactIncome ? _self.totalFactIncome : totalFactIncome // ignore: cast_nullable_to_non_nullable
as double,totalOverspent: null == totalOverspent ? _self.totalOverspent : totalOverspent // ignore: cast_nullable_to_non_nullable
as double,overBudgetCount: null == overBudgetCount ? _self.overBudgetCount : overBudgetCount // ignore: cast_nullable_to_non_nullable
as int,categoryStats: null == categoryStats ? _self._categoryStats : categoryStats // ignore: cast_nullable_to_non_nullable
as List<CategoryStats>,
  ));
}


}

// dart format on
