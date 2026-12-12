// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budget_scale.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScaleSegment {

 ScaleSegmentKind get kind; double get amount;/// Equal slices the segment is cut into; null when it is one piece.
 double? get slices;
/// Create a copy of ScaleSegment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScaleSegmentCopyWith<ScaleSegment> get copyWith => _$ScaleSegmentCopyWithImpl<ScaleSegment>(this as ScaleSegment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScaleSegment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScaleSegment&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.slices, _this.slices) || other.slices == _this.slices));
}


@override
int get hashCode {
  final _this = this as ScaleSegment;
  return Object.hash(runtimeType,_this.kind,_this.amount,_this.slices);
}

@override
String toString() {
  final _this = this as ScaleSegment;
  return 'ScaleSegment(kind: ${_this.kind}, amount: ${_this.amount}, slices: ${_this.slices})';
}


}

/// @nodoc
abstract mixin class $ScaleSegmentCopyWith<$Res>  {
  factory $ScaleSegmentCopyWith(ScaleSegment value, $Res Function(ScaleSegment) _then) = _$ScaleSegmentCopyWithImpl;
@useResult
$Res call({
 ScaleSegmentKind kind, double amount, double? slices
});




}
/// @nodoc
class _$ScaleSegmentCopyWithImpl<$Res>
    implements $ScaleSegmentCopyWith<$Res> {
  _$ScaleSegmentCopyWithImpl(this._self, this._then);

  final ScaleSegment _self;
  final $Res Function(ScaleSegment) _then;

/// Create a copy of ScaleSegment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? amount = null,Object? slices = freezed,}) {
  return _then(ScaleSegment(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ScaleSegmentKind,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,slices: freezed == slices ? _self.slices : slices // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScaleSegment].
extension ScaleSegmentPatterns on ScaleSegment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScaleSegment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScaleSegment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScaleSegment value)  $default,){
final _that = this;
switch (_that) {
case _ScaleSegment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScaleSegment value)?  $default,){
final _that = this;
switch (_that) {
case _ScaleSegment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ScaleSegmentKind kind,  double amount,  double? slices)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScaleSegment() when $default != null:
return $default(_that.kind,_that.amount,_that.slices);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ScaleSegmentKind kind,  double amount,  double? slices)  $default,) {final _that = this;
switch (_that) {
case _ScaleSegment():
return $default(_that.kind,_that.amount,_that.slices);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ScaleSegmentKind kind,  double amount,  double? slices)?  $default,) {final _that = this;
switch (_that) {
case _ScaleSegment() when $default != null:
return $default(_that.kind,_that.amount,_that.slices);case _:
  return null;

}
}

}

/// @nodoc


class _ScaleSegment implements ScaleSegment {
  const _ScaleSegment({required this.kind, required this.amount, this.slices});
  

@override final  ScaleSegmentKind kind;
@override final  double amount;
/// Equal slices the segment is cut into; null when it is one piece.
@override final  double? slices;

/// Create a copy of ScaleSegment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScaleSegmentCopyWith<_ScaleSegment> get copyWith => __$ScaleSegmentCopyWithImpl<_ScaleSegment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScaleSegment&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.slices, slices) || other.slices == slices));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,amount,slices);
}

@override
String toString() {
    return 'ScaleSegment(kind: $kind, amount: $amount, slices: $slices)';
}


}

