import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class QuizAttempts extends Table {
  TextColumn get id => text()();
  TextColumn get animalId => text()();
  IntColumn get scorePercent => integer()();
  BoolColumn get passed => boolean()();
  DateTimeColumn get takenAt => dateTime()();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class ChildProfileTable extends Table {
  @override
  String get tableName => 'child_profile';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get avatarKey => text()();
  TextColumn get ageBand => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [QuizAttempts, ChildProfileTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'animalia'));

  @override
  int get schemaVersion => 1;

  Future<List<QuizAttempt>> pendingAttempts() =>
      (select(quizAttempts)..where((t) => t.synced.equals(false))).get();

  Future<void> markSynced(List<String> ids) =>
      (update(quizAttempts)..where((t) => t.id.isIn(ids)))
          .write(const QuizAttemptsCompanion(synced: Value(true)));

  Future<List<QuizAttempt>> attemptsForAnimal(String animalId) =>
      (select(quizAttempts)..where((t) => t.animalId.equals(animalId))).get();

  Future<List<QuizAttempt>> allAttempts() => select(quizAttempts).get();

  Future<ChildProfileTableData?> getChildProfile() =>
      select(childProfileTable).getSingleOrNull();

  Future<void> saveChildProfile(ChildProfileTableCompanion profile) =>
      into(childProfileTable).insertOnConflictUpdate(profile);
}
