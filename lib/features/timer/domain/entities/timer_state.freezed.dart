// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'timer_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$TimerState {
  TimerMode get mode => throw _privateConstructorUsedError;
  bool get isRunning => throw _privateConstructorUsedError;

  /// Tempo decorrido (modo stopwatch).
  Duration get elapsed => throw _privateConstructorUsedError;

  /// Duração total configurada (modo countdown).
  Duration get countdownTarget => throw _privateConstructorUsedError;

  /// Tempo restante (modo countdown).
  Duration get remaining => throw _privateConstructorUsedError;

  /// Create a copy of TimerState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $TimerStateCopyWith<TimerState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TimerStateCopyWith<$Res> {
  factory $TimerStateCopyWith(
    TimerState value,
    $Res Function(TimerState) then,
  ) = _$TimerStateCopyWithImpl<$Res, TimerState>;
  @useResult
  $Res call({
    TimerMode mode,
    bool isRunning,
    Duration elapsed,
    Duration countdownTarget,
    Duration remaining,
  });
}

/// @nodoc
class _$TimerStateCopyWithImpl<$Res, $Val extends TimerState>
    implements $TimerStateCopyWith<$Res> {
  _$TimerStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of TimerState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? mode = null,
    Object? isRunning = null,
    Object? elapsed = null,
    Object? countdownTarget = null,
    Object? remaining = null,
  }) {
    return _then(
      _value.copyWith(
            mode:
                null == mode
                    ? _value.mode
                    : mode // ignore: cast_nullable_to_non_nullable
                        as TimerMode,
            isRunning:
                null == isRunning
                    ? _value.isRunning
                    : isRunning // ignore: cast_nullable_to_non_nullable
                        as bool,
            elapsed:
                null == elapsed
                    ? _value.elapsed
                    : elapsed // ignore: cast_nullable_to_non_nullable
                        as Duration,
            countdownTarget:
                null == countdownTarget
                    ? _value.countdownTarget
                    : countdownTarget // ignore: cast_nullable_to_non_nullable
                        as Duration,
            remaining:
                null == remaining
                    ? _value.remaining
                    : remaining // ignore: cast_nullable_to_non_nullable
                        as Duration,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$TimerStateImplCopyWith<$Res>
    implements $TimerStateCopyWith<$Res> {
  factory _$$TimerStateImplCopyWith(
    _$TimerStateImpl value,
    $Res Function(_$TimerStateImpl) then,
  ) = __$$TimerStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    TimerMode mode,
    bool isRunning,
    Duration elapsed,
    Duration countdownTarget,
    Duration remaining,
  });
}

/// @nodoc
class __$$TimerStateImplCopyWithImpl<$Res>
    extends _$TimerStateCopyWithImpl<$Res, _$TimerStateImpl>
    implements _$$TimerStateImplCopyWith<$Res> {
  __$$TimerStateImplCopyWithImpl(
    _$TimerStateImpl _value,
    $Res Function(_$TimerStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of TimerState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? mode = null,
    Object? isRunning = null,
    Object? elapsed = null,
    Object? countdownTarget = null,
    Object? remaining = null,
  }) {
    return _then(
      _$TimerStateImpl(
        mode:
            null == mode
                ? _value.mode
                : mode // ignore: cast_nullable_to_non_nullable
                    as TimerMode,
        isRunning:
            null == isRunning
                ? _value.isRunning
                : isRunning // ignore: cast_nullable_to_non_nullable
                    as bool,
        elapsed:
            null == elapsed
                ? _value.elapsed
                : elapsed // ignore: cast_nullable_to_non_nullable
                    as Duration,
        countdownTarget:
            null == countdownTarget
                ? _value.countdownTarget
                : countdownTarget // ignore: cast_nullable_to_non_nullable
                    as Duration,
        remaining:
            null == remaining
                ? _value.remaining
                : remaining // ignore: cast_nullable_to_non_nullable
                    as Duration,
      ),
    );
  }
}

/// @nodoc

class _$TimerStateImpl extends _TimerState {
  const _$TimerStateImpl({
    this.mode = TimerMode.indefinite,
    this.isRunning = false,
    this.elapsed = Duration.zero,
    this.countdownTarget = Duration.zero,
    this.remaining = Duration.zero,
  }) : super._();

  @override
  @JsonKey()
  final TimerMode mode;
  @override
  @JsonKey()
  final bool isRunning;

  /// Tempo decorrido (modo stopwatch).
  @override
  @JsonKey()
  final Duration elapsed;

  /// Duração total configurada (modo countdown).
  @override
  @JsonKey()
  final Duration countdownTarget;

  /// Tempo restante (modo countdown).
  @override
  @JsonKey()
  final Duration remaining;

  @override
  String toString() {
    return 'TimerState(mode: $mode, isRunning: $isRunning, elapsed: $elapsed, countdownTarget: $countdownTarget, remaining: $remaining)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TimerStateImpl &&
            (identical(other.mode, mode) || other.mode == mode) &&
            (identical(other.isRunning, isRunning) ||
                other.isRunning == isRunning) &&
            (identical(other.elapsed, elapsed) || other.elapsed == elapsed) &&
            (identical(other.countdownTarget, countdownTarget) ||
                other.countdownTarget == countdownTarget) &&
            (identical(other.remaining, remaining) ||
                other.remaining == remaining));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    mode,
    isRunning,
    elapsed,
    countdownTarget,
    remaining,
  );

  /// Create a copy of TimerState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$TimerStateImplCopyWith<_$TimerStateImpl> get copyWith =>
      __$$TimerStateImplCopyWithImpl<_$TimerStateImpl>(this, _$identity);
}

abstract class _TimerState extends TimerState {
  const factory _TimerState({
    final TimerMode mode,
    final bool isRunning,
    final Duration elapsed,
    final Duration countdownTarget,
    final Duration remaining,
  }) = _$TimerStateImpl;
  const _TimerState._() : super._();

  @override
  TimerMode get mode;
  @override
  bool get isRunning;

  /// Tempo decorrido (modo stopwatch).
  @override
  Duration get elapsed;

  /// Duração total configurada (modo countdown).
  @override
  Duration get countdownTarget;

  /// Tempo restante (modo countdown).
  @override
  Duration get remaining;

  /// Create a copy of TimerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$TimerStateImplCopyWith<_$TimerStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