/// @nodoc
abstract mixin class _$ScaleSegmentCopyWith<$Res> implements $ScaleSegmentCopyWith<$Res> {
  factory _$ScaleSegmentCopyWith(_ScaleSegment value, $Res Function(_ScaleSegment) _then) = __$ScaleSegmentCopyWithImpl;
@override @useResult
$Res call({
 ScaleSegmentKind kind, double amount, double? slices
});




}
/// @nodoc
class __$ScaleSegmentCopyWithImpl<$Res>
    implements _$ScaleSegmentCopyWith<$Res> {
  __$ScaleSegmentCopyWithImpl(this._self, this._then);

  final _ScaleSegment _self;
  final $Res Function(_ScaleSegment) _then;

/// Create a copy of ScaleSegment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? amount = null,Object? slices = freezed,}) {
  return _then(_ScaleSegment(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ScaleSegmentKind,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,slices: freezed == slices ? _self.slices : slices // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$BudgetScale {

/// The axis runs from zero to this: the largest of the limit, what is
/// spent and the projection.
 double get axisMax; double get limit;/// The Budget bar's segments, in drawing order.
 List<ScaleSegment> get budget;/// The Forecast bar's segments, in drawing order. Empty when there is no
/// trend, and also when a trend has nothing to draw: nothing spent and
/// nothing projected.
 List<ScaleSegment> get forecast;/// Spent beyond the limit; zero when within it.
 double get overLimit;/// How far under the limit the projection lands; null when over or no
/// trend.
 double? get forecastUnderLimit;/// Typical purchases the remaining budget affords; null without one.
 double? get typicalPurchasesLeft;/// Basket advice applies and its small-purchase reserve is spent.
 bool get reserveUsedUp;
/// Create a copy of BudgetScale
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BudgetScaleCopyWith<BudgetScale> get copyWith => _$BudgetScaleCopyWithImpl<BudgetScale>(this as BudgetScale, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BudgetScale;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetScale&&(identical(other.axisMax, _this.axisMax) || other.axisMax == _this.axisMax)&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&const DeepCollectionEquality().equals(other.budget, _this.budget)&&const DeepCollectionEquality().equals(other.forecast, _this.forecast)&&(identical(other.overLimit, _this.overLimit) || other.overLimit == _this.overLimit)&&(identical(other.forecastUnderLimit, _this.forecastUnderLimit) || other.forecastUnderLimit == _this.forecastUnderLimit)&&(identical(other.typicalPurchasesLeft, _this.typicalPurchasesLeft) || other.typicalPurchasesLeft == _this.typicalPurchasesLeft)&&(identical(other.reserveUsedUp, _this.reserveUsedUp) || other.reserveUsedUp == _this.reserveUsedUp));
}


@override
int get hashCode {
  final _this = this as BudgetScale;
  return Object.hash(runtimeType,_this.axisMax,_this.limit,const DeepCollectionEquality().hash(_this.budget),const DeepCollectionEquality().hash(_this.forecast),_this.overLimit,_this.forecastUnderLimit,_this.typicalPurchasesLeft,_this.reserveUsedUp);
}

@override
String toString() {
  final _this = this as BudgetScale;
  return 'BudgetScale(axisMax: ${_this.axisMax}, limit: ${_this.limit}, budget: ${_this.budget}, forecast: ${_this.forecast}, overLimit: ${_this.overLimit}, forecastUnderLimit: ${_this.forecastUnderLimit}, typicalPurchasesLeft: ${_this.typicalPurchasesLeft}, reserveUsedUp: ${_this.reserveUsedUp})';
}


}

/// @nodoc
abstract mixin class $BudgetScaleCopyWith<$Res>  {
  factory $BudgetScaleCopyWith(BudgetScale value, $Res Function(BudgetScale) _then) = _$BudgetScaleCopyWithImpl;
@useResult
$Res call({
 double axisMax, double limit, List<ScaleSegment> budget, List<ScaleSegment> forecast, double overLimit, double? forecastUnderLimit, double? typicalPurchasesLeft, bool reserveUsedUp
});




}
/// @nodoc
class _$BudgetScaleCopyWithImpl<$Res>
    implements $BudgetScaleCopyWith<$Res> {
  _$BudgetScaleCopyWithImpl(this._self, this._then);

  final BudgetScale _self;
  final $Res Function(BudgetScale) _then;

/// Create a copy of BudgetScale
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? axisMax = null,Object? limit = null,Object? budget = null,Object? forecast = null,Object? overLimit = null,Object? forecastUnderLimit = freezed,Object? typicalPurchasesLeft = freezed,Object? reserveUsedUp = null,}) {
  return _then(BudgetScale(
axisMax: null == axisMax ? _self.axisMax : axisMax // ignore: cast_nullable_to_non_nullable
as double,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as double,budget: null == budget ? _self.budget : budget // ignore: cast_nullable_to_non_nullable
as List<ScaleSegment>,forecast: null == forecast ? _self.forecast : forecast // ignore: cast_nullable_to_non_nullable
as List<ScaleSegment>,overLimit: null == overLimit ? _self.overLimit : overLimit // ignore: cast_nullable_to_non_nullable
as double,forecastUnderLimit: freezed == forecastUnderLimit ? _self.forecastUnderLimit : forecastUnderLimit // ignore: cast_nullable_to_non_nullable
as double?,typicalPurchasesLeft: freezed == typicalPurchasesLeft ? _self.typicalPurchasesLeft : typicalPurchasesLeft // ignore: cast_nullable_to_non_nullable
as double?,reserveUsedUp: null == reserveUsedUp ? _self.reserveUsedUp : reserveUsedUp // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BudgetScale].
extension BudgetScalePatterns on BudgetScale {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BudgetScale value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BudgetScale() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BudgetScale value)  $default,){
final _that = this;
switch (_that) {
case _BudgetScale():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BudgetScale value)?  $default,){
final _that = this;
switch (_that) {
case _BudgetScale() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double axisMax,  double limit,  List<ScaleSegment> budget,  List<ScaleSegment> forecast,  double overLimit,  double? forecastUnderLimit,  double? typicalPurchasesLeft,  bool reserveUsedUp)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BudgetScale() when $default != null:
return $default(_that.axisMax,_that.limit,_that.budget,_that.forecast,_that.overLimit,_that.forecastUnderLimit,_that.typicalPurchasesLeft,_that.reserveUsedUp);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double axisMax,  double limit,  List<ScaleSegment> budget,  List<ScaleSegment> forecast,  double overLimit,  double? forecastUnderLimit,  double? typicalPurchasesLeft,  bool reserveUsedUp)  $default,) {final _that = this;
switch (_that) {
case _BudgetScale():
return $default(_that.axisMax,_that.limit,_that.budget,_that.forecast,_that.overLimit,_that.forecastUnderLimit,_that.typicalPurchasesLeft,_that.reserveUsedUp);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double axisMax,  double limit,  List<ScaleSegment> budget,  List<ScaleSegment> forecast,  double overLimit,  double? forecastUnderLimit,  double? typicalPurchasesLeft,  bool reserveUsedUp)?  $default,) {final _that = this;
switch (_that) {
case _BudgetScale() when $default != null:
return $default(_that.axisMax,_that.limit,_that.budget,_that.forecast,_that.overLimit,_that.forecastUnderLimit,_that.typicalPurchasesLeft,_that.reserveUsedUp);case _:
  return null;

}
}

}

