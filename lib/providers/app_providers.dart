import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_db/app_database.dart';
import '../services/ai_service.dart';
import '../services/notification_service.dart';

final dbProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

final aiServiceProvider = Provider<AiService>((ref) {
  // Use a mock API key for now, in prod fetch securely
  return AiService('API_KEY_PLACEHOLDER');
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  final service = NotificationService();
  service.init();
  return service;
});

// User State
final userProvider = FutureProvider<UserEntry?>((ref) async {
  return ref.watch(dbProvider).getUser();
});

// Stats State
final statsProvider = FutureProvider<StatsEntry?>((ref) async {
  return ref.watch(dbProvider).getStats();
});

// Missions State
final missionProvider = FutureProvider<List<MissionEntry>>((ref) async {
  final today = DateTime.now();
  final date = DateTime(today.year, today.month, today.day);
  // simplified fetching
  return ref.watch(dbProvider).getMissionsForDate(date);
});

// Active Missions List
final uncompletedMissionProvider = FutureProvider<List<MissionEntry>>((
  ref,
) async {
  return ref.watch(dbProvider).getUncompletedMissions();
});

// Daily Log
final logProvider = FutureProvider<List<DailyLogEntry>>((ref) async {
  return ref.watch(dbProvider).getAllLogs();
});

// AI Chat/History
final aiHistoryProvider = FutureProvider<List<AiHistoryEntry>>((ref) async {
  return ref.watch(dbProvider).getAllHistory();
});
