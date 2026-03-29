import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/local_db/app_database.dart';

class FocusScreen extends ConsumerStatefulWidget {
  const FocusScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends ConsumerState<FocusScreen> {
  int _remainingSeconds = AppConstants.minFocusTime * 60;
  Timer? _timer;
  bool _isRunning = false;

  void _startTimer() {
    if (_isRunning) return;
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _stopTimer();
        _recordFocusSession();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _stopTimer();
    setState(() => _remainingSeconds = AppConstants.minFocusTime * 60);
  }

  Future<void> _recordFocusSession() async {
    // Simplified log
    final db = ref.read(dbProvider);
    await db.createDailyLog(
      DailyLogCompanion(
        date: drift.Value(DateTime.now()),
        completedTasks: const drift.Value(0),
        failedTasks: const drift.Value(0),
        focusTime: drift.Value(AppConstants.minFocusTime),
        notes: const drift.Value("Focus Session Completed"),
      ),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('FOCUS SESSION LOGGED.'),
          backgroundColor: AppTheme.secondaryColor,
        ),
      );
    }
    _resetTimer();
  }

  String get _timeString {
    final minutes = (_remainingSeconds / 60).floor().toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FOCUS_PROTOCOL')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'ISOLATION MODE ENGAGED',
              style: TextStyle(
                color: _isRunning ? AppTheme.primaryColor : Colors.grey,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 40),
            Text(
              _timeString,
              style: const TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Courier',
              ),
            ),
            const SizedBox(height: 60),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEveningly,
              children: [
                if (!_isRunning)
                  ElevatedButton(
                    onPressed: _startTimer,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.secondaryColor,
                    ),
                    child: const Text('ENGAGE', style: TextStyle(fontSize: 20)),
                  ),
                if (_isRunning)
                  ElevatedButton(
                    onPressed: _stopTimer,
                    child: const Text('ABORT', style: TextStyle(fontSize: 20)),
                  ),
                ElevatedButton(
                  onPressed: _resetTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.surfaceColor,
                  ),
                  child: const Text('RESET', style: TextStyle(fontSize: 20)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