/// @nodoc


class _BudgetScale extends BudgetScale {
  const _BudgetScale({required this.axisMax, required this.limit, required  List<ScaleSegment> budget,  List<ScaleSegment> forecast = const [], this.overLimit = 0, this.forecastUnderLimit, this.typicalPurchasesLeft, this.reserveUsedUp = false}): _budget = budget,_forecast = forecast,super._();
  

/// The axis runs from zero to this: the largest of the limit, what is
/// spent and the projection.
@override final  double axisMax;
@override final  double limit;
/// The Budget bar's segments, in drawing order.
 final  List<ScaleSegment> _budget;
/// The Budget bar's segments, in drawing order.
@override List<ScaleSegment> get budget {
  if (_budget is EqualUnmodifiableListView) return _budget;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_budget);
}

/// The Forecast bar's segments, in drawing order. Empty when there is no
/// trend, and also when a trend has nothing to draw: nothing spent and
/// nothing projected.
 final  List<ScaleSegment> _forecast;
/// The Forecast bar's segments, in drawing order. Empty when there is no
/// trend, and also when a trend has nothing to draw: nothing spent and
/// nothing projected.
@override@JsonKey() List<ScaleSegment> get forecast {
  if (_forecast is EqualUnmodifiableListView) return _forecast;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_forecast);
}

