// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $WorkoutSessionsTable extends WorkoutSessions
    with TableInfo<$WorkoutSessionsTable, WorkoutSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutTypeMeta = const VerificationMeta(
    'workoutType',
  );
  @override
  late final GeneratedColumn<String> workoutType = GeneratedColumn<String>(
    'workout_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endedAtMeta = const VerificationMeta(
    'endedAt',
  );
  @override
  late final GeneratedColumn<DateTime> endedAt = GeneratedColumn<DateTime>(
    'ended_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _distanceKmMeta = const VerificationMeta(
    'distanceKm',
  );
  @override
  late final GeneratedColumn<double> distanceKm = GeneratedColumn<double>(
    'distance_km',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _caloriesMeta = const VerificationMeta(
    'calories',
  );
  @override
  late final GeneratedColumn<double> calories = GeneratedColumn<double>(
    'calories',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uid,
    workoutType,
    startedAt,
    endedAt,
    durationSeconds,
    distanceKm,
    calories,
    status,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('workout_type')) {
      context.handle(
        _workoutTypeMeta,
        workoutType.isAcceptableOrUnknown(
          data['workout_type']!,
          _workoutTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_workoutTypeMeta);
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('ended_at')) {
      context.handle(
        _endedAtMeta,
        endedAt.isAcceptableOrUnknown(data['ended_at']!, _endedAtMeta),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('distance_km')) {
      context.handle(
        _distanceKmMeta,
        distanceKm.isAcceptableOrUnknown(data['distance_km']!, _distanceKmMeta),
      );
    }
    if (data.containsKey('calories')) {
      context.handle(
        _caloriesMeta,
        calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WorkoutSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      workoutType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_type'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      endedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ended_at'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      )!,
      distanceKm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_km'],
      )!,
      calories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
    );
  }

  @override
  $WorkoutSessionsTable createAlias(String alias) {
    return $WorkoutSessionsTable(attachedDatabase, alias);
  }
}

class WorkoutSession extends DataClass implements Insertable<WorkoutSession> {
  final String id;
  final String uid;
  final String workoutType;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int durationSeconds;
  final double distanceKm;
  final double calories;
  final String status;
  const WorkoutSession({
    required this.id,
    required this.uid,
    required this.workoutType,
    required this.startedAt,
    this.endedAt,
    required this.durationSeconds,
    required this.distanceKm,
    required this.calories,
    required this.status,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['uid'] = Variable<String>(uid);
    map['workout_type'] = Variable<String>(workoutType);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || endedAt != null) {
      map['ended_at'] = Variable<DateTime>(endedAt);
    }
    map['duration_seconds'] = Variable<int>(durationSeconds);
    map['distance_km'] = Variable<double>(distanceKm);
    map['calories'] = Variable<double>(calories);
    map['status'] = Variable<String>(status);
    return map;
  }

  WorkoutSessionsCompanion toCompanion(bool nullToAbsent) {
    return WorkoutSessionsCompanion(
      id: Value(id),
      uid: Value(uid),
      workoutType: Value(workoutType),
      startedAt: Value(startedAt),
      endedAt: endedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(endedAt),
      durationSeconds: Value(durationSeconds),
      distanceKm: Value(distanceKm),
      calories: Value(calories),
      status: Value(status),
    );
  }

