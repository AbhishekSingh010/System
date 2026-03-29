import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart' as drift;

import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'data/local_db/app_database.dart';
import 'providers/app_providers.dart';

import 'features/dashboard/dashboard_screen.dart';
import 'features/missions/missions_screen.dart';
import 'features/focus/focus_screen.dart';
import 'features/ai_chat/ai_chat_screen.dart';
import 'features/reports/reports_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize shared preferences synchronously
  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
      ],
      child: const AscensionApp(),
    ),
  );
}

class AscensionApp extends ConsumerStatefulWidget {
  const AscensionApp({super.key});

  @override
  ConsumerState<AscensionApp> createState() => _AscensionAppState();
}

class _AscensionAppState extends ConsumerState<AscensionApp> {
  @override
  void initState() {
    super.initState();
    _seedInitialData();
  }

  Future<void> _seedInitialData() async {
    final db = ref.read(dbProvider);
    final user = await db.getUser();
    if (user == null) {
      // Seed user
      await db.createUser(drift.UserCompanion(
        name: const drift.Value("RECRUIT_001"),
        goal: const drift.Value("ULTIMATE DISCIPLINE AND POWER"),
      ));
      // Seed stats
      await db.createStats(drift.StatsCompanion(
        userId: const drift.Value(1),
      ));
      // Seed initial missions
      await db.createMission(drift.MissionsCompanion(
        title: const drift.Value("100 PUSHUPS. NO EXCUSES."),
        type: const drift.Value("growth"),
        difficulty: const drift.Value(3),
        dateAssigned: drift.Value(DateTime.now()),
      ));
      await db.createMission(drift.MissionsCompanion(
        title: const drift.Value("READ 10 PAGES OF STOICISM."),
        type: const drift.Value("daily"),
        difficulty: const drift.Value(1),
        dateAssigned: drift.Value(DateTime.now()),
      ));
      // Refresh state
      ref.invalidate(userProvider);
      ref.invalidate(statsProvider);
      ref.invalidate(uncompletedMissionProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      theme: AppTheme.darkTheme,
      home: const MainNavigationScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const MissionsScreen(),
    const FocusScreen(),
    const AiChatScreen(),
    const ReportsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        backgroundColor: AppTheme.backgroundColor,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'DASH'),
          BottomNavigationBarItem(icon: Icon(Icons.warning), label: 'MISSIONS'),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'FOCUS'),
          BottomNavigationBarItem(icon: Icon(Icons.memory), label: 'AI'),
          BottomNavigationBarItem(icon: Icon(Icons.data_usage), label: 'REPORTS'),
        ],
      ),
    );
  }
}