/// Spent beyond the limit; zero when within it.
@override@JsonKey() final  double overLimit;
/// How far under the limit the projection lands; null when over or no
/// trend.
@override final  double? forecastUnderLimit;
/// Typical purchases the remaining budget affords; null without one.
@override final  double? typicalPurchasesLeft;
/// Basket advice applies and its small-purchase reserve is spent.
@override@JsonKey() final  bool reserveUsedUp;

/// Create a copy of BudgetScale
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BudgetScaleCopyWith<_BudgetScale> get copyWith => __$BudgetScaleCopyWithImpl<_BudgetScale>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BudgetScale&&(identical(other.axisMax, axisMax) || other.axisMax == axisMax)&&(identical(other.limit, limit) || other.limit == limit)&&const DeepCollectionEquality().equals(other.budget, _budget)&&const DeepCollectionEquality().equals(other.forecast, _forecast)&&(identical(other.overLimit, overLimit) || other.overLimit == overLimit)&&(identical(other.forecastUnderLimit, forecastUnderLimit) || other.forecastUnderLimit == forecastUnderLimit)&&(identical(other.typicalPurchasesLeft, typicalPurchasesLeft) || other.typicalPurchasesLeft == typicalPurchasesLeft)&&(identical(other.reserveUsedUp, reserveUsedUp) || other.reserveUsedUp == reserveUsedUp));
}


@override
int get hashCode {
    return Object.hash(runtimeType,axisMax,limit,const DeepCollectionEquality().hash(_budget),const DeepCollectionEquality().hash(_forecast),overLimit,forecastUnderLimit,typicalPurchasesLeft,reserveUsedUp);
}

@override
String toString() {
    return 'BudgetScale(axisMax: $axisMax, limit: $limit, budget: $budget, forecast: $forecast, overLimit: $overLimit, forecastUnderLimit: $forecastUnderLimit, typicalPurchasesLeft: $typicalPurchasesLeft, reserveUsedUp: $reserveUsedUp)';
}


}

/// @nodoc
abstract mixin class _$BudgetScaleCopyWith<$Res> implements $BudgetScaleCopyWith<$Res> {
  factory _$BudgetScaleCopyWith(_BudgetScale value, $Res Function(_BudgetScale) _then) = __$BudgetScaleCopyWithImpl;
@override @useResult
$Res call({
 double axisMax, double limit, List<ScaleSegment> budget, List<ScaleSegment> forecast, double overLimit, double? forecastUnderLimit, double? typicalPurchasesLeft, bool reserveUsedUp
});




}
/// @nodoc
class __$BudgetScaleCopyWithImpl<$Res>
    implements _$BudgetScaleCopyWith<$Res> {
  __$BudgetScaleCopyWithImpl(this._self, this._then);

  final _BudgetScale _self;
  final $Res Function(_BudgetScale) _then;

/// Create a copy of BudgetScale
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? axisMax = null,Object? limit = null,Object? budget = null,Object? forecast = null,Object? overLimit = null,Object? forecastUnderLimit = freezed,Object? typicalPurchasesLeft = freezed,Object? reserveUsedUp = null,}) {
  return _then(_BudgetScale(
axisMax: null == axisMax ? _self.axisMax : axisMax // ignore: cast_nullable_to_non_nullable
as double,limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as double,budget: null == budget ? _self._budget : budget // ignore: cast_nullable_to_non_nullable
as List<ScaleSegment>,forecast: null == forecast ? _self._forecast : forecast // ignore: cast_nullable_to_non_nullable
as List<ScaleSegment>,overLimit: null == overLimit ? _self.overLimit : overLimit // ignore: cast_nullable_to_non_nullable
as double,forecastUnderLimit: freezed == forecastUnderLimit ? _self.forecastUnderLimit : forecastUnderLimit // ignore: cast_nullable_to_non_nullable
as double?,typicalPurchasesLeft: freezed == typicalPurchasesLeft ? _self.typicalPurchasesLeft : typicalPurchasesLeft // ignore: cast_nullable_to_non_nullable
as double?,reserveUsedUp: null == reserveUsedUp ? _self.reserveUsedUp : reserveUsedUp // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
