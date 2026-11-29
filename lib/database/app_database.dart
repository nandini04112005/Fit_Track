
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// Stores workout session details.
class WorkoutSessions extends Table {
  TextColumn get id => text()();

  TextColumn get uid => text()();

  TextColumn get workoutType => text()();

  DateTimeColumn get startedAt => dateTime()();

  DateTimeColumn get endedAt => dateTime().nullable()();

  IntColumn get durationSeconds =>
      integer().withDefault(const Constant(0))();

  RealColumn get distanceKm =>
      real().withDefault(const Constant(0))();

  RealColumn get calories =>
      real().withDefault(const Constant(0))();

  TextColumn get status => text()();

  @override
  Set<Column> get primaryKey => {id};
}

// Stores workout exercise progress.
class WorkoutProgress extends Table {
  TextColumn get sessionId => text()();

  TextColumn get uid => text()();

  IntColumn get exerciseIndex =>
      integer().withDefault(const Constant(0))();

  TextColumn get completedSetsJson =>
      text().withDefault(const Constant('{}'))();

  TextColumn get completedExercisesJson =>
      text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {uid, sessionId};
}

// Main application database.
@DriftDatabase(
  tables: [
    WorkoutSessions,
    WorkoutProgress,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase()
      : super(
          driftDatabase(
            name: 'fittrack_workouts',
            web: DriftWebOptions(
              sqlite3Wasm: Uri.parse('sqlite3.wasm'),
              driftWorker: Uri.parse('drift_worker.js'),
            ),
          ),
        );

  @override
  int get schemaVersion => 1;
}
