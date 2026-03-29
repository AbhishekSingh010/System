import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../core/theme/app_theme.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final statsAsync = ref.watch(statsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('ASCENSION.SYS // DASHBOARD')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            userAsync.when(
              data: (user) => user == null
                  ? const Text(
                      'NO USER FOUND. INIT REQUIRED.',
                      style: TextStyle(color: AppTheme.primaryColor),
                    )
                  : _buildUserInfo(user),
              loading: () =>
                  const CircularProgressIndicator(color: AppTheme.primaryColor),
              error: (err, stack) => Text(
                'ERR: $err',
                style: const TextStyle(color: AppTheme.primaryColor),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'SYSTEM STATS:',
              style: TextStyle(
                color: AppTheme.secondaryColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: statsAsync.when(
                data: (stats) => stats == null
                    ? const Text(
                        'NO STATS FOUND.',
                        style: TextStyle(color: AppTheme.primaryColor),
                      )
                    : _buildStatsInfo(stats),
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.primaryColor,
                  ),
                ),
                error: (err, stack) => Text(
                  'ERR: $err',
                  style: const TextStyle(color: AppTheme.primaryColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfo(user) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ID: ${user.name.toUpperCase()}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            Text(
              'LVL: ${user.level} // XP: ${user.xp}',
              style: const TextStyle(color: AppTheme.accentColor),
            ),
            const SizedBox(height: 10),
            Text(
              'PRIME DIRECTIVE:\n${user.goal}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsInfo(stats) {
    return ListView(
      children: [
        _buildStatBar('DISCIPLINE', stats.discipline),
        _buildStatBar('FOCUS', stats.focus),
        _buildStatBar('STRENGTH', stats.strength),
        _buildStatBar('ENERGY', stats.energy),
        _buildStatBar('CLARITY', stats.mentalClarity),
        _buildStatBar('CONSISTENCY', stats.consistency),
        const SizedBox(height: 20),
        Text(
          'CURRENT STREAK: ${stats.streak} DAYS',
          style: const TextStyle(
            color: AppTheme.secondaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStatBar(String label, int value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: $value%', style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: value / 100,
            backgroundColor: AppTheme.surfaceColor,
            color: value < 50
                ? AppTheme.primaryColor
                : (value > 80 ? AppTheme.secondaryColor : AppTheme.accentColor),
            minHeight: 10,
          ),
        ],
      ),
    );
  }
}
