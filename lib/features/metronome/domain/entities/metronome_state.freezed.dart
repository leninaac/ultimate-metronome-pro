// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'metronome_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$MetronomeState {
  double get bpm => throw _privateConstructorUsedError;
  bool get isRunning => throw _privateConstructorUsedError;
  bool get isPaused => throw _privateConstructorUsedError;
  int get numerator => throw _privateConstructorUsedError;
  int get denominator => throw _privateConstructorUsedError;
  int get subdivision => throw _privateConstructorUsedError;

  /// Posição da batida atual (-1 = parado).
  int get currentBeat => throw _privateConstructorUsedError;

  /// Configuração de incremento automático de BPM por compasso.
  bool get enableBpmChange => throw _privateConstructorUsedError;
  int get measuresToChange => throw _privateConstructorUsedError;
  double get bpmChangeValue => throw _privateConstructorUsedError;
  int get currentMeasureCount => throw _privateConstructorUsedError;

  /// Paths dos assets de áudio selecionados.
  String get selectedTick1 => throw _privateConstructorUsedError;
  String get selectedTick2 => throw _privateConstructorUsedError;

  /// Create a copy of MetronomeState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $MetronomeStateCopyWith<MetronomeState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $MetronomeStateCopyWith<$Res> {
  factory $MetronomeStateCopyWith(
    MetronomeState value,
    $Res Function(MetronomeState) then,
  ) = _$MetronomeStateCopyWithImpl<$Res, MetronomeState>;
  @useResult
  $Res call({
    double bpm,
    bool isRunning,
    bool isPaused,
    int numerator,
    int denominator,
    int subdivision,
    int currentBeat,
    bool enableBpmChange,
    int measuresToChange,
    double bpmChangeValue,
    int currentMeasureCount,
    String selectedTick1,
    String selectedTick2,
  });
}