  factory WorkoutSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutSession(
      id: serializer.fromJson<String>(json['id']),
      uid: serializer.fromJson<String>(json['uid']),
      workoutType: serializer.fromJson<String>(json['workoutType']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      endedAt: serializer.fromJson<DateTime?>(json['endedAt']),
      durationSeconds: serializer.fromJson<int>(json['durationSeconds']),
      distanceKm: serializer.fromJson<double>(json['distanceKm']),
      calories: serializer.fromJson<double>(json['calories']),
      status: serializer.fromJson<String>(json['status']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'uid': serializer.toJson<String>(uid),
      'workoutType': serializer.toJson<String>(workoutType),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'endedAt': serializer.toJson<DateTime?>(endedAt),
      'durationSeconds': serializer.toJson<int>(durationSeconds),
      'distanceKm': serializer.toJson<double>(distanceKm),
      'calories': serializer.toJson<double>(calories),
      'status': serializer.toJson<String>(status),
    };
  }

  WorkoutSession copyWith({
    String? id,
    String? uid,
    String? workoutType,
    DateTime? startedAt,
    Value<DateTime?> endedAt = const Value.absent(),
    int? durationSeconds,
    double? distanceKm,
    double? calories,
    String? status,
  }) => WorkoutSession(
    id: id ?? this.id,
    uid: uid ?? this.uid,
    workoutType: workoutType ?? this.workoutType,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt.present ? endedAt.value : this.endedAt,
    durationSeconds: durationSeconds ?? this.durationSeconds,
    distanceKm: distanceKm ?? this.distanceKm,
    calories: calories ?? this.calories,
    status: status ?? this.status,
  );
  WorkoutSession copyWithCompanion(WorkoutSessionsCompanion data) {
    return WorkoutSession(
      id: data.id.present ? data.id.value : this.id,
      uid: data.uid.present ? data.uid.value : this.uid,
      workoutType: data.workoutType.present
          ? data.workoutType.value
          : this.workoutType,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      endedAt: data.endedAt.present ? data.endedAt.value : this.endedAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      distanceKm: data.distanceKm.present
          ? data.distanceKm.value
          : this.distanceKm,
      calories: data.calories.present ? data.calories.value : this.calories,
      status: data.status.present ? data.status.value : this.status,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSession(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('workoutType: $workoutType, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('calories: $calories, ')
          ..write('status: $status')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    uid,
    workoutType,
    startedAt,
    endedAt,
    durationSeconds,
    distanceKm,
    calories,
    status,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutSession &&
          other.id == this.id &&
          other.uid == this.uid &&
          other.workoutType == this.workoutType &&
          other.startedAt == this.startedAt &&
          other.endedAt == this.endedAt &&
          other.durationSeconds == this.durationSeconds &&
          other.distanceKm == this.distanceKm &&
          other.calories == this.calories &&
          other.status == this.status);
}

class WorkoutSessionsCompanion extends UpdateCompanion<WorkoutSession> {
  final Value<String> id;
  final Value<String> uid;
  final Value<String> workoutType;
  final Value<DateTime> startedAt;
  final Value<DateTime?> endedAt;
  final Value<int> durationSeconds;
  final Value<double> distanceKm;
  final Value<double> calories;
  final Value<String> status;
  final Value<int> rowid;
  const WorkoutSessionsCompanion({
    this.id = const Value.absent(),
    this.uid = const Value.absent(),
    this.workoutType = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.endedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.calories = const Value.absent(),
    this.status = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutSessionsCompanion.insert({
    required String id,
    required String uid,
    required String workoutType,
    required DateTime startedAt,
    this.endedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.distanceKm = const Value.absent(),
    this.calories = const Value.absent(),
    required String status,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       uid = Value(uid),
       workoutType = Value(workoutType),
       startedAt = Value(startedAt),
       status = Value(status);
  static Insertable<WorkoutSession> custom({
    Expression<String>? id,
    Expression<String>? uid,
    Expression<String>? workoutType,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? endedAt,
    Expression<int>? durationSeconds,
    Expression<double>? distanceKm,
    Expression<double>? calories,
    Expression<String>? status,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uid != null) 'uid': uid,
      if (workoutType != null) 'workout_type': workoutType,
      if (startedAt != null) 'started_at': startedAt,
      if (endedAt != null) 'ended_at': endedAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (distanceKm != null) 'distance_km': distanceKm,
      if (calories != null) 'calories': calories,
      if (status != null) 'status': status,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutSessionsCompanion copyWith({
    Value<String>? id,
    Value<String>? uid,
    Value<String>? workoutType,
    Value<DateTime>? startedAt,
    Value<DateTime?>? endedAt,
    Value<int>? durationSeconds,
    Value<double>? distanceKm,
    Value<double>? calories,
    Value<String>? status,
    Value<int>? rowid,
  }) {
    return WorkoutSessionsCompanion(
      id: id ?? this.id,
      uid: uid ?? this.uid,
      workoutType: workoutType ?? this.workoutType,
      startedAt: startedAt ?? this.startedAt,
      endedAt: endedAt ?? this.endedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      distanceKm: distanceKm ?? this.distanceKm,
      calories: calories ?? this.calories,
      status: status ?? this.status,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (workoutType.present) {
      map['workout_type'] = Variable<String>(workoutType.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (endedAt.present) {
      map['ended_at'] = Variable<DateTime>(endedAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (distanceKm.present) {
      map['distance_km'] = Variable<double>(distanceKm.value);
    }
    if (calories.present) {
      map['calories'] = Variable<double>(calories.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutSessionsCompanion(')
          ..write('id: $id, ')
          ..write('uid: $uid, ')
          ..write('workoutType: $workoutType, ')
          ..write('startedAt: $startedAt, ')
          ..write('endedAt: $endedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('distanceKm: $distanceKm, ')
          ..write('calories: $calories, ')
          ..write('status: $status, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WorkoutProgressTable extends WorkoutProgress
    with TableInfo<$WorkoutProgressTable, WorkoutProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WorkoutProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<String> sessionId = GeneratedColumn<String>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uidMeta = const VerificationMeta('uid');
  @override
  late final GeneratedColumn<String> uid = GeneratedColumn<String>(
    'uid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIndexMeta = const VerificationMeta(
    'exerciseIndex',
  );
  @override
  late final GeneratedColumn<int> exerciseIndex = GeneratedColumn<int>(
    'exercise_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _completedSetsJsonMeta = const VerificationMeta(
    'completedSetsJson',
  );
  @override
  late final GeneratedColumn<String> completedSetsJson =
      GeneratedColumn<String>(
        'completed_sets_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _completedExercisesJsonMeta =
      const VerificationMeta('completedExercisesJson');
  @override
  late final GeneratedColumn<String> completedExercisesJson =
      GeneratedColumn<String>(
        'completed_exercises_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    sessionId,
    uid,
    exerciseIndex,
    completedSetsJson,
    completedExercisesJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'workout_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<WorkoutProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('uid')) {
      context.handle(
        _uidMeta,
        uid.isAcceptableOrUnknown(data['uid']!, _uidMeta),
      );
    } else if (isInserting) {
      context.missing(_uidMeta);
    }
    if (data.containsKey('exercise_index')) {
      context.handle(
        _exerciseIndexMeta,
        exerciseIndex.isAcceptableOrUnknown(
          data['exercise_index']!,
          _exerciseIndexMeta,
        ),
      );
    }
    if (data.containsKey('completed_sets_json')) {
      context.handle(
        _completedSetsJsonMeta,
        completedSetsJson.isAcceptableOrUnknown(
          data['completed_sets_json']!,
          _completedSetsJsonMeta,
        ),
      );
    }
    if (data.containsKey('completed_exercises_json')) {
      context.handle(
        _completedExercisesJsonMeta,
        completedExercisesJson.isAcceptableOrUnknown(
          data['completed_exercises_json']!,
          _completedExercisesJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uid, sessionId};
  @override
  WorkoutProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WorkoutProgressData(
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}session_id'],
      )!,
      uid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uid'],
      )!,
      exerciseIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exercise_index'],
      )!,
      completedSetsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_sets_json'],
      )!,
      completedExercisesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}completed_exercises_json'],
      )!,
    );
  }

  @override
  $WorkoutProgressTable createAlias(String alias) {
    return $WorkoutProgressTable(attachedDatabase, alias);
  }
}

class WorkoutProgressData extends DataClass
    implements Insertable<WorkoutProgressData> {
  final String sessionId;
  final String uid;
  final int exerciseIndex;
  final String completedSetsJson;
  final String completedExercisesJson;
  const WorkoutProgressData({
    required this.sessionId,
    required this.uid,
    required this.exerciseIndex,
    required this.completedSetsJson,
    required this.completedExercisesJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['session_id'] = Variable<String>(sessionId);
    map['uid'] = Variable<String>(uid);
    map['exercise_index'] = Variable<int>(exerciseIndex);
    map['completed_sets_json'] = Variable<String>(completedSetsJson);
    map['completed_exercises_json'] = Variable<String>(completedExercisesJson);
    return map;
  }

  WorkoutProgressCompanion toCompanion(bool nullToAbsent) {
    return WorkoutProgressCompanion(
      sessionId: Value(sessionId),
      uid: Value(uid),
      exerciseIndex: Value(exerciseIndex),
      completedSetsJson: Value(completedSetsJson),
      completedExercisesJson: Value(completedExercisesJson),
    );
  }

  factory WorkoutProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WorkoutProgressData(
      sessionId: serializer.fromJson<String>(json['sessionId']),
      uid: serializer.fromJson<String>(json['uid']),
      exerciseIndex: serializer.fromJson<int>(json['exerciseIndex']),
      completedSetsJson: serializer.fromJson<String>(json['completedSetsJson']),
      completedExercisesJson: serializer.fromJson<String>(
        json['completedExercisesJson'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sessionId': serializer.toJson<String>(sessionId),
      'uid': serializer.toJson<String>(uid),
      'exerciseIndex': serializer.toJson<int>(exerciseIndex),
      'completedSetsJson': serializer.toJson<String>(completedSetsJson),
      'completedExercisesJson': serializer.toJson<String>(
        completedExercisesJson,
      ),
    };
  }

  WorkoutProgressData copyWith({
    String? sessionId,
    String? uid,
    int? exerciseIndex,
    String? completedSetsJson,
    String? completedExercisesJson,
  }) => WorkoutProgressData(
    sessionId: sessionId ?? this.sessionId,
    uid: uid ?? this.uid,
    exerciseIndex: exerciseIndex ?? this.exerciseIndex,
    completedSetsJson: completedSetsJson ?? this.completedSetsJson,
    completedExercisesJson:
        completedExercisesJson ?? this.completedExercisesJson,
  );
  WorkoutProgressData copyWithCompanion(WorkoutProgressCompanion data) {
    return WorkoutProgressData(
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      uid: data.uid.present ? data.uid.value : this.uid,
      exerciseIndex: data.exerciseIndex.present
          ? data.exerciseIndex.value
          : this.exerciseIndex,
      completedSetsJson: data.completedSetsJson.present
          ? data.completedSetsJson.value
          : this.completedSetsJson,
      completedExercisesJson: data.completedExercisesJson.present
          ? data.completedExercisesJson.value
          : this.completedExercisesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutProgressData(')
          ..write('sessionId: $sessionId, ')
          ..write('uid: $uid, ')
          ..write('exerciseIndex: $exerciseIndex, ')
          ..write('completedSetsJson: $completedSetsJson, ')
          ..write('completedExercisesJson: $completedExercisesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    sessionId,
    uid,
    exerciseIndex,
    completedSetsJson,
    completedExercisesJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WorkoutProgressData &&
          other.sessionId == this.sessionId &&
          other.uid == this.uid &&
          other.exerciseIndex == this.exerciseIndex &&
          other.completedSetsJson == this.completedSetsJson &&
          other.completedExercisesJson == this.completedExercisesJson);
}

class WorkoutProgressCompanion extends UpdateCompanion<WorkoutProgressData> {
  final Value<String> sessionId;
  final Value<String> uid;
  final Value<int> exerciseIndex;
  final Value<String> completedSetsJson;
  final Value<String> completedExercisesJson;
  final Value<int> rowid;
  const WorkoutProgressCompanion({
    this.sessionId = const Value.absent(),
    this.uid = const Value.absent(),
    this.exerciseIndex = const Value.absent(),
    this.completedSetsJson = const Value.absent(),
    this.completedExercisesJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WorkoutProgressCompanion.insert({
    required String sessionId,
    required String uid,
    this.exerciseIndex = const Value.absent(),
    this.completedSetsJson = const Value.absent(),
    this.completedExercisesJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sessionId = Value(sessionId),
       uid = Value(uid);
  static Insertable<WorkoutProgressData> custom({
    Expression<String>? sessionId,
    Expression<String>? uid,
    Expression<int>? exerciseIndex,
    Expression<String>? completedSetsJson,
    Expression<String>? completedExercisesJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sessionId != null) 'session_id': sessionId,
      if (uid != null) 'uid': uid,
      if (exerciseIndex != null) 'exercise_index': exerciseIndex,
      if (completedSetsJson != null) 'completed_sets_json': completedSetsJson,
      if (completedExercisesJson != null)
        'completed_exercises_json': completedExercisesJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WorkoutProgressCompanion copyWith({
    Value<String>? sessionId,
    Value<String>? uid,
    Value<int>? exerciseIndex,
    Value<String>? completedSetsJson,
    Value<String>? completedExercisesJson,
    Value<int>? rowid,
  }) {
    return WorkoutProgressCompanion(
      sessionId: sessionId ?? this.sessionId,
      uid: uid ?? this.uid,
      exerciseIndex: exerciseIndex ?? this.exerciseIndex,
      completedSetsJson: completedSetsJson ?? this.completedSetsJson,
      completedExercisesJson:
          completedExercisesJson ?? this.completedExercisesJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sessionId.present) {
      map['session_id'] = Variable<String>(sessionId.value);
    }
    if (uid.present) {
      map['uid'] = Variable<String>(uid.value);
    }
    if (exerciseIndex.present) {
      map['exercise_index'] = Variable<int>(exerciseIndex.value);
    }
    if (completedSetsJson.present) {
      map['completed_sets_json'] = Variable<String>(completedSetsJson.value);
    }
    if (completedExercisesJson.present) {
      map['completed_exercises_json'] = Variable<String>(
        completedExercisesJson.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WorkoutProgressCompanion(')
          ..write('sessionId: $sessionId, ')
          ..write('uid: $uid, ')
          ..write('exerciseIndex: $exerciseIndex, ')
          ..write('completedSetsJson: $completedSetsJson, ')
          ..write('completedExercisesJson: $completedExercisesJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WorkoutSessionsTable workoutSessions = $WorkoutSessionsTable(
    this,
  );
  late final $WorkoutProgressTable workoutProgress = $WorkoutProgressTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    workoutSessions,
    workoutProgress,
  ];
}

typedef $$WorkoutSessionsTableCreateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      required String id,
      required String uid,
      required String workoutType,
      required DateTime startedAt,
      Value<DateTime?> endedAt,
      Value<int> durationSeconds,
      Value<double> distanceKm,
      Value<double> calories,
      required String status,
      Value<int> rowid,
    });
typedef $$WorkoutSessionsTableUpdateCompanionBuilder =
    WorkoutSessionsCompanion Function({
      Value<String> id,
      Value<String> uid,
      Value<String> workoutType,
      Value<DateTime> startedAt,
      Value<DateTime?> endedAt,
      Value<int> durationSeconds,
      Value<double> distanceKm,
      Value<double> calories,
      Value<String> status,
      Value<int> rowid,
    });

class $$WorkoutSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkoutSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endedAt => $composableBuilder(
    column: $table.endedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutSessionsTable> {
  $$WorkoutSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<String> get workoutType => $composableBuilder(
    column: $table.workoutType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get endedAt =>
      $composableBuilder(column: $table.endedAt, builder: (column) => column);

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceKm => $composableBuilder(
    column: $table.distanceKm,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);
}

class $$WorkoutSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutSessionsTable,
          WorkoutSession,
          $$WorkoutSessionsTableFilterComposer,
          $$WorkoutSessionsTableOrderingComposer,
          $$WorkoutSessionsTableAnnotationComposer,
          $$WorkoutSessionsTableCreateCompanionBuilder,
          $$WorkoutSessionsTableUpdateCompanionBuilder,
          (
            WorkoutSession,
            BaseReferences<
              _$AppDatabase,
              $WorkoutSessionsTable,
              WorkoutSession
            >,
          ),
          WorkoutSession,
          PrefetchHooks Function()
        > {
  $$WorkoutSessionsTableTableManager(
    _$AppDatabase db,
    $WorkoutSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<String> workoutType = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<double> distanceKm = const Value.absent(),
                Value<double> calories = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion(
                id: id,
                uid: uid,
                workoutType: workoutType,
                startedAt: startedAt,
                endedAt: endedAt,
                durationSeconds: durationSeconds,
                distanceKm: distanceKm,
                calories: calories,
                status: status,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String uid,
                required String workoutType,
                required DateTime startedAt,
                Value<DateTime?> endedAt = const Value.absent(),
                Value<int> durationSeconds = const Value.absent(),
                Value<double> distanceKm = const Value.absent(),
                Value<double> calories = const Value.absent(),
                required String status,
                Value<int> rowid = const Value.absent(),
              }) => WorkoutSessionsCompanion.insert(
                id: id,
                uid: uid,
                workoutType: workoutType,
                startedAt: startedAt,
                endedAt: endedAt,
                durationSeconds: durationSeconds,
                distanceKm: distanceKm,
                calories: calories,
                status: status,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutSessionsTable, WorkoutSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WorkoutSessionsTable,
                    WorkoutSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkoutSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutSessionsTable,
      WorkoutSession,
      $$WorkoutSessionsTableFilterComposer,
      $$WorkoutSessionsTableOrderingComposer,
      $$WorkoutSessionsTableAnnotationComposer,
      $$WorkoutSessionsTableCreateCompanionBuilder,
      $$WorkoutSessionsTableUpdateCompanionBuilder,
      (
        WorkoutSession,
        BaseReferences<_$AppDatabase, $WorkoutSessionsTable, WorkoutSession>,
      ),
      WorkoutSession,
      PrefetchHooks Function()
    >;
typedef $$WorkoutProgressTableCreateCompanionBuilder =
    WorkoutProgressCompanion Function({
      required String sessionId,
      required String uid,
      Value<int> exerciseIndex,
      Value<String> completedSetsJson,
      Value<String> completedExercisesJson,
      Value<int> rowid,
    });
typedef $$WorkoutProgressTableUpdateCompanionBuilder =
    WorkoutProgressCompanion Function({
      Value<String> sessionId,
      Value<String> uid,
      Value<int> exerciseIndex,
      Value<String> completedSetsJson,
      Value<String> completedExercisesJson,
      Value<int> rowid,
    });

class $$WorkoutProgressTableFilterComposer
    extends Composer<_$AppDatabase, $WorkoutProgressTable> {
  $$WorkoutProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exerciseIndex => $composableBuilder(
    column: $table.exerciseIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedSetsJson => $composableBuilder(
    column: $table.completedSetsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get completedExercisesJson => $composableBuilder(
    column: $table.completedExercisesJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WorkoutProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $WorkoutProgressTable> {
  $$WorkoutProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uid => $composableBuilder(
    column: $table.uid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exerciseIndex => $composableBuilder(
    column: $table.exerciseIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedSetsJson => $composableBuilder(
    column: $table.completedSetsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get completedExercisesJson => $composableBuilder(
    column: $table.completedExercisesJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WorkoutProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $WorkoutProgressTable> {
  $$WorkoutProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<String> get uid =>
      $composableBuilder(column: $table.uid, builder: (column) => column);

  GeneratedColumn<int> get exerciseIndex => $composableBuilder(
    column: $table.exerciseIndex,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completedSetsJson => $composableBuilder(
    column: $table.completedSetsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get completedExercisesJson => $composableBuilder(
    column: $table.completedExercisesJson,
    builder: (column) => column,
  );
}

class $$WorkoutProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WorkoutProgressTable,
          WorkoutProgressData,
          $$WorkoutProgressTableFilterComposer,
          $$WorkoutProgressTableOrderingComposer,
          $$WorkoutProgressTableAnnotationComposer,
          $$WorkoutProgressTableCreateCompanionBuilder,
          $$WorkoutProgressTableUpdateCompanionBuilder,
          (
            WorkoutProgressData,
            BaseReferences<
              _$AppDatabase,
              $WorkoutProgressTable,
              WorkoutProgressData
            >,
          ),
          WorkoutProgressData,
          PrefetchHooks Function()
        > {
  $$WorkoutProgressTableTableManager(
    _$AppDatabase db,
    $WorkoutProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WorkoutProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WorkoutProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WorkoutProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sessionId = const Value.absent(),
                Value<String> uid = const Value.absent(),
                Value<int> exerciseIndex = const Value.absent(),
                Value<String> completedSetsJson = const Value.absent(),
                Value<String> completedExercisesJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutProgressCompanion(
                sessionId: sessionId,
                uid: uid,
                exerciseIndex: exerciseIndex,
                completedSetsJson: completedSetsJson,
                completedExercisesJson: completedExercisesJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sessionId,
                required String uid,
                Value<int> exerciseIndex = const Value.absent(),
                Value<String> completedSetsJson = const Value.absent(),
                Value<String> completedExercisesJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WorkoutProgressCompanion.insert(
                sessionId: sessionId,
                uid: uid,
                exerciseIndex: exerciseIndex,
                completedSetsJson: completedSetsJson,
                completedExercisesJson: completedExercisesJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WorkoutProgressTable, WorkoutProgressData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $WorkoutProgressTable,
                    WorkoutProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WorkoutProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WorkoutProgressTable,
      WorkoutProgressData,
      $$WorkoutProgressTableFilterComposer,
      $$WorkoutProgressTableOrderingComposer,
      $$WorkoutProgressTableAnnotationComposer,
      $$WorkoutProgressTableCreateCompanionBuilder,
      $$WorkoutProgressTableUpdateCompanionBuilder,
      (
        WorkoutProgressData,
        BaseReferences<
          _$AppDatabase,
          $WorkoutProgressTable,
          WorkoutProgressData
        >,
      ),
      WorkoutProgressData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WorkoutSessionsTableTableManager get workoutSessions =>
      $$WorkoutSessionsTableTableManager(_db, _db.workoutSessions);
  $$WorkoutProgressTableTableManager get workoutProgress =>
      $$WorkoutProgressTableTableManager(_db, _db.workoutProgress);
}
