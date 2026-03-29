import 'package:drift/drift.dart';

@DataClassName('UserEntry')
class User extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get goal => text()();
  IntColumn get level => integer().withDefault(const Constant(1))();
  IntColumn get xp => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('StatsEntry')
class Stats extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get userId => integer().references(User, #id)();
  IntColumn get discipline => integer().withDefault(const Constant(50))();
  IntColumn get focus => integer().withDefault(const Constant(50))();
  IntColumn get strength => integer().withDefault(const Constant(50))();
  IntColumn get energy => integer().withDefault(const Constant(50))();
  IntColumn get mentalClarity => integer().withDefault(const Constant(50))();
  IntColumn get consistency => integer().withDefault(const Constant(50))();
  IntColumn get streak => integer().withDefault(const Constant(0))();
}

@DataClassName('MissionEntry')
class Missions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get type => text()(); // daily, growth, punishment, reset
  IntColumn get difficulty => integer().withDefault(const Constant(1))(); // 1-5
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get dateAssigned => dateTime()();
  TextColumn get notes => text().nullable()();
}

@DataClassName('DailyLogEntry')
class DailyLog extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  IntColumn get completedTasks => integer()();
  IntColumn get failedTasks => integer()();
  IntColumn get focusTime => integer()(); // in minutes
  TextColumn get notes => text().nullable()();
}

@DataClassName('AiHistoryEntry')
class AiHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get date => dateTime()();
  TextColumn get inputSummary => text()();
  TextColumn get aiResponse => text()();
}
