import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'database.dart'; // import tables

part 'app_database.g.dart';

@DriftDatabase(tables: [User, Stats, Missions, DailyLog, AiHistory])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Repositories inside the db class for convenience in small app,
  // but we will expose them via Riverpod

  // User
  Future<int> createUser(UserCompanion entry) => into(user).insert(entry);
  Future<UserEntry?> getUser() => select(user).getSingleOrNull();
  Future<bool> updateUser(UserCompanion entry) => update(user).replace(entry);

  // Stats
  Future<int> createStats(StatsCompanion entry) => into(stats).insert(entry);
  Future<StatsEntry?> getStats() => select(stats).getSingleOrNull();
  Future<bool> updateStats(StatsCompanion entry) =>
      update(stats).replace(entry);

  // Missions
  Future<int> createMission(MissionsCompanion entry) =>
      into(missions).insert(entry);
  Future<List<MissionEntry>> getMissionsForDate(DateTime date) {
    // simplified: just getting all uncompleted for now or matching date
    return (select(
      missions,
    )..where((tbl) => tbl.dateAssigned.equals(date))).get();
  }

  Future<List<MissionEntry>> getUncompletedMissions() {
    return (select(
      missions,
    )..where((tbl) => tbl.isCompleted.equals(false))).get();
  }

  Future<bool> updateMission(MissionsCompanion entry) =>
      update(missions).replace(entry);
  Future<void> completeMission(int id) async {
    await (update(missions)..where((tbl) => tbl.id.equals(id))).write(
      const MissionsCompanion(isCompleted: Value(true)),
    );
  }

  // DailyLog
  Future<int> createDailyLog(DailyLogCompanion entry) =>
      into(dailyLog).insert(entry);
  Future<List<DailyLogEntry>> getAllLogs() => select(dailyLog).get();

  // AiHistory
  Future<int> createAiHistory(AiHistoryCompanion entry) =>
      into(aiHistory).insert(entry);
  Future<List<AiHistoryEntry>> getAllHistory() => select(aiHistory).get();
  Future<AiHistoryEntry?> getLatestHistory() {
    return (select(aiHistory)
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(1))
        .getSingleOrNull();
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'ascension.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
