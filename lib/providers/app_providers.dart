import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/local_db/app_database.dart';
import '../data/local_db/database.dart';
import '../services/ai_service.dart';
import '../services/notification_service.dart';

// Shared Preferences Provider
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

// API Key Provider
final apiKeyProvider = StateProvider<String?>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return prefs.getString('gemini_api_key');
});

// DB Provider
final dbProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

// AI Service Provider (depends on API Key)
final aiServiceProvider = Provider<AiService?>((ref) {
  final apiKey = ref.watch(apiKeyProvider);
  if (apiKey == null || apiKey.isEmpty) return null;
  return AiService(apiKey);
});

// Notification Service Provider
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
  return ref.watch(dbProvider).getMissionsForDate(date);
});

// Active Missions List
final uncompletedMissionProvider = FutureProvider<List<MissionEntry>>((ref) async {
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