/// @nodoc
class _$MetronomeStateCopyWithImpl<$Res, $Val extends MetronomeState>
    implements $MetronomeStateCopyWith<$Res> {
  _$MetronomeStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of MetronomeState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? bpm = null,
    Object? isRunning = null,
    Object? isPaused = null,
    Object? numerator = null,
    Object? denominator = null,
    Object? subdivision = null,
    Object? currentBeat = null,
    Object? enableBpmChange = null,
    Object? measuresToChange = null,
    Object? bpmChangeValue = null,
    Object? currentMeasureCount = null,
    Object? selectedTick1 = null,
    Object? selectedTick2 = null,
  }) {
    return _then(
      _value.copyWith(
            bpm:
                null == bpm
                    ? _value.bpm
                    : bpm // ignore: cast_nullable_to_non_nullable
                        as double,
            isRunning:
                null == isRunning
                    ? _value.isRunning
                    : isRunning // ignore: cast_nullable_to_non_nullable
                        as bool,
            isPaused:
                null == isPaused
                    ? _value.isPaused
                    : isPaused // ignore: cast_nullable_to_non_nullable
                        as bool,
            numerator:
                null == numerator
                    ? _value.numerator
                    : numerator // ignore: cast_nullable_to_non_nullable
                        as int,
            denominator:
                null == denominator
                    ? _value.denominator
                    : denominator // ignore: cast_nullable_to_non_nullable
                        as int,
            subdivision:
                null == subdivision
                    ? _value.subdivision
                    : subdivision // ignore: cast_nullable_to_non_nullable
                        as int,
            currentBeat:
                null == currentBeat
                    ? _value.currentBeat
                    : currentBeat // ignore: cast_nullable_to_non_nullable
                        as int,
            enableBpmChange:
                null == enableBpmChange
                    ? _value.enableBpmChange
                    : enableBpmChange // ignore: cast_nullable_to_non_nullable
                        as bool,
            measuresToChange:
                null == measuresToChange
                    ? _value.measuresToChange
                    : measuresToChange // ignore: cast_nullable_to_non_nullable
                        as int,
            bpmChangeValue:
                null == bpmChangeValue
                    ? _value.bpmChangeValue
                    : bpmChangeValue // ignore: cast_nullable_to_non_nullable
                        as double,
            currentMeasureCount:
                null == currentMeasureCount
                    ? _value.currentMeasureCount
                    : currentMeasureCount // ignore: cast_nullable_to_non_nullable
                        as int,
            selectedTick1:
                null == selectedTick1
                    ? _value.selectedTick1
                    : selectedTick1 // ignore: cast_nullable_to_non_nullable
                        as String,
            selectedTick2:
                null == selectedTick2
                    ? _value.selectedTick2
                    : selectedTick2 // ignore: cast_nullable_to_non_nullable
                        as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$MetronomeStateImplCopyWith<$Res>
    implements $MetronomeStateCopyWith<$Res> {
  factory _$$MetronomeStateImplCopyWith(
    _$MetronomeStateImpl value,
    $Res Function(_$MetronomeStateImpl) then,
  ) = __$$MetronomeStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    double bpm,
    bool isRunning,
    bool isPaused,
    int numerator,
    int denominator,
    int subdivision,
    int currentBeat,
    bool enableBpmChange,
    int measuresToChange,
    double bpmChangeValue,
    int currentMeasureCount,
    String selectedTick1,
    String selectedTick2,
  });
}

/// @nodoc
class __$$MetronomeStateImplCopyWithImpl<$Res>
    extends _$MetronomeStateCopyWithImpl<$Res, _$MetronomeStateImpl>
    implements _$$MetronomeStateImplCopyWith<$Res> {
  __$$MetronomeStateImplCopyWithImpl(
    _$MetronomeStateImpl _value,
    $Res Function(_$MetronomeStateImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of MetronomeState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? bpm = null,
    Object? isRunning = null,
    Object? isPaused = null,
    Object? numerator = null,
    Object? denominator = null,
    Object? subdivision = null,
    Object? currentBeat = null,
    Object? enableBpmChange = null,
    Object? measuresToChange = null,
    Object? bpmChangeValue = null,
    Object? currentMeasureCount = null,
    Object? selectedTick1 = null,
    Object? selectedTick2 = null,
  }) {
    return _then(
      _$MetronomeStateImpl(
        bpm:
            null == bpm
                ? _value.bpm
                : bpm // ignore: cast_nullable_to_non_nullable
                    as double,
        isRunning:
            null == isRunning
                ? _value.isRunning
                : isRunning // ignore: cast_nullable_to_non_nullable
                    as bool,
        isPaused:
            null == isPaused
                ? _value.isPaused
                : isPaused // ignore: cast_nullable_to_non_nullable
                    as bool,
        numerator:
            null == numerator
                ? _value.numerator
                : numerator // ignore: cast_nullable_to_non_nullable
                    as int,
        denominator:
            null == denominator
                ? _value.denominator
                : denominator // ignore: cast_nullable_to_non_nullable
                    as int,
        subdivision:
            null == subdivision
                ? _value.subdivision
                : subdivision // ignore: cast_nullable_to_non_nullable
                    as int,
        currentBeat:
            null == currentBeat
                ? _value.currentBeat
                : currentBeat // ignore: cast_nullable_to_non_nullable
                    as int,
        enableBpmChange:
            null == enableBpmChange
                ? _value.enableBpmChange
                : enableBpmChange // ignore: cast_nullable_to_non_nullable
                    as bool,
        measuresToChange:
            null == measuresToChange
                ? _value.measuresToChange
                : measuresToChange // ignore: cast_nullable_to_non_nullable
                    as int,
        bpmChangeValue:
            null == bpmChangeValue
                ? _value.bpmChangeValue
                : bpmChangeValue // ignore: cast_nullable_to_non_nullable
                    as double,
        currentMeasureCount:
            null == currentMeasureCount
                ? _value.currentMeasureCount
                : currentMeasureCount // ignore: cast_nullable_to_non_nullable
                    as int,
        selectedTick1:
            null == selectedTick1
                ? _value.selectedTick1
                : selectedTick1 // ignore: cast_nullable_to_non_nullable
                    as String,
        selectedTick2:
            null == selectedTick2
                ? _value.selectedTick2
                : selectedTick2 // ignore: cast_nullable_to_non_nullable
                    as String,
      ),
    );
  }
}

/// @nodoc

class _$MetronomeStateImpl extends _MetronomeState {
  const _$MetronomeStateImpl({
    this.bpm = 120.0,
    this.isRunning = false,
    this.isPaused = false,
    this.numerator = 4,
    this.denominator = 4,
    this.subdivision = 1,
    this.currentBeat = -1,
    this.enableBpmChange = false,
    this.measuresToChange = 4,
    this.bpmChangeValue = 5.0,
    this.currentMeasureCount = 0,
    this.selectedTick1 = AppAudios.tick1Audio,
    this.selectedTick2 = AppAudios.tick2Audio,
  }) : super._();

  @override
  @JsonKey()
  final double bpm;
  @override
  @JsonKey()
  final bool isRunning;
  @override
  @JsonKey()
  final bool isPaused;
  @override
  @JsonKey()
  final int numerator;
  @override
  @JsonKey()
  final int denominator;
  @override
  @JsonKey()
  final int subdivision;

  /// Posição da batida atual (-1 = parado).
  @override
  @JsonKey()
  final int currentBeat;

  /// Configuração de incremento automático de BPM por compasso.
  @override
  @JsonKey()
  final bool enableBpmChange;
  @override
  @JsonKey()
  final int measuresToChange;
  @override
  @JsonKey()
  final double bpmChangeValue;
  @override
  @JsonKey()
  final int currentMeasureCount;

  /// Paths dos assets de áudio selecionados.
  @override
  @JsonKey()
  final String selectedTick1;
  @override
  @JsonKey()
  final String selectedTick2;

  @override
  String toString() {
    return 'MetronomeState(bpm: $bpm, isRunning: $isRunning, isPaused: $isPaused, numerator: $numerator, denominator: $denominator, subdivision: $subdivision, currentBeat: $currentBeat, enableBpmChange: $enableBpmChange, measuresToChange: $measuresToChange, bpmChangeValue: $bpmChangeValue, currentMeasureCount: $currentMeasureCount, selectedTick1: $selectedTick1, selectedTick2: $selectedTick2)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MetronomeStateImpl &&
            (identical(other.bpm, bpm) || other.bpm == bpm) &&
            (identical(other.isRunning, isRunning) ||
                other.isRunning == isRunning) &&
            (identical(other.isPaused, isPaused) ||
                other.isPaused == isPaused) &&
            (identical(other.numerator, numerator) ||
                other.numerator == numerator) &&
            (identical(other.denominator, denominator) ||
                other.denominator == denominator) &&
            (identical(other.subdivision, subdivision) ||
                other.subdivision == subdivision) &&
            (identical(other.currentBeat, currentBeat) ||
                other.currentBeat == currentBeat) &&
            (identical(other.enableBpmChange, enableBpmChange) ||
                other.enableBpmChange == enableBpmChange) &&
            (identical(other.measuresToChange, measuresToChange) ||
                other.measuresToChange == measuresToChange) &&
            (identical(other.bpmChangeValue, bpmChangeValue) ||
                other.bpmChangeValue == bpmChangeValue) &&
            (identical(other.currentMeasureCount, currentMeasureCount) ||
                other.currentMeasureCount == currentMeasureCount) &&
            (identical(other.selectedTick1, selectedTick1) ||
                other.selectedTick1 == selectedTick1) &&
            (identical(other.selectedTick2, selectedTick2) ||
                other.selectedTick2 == selectedTick2));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    bpm,
    isRunning,
    isPaused,
    numerator,
    denominator,
    subdivision,
    currentBeat,
    enableBpmChange,
    measuresToChange,
    bpmChangeValue,
    currentMeasureCount,
    selectedTick1,
    selectedTick2,
  );

  /// Create a copy of MetronomeState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$MetronomeStateImplCopyWith<_$MetronomeStateImpl> get copyWith =>
      __$$MetronomeStateImplCopyWithImpl<_$MetronomeStateImpl>(
        this,
        _$identity,
      );
}

abstract class _MetronomeState extends MetronomeState {
  const factory _MetronomeState({
    final double bpm,
    final bool isRunning,
    final bool isPaused,
    final int numerator,
    final int denominator,
    final int subdivision,
    final int currentBeat,
    final bool enableBpmChange,
    final int measuresToChange,
    final double bpmChangeValue,
    final int currentMeasureCount,
    final String selectedTick1,
    final String selectedTick2,
  }) = _$MetronomeStateImpl;
  const _MetronomeState._() : super._();

  @override
  double get bpm;
  @override
  bool get isRunning;
  @override
  bool get isPaused;
  @override
  int get numerator;
  @override
  int get denominator;
  @override
  int get subdivision;

  /// Posição da batida atual (-1 = parado).
  @override
  int get currentBeat;

  /// Configuração de incremento automático de BPM por compasso.
  @override
  bool get enableBpmChange;
  @override
  int get measuresToChange;
  @override
  double get bpmChangeValue;
  @override
  int get currentMeasureCount;

  /// Paths dos assets de áudio selecionados.
  @override
  String get selectedTick1;
  @override
  String get selectedTick2;

  /// Create a copy of MetronomeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$MetronomeStateImplCopyWith<_$MetronomeStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
