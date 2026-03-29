import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../../core/theme/app_theme.dart';

class MissionsScreen extends ConsumerWidget {
  const MissionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final missionsAsync = ref.watch(uncompletedMissionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('ACTIVE_MISSIONS')),
      body: missionsAsync.when(
        data: (missions) {
          if (missions.isEmpty) {
            return const Center(
              child: Text(
                'ALL MISSIONS ACCOMPLISHED.',
                style: TextStyle(color: AppTheme.secondaryColor),
              ),
            );
          }
          return ListView.builder(
            itemCount: missions.length,
            itemBuilder: (context, index) {
              final mission = missions[index];
              return Card(
                color: _getMissionColor(mission.type),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(
                    mission.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  subtitle: Text(
                    'LVL: ${mission.difficulty} // ${mission.type.toUpperCase()}',
                    style: const TextStyle(color: Colors.black87),
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.check_box_outline_blank,
                      color: Colors.black,
                    ),
                    onPressed: () async {
                      // Mark complete
                      await ref.read(dbProvider).completeMission(mission.id);
                      // Invalidate to refresh UI
                      ref.invalidate(uncompletedMissionProvider);
                      // Provide quick feedback
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('MISSION ACCOMPLISHED.'),
                          backgroundColor: AppTheme.secondaryColor,
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryColor),
        ),
        error: (err, stack) => Center(
          child: Text(
            'ERR: $err',
            style: const TextStyle(color: AppTheme.primaryColor),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () {
          // Simplification: In a full app, this would be an AI prompt or manual entry
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('SYSTEM OVERRIDE REQUIRED TO ADD MISSIONS.'),
            ),
          );
        },
      ),
    );
  }

  Color _getMissionColor(String type) {
    switch (type.toLowerCase()) {
      case 'punishment':
        return AppTheme.primaryColor;
      case 'growth':
        return AppTheme.secondaryColor;
      case 'reset':
        return AppTheme.accentColor;
      default:
        return Colors.white; // daily
    }
  }
}
