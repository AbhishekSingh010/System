import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' as drift;
import '../../providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/local_db/app_database.dart';

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final TextEditingController _reportController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isAnalyzing = false;
  String? _analysisResult;

  Future<void> _submitReport() async {
    final report = _reportController.text.trim();
    if (report.isEmpty) return;

    setState(() {
      _isAnalyzing = true;
      _analysisResult = null;
    });

    final aiService = ref.read(aiServiceProvider);
    final db = ref.read(dbProvider);

    // In a real app, gather stats and log here. For MVP, we send the report.
    final result = await aiService.analyzeDay(report, "Stats: 50% avg");

    await db.createAiHistory(AiHistoryCompanion(
      date: drift.Value(DateTime.now()),
      inputSummary: drift.Value(report),
      aiResponse: drift.Value(result),
    ));

    setState(() {
      _isAnalyzing = false;
      _analysisResult = result;
    });

    _reportController.clear();

    // Auto-scroll logic if needed
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ARCHITECT_INTERFACE')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('// SYSTEM AWAITING REPORT.', style: TextStyle(color: Colors.grey)),
                  const SizedBox(height: 20),
                  if (_isAnalyzing)
                    const Center(child: CircularProgressIndicator(color: AppTheme.primaryColor)),
                  if (_analysisResult != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _analysisResult!,
                          style: const TextStyle(color: AppTheme.secondaryColor, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.surfaceColor,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _reportController,
                    style: const TextStyle(color: Colors.white, fontFamily: 'Courier'),
                    decoration: const InputDecoration(
                      hintText: 'INPUT DAILY DEBRIEF...',
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                    ),
                    maxLines: null,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: AppTheme.primaryColor),
                  onPressed: _isAnalyzing ? null : _submitReport,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
