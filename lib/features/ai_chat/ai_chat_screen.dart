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

    final aiService = ref.read(aiServiceProvider);

    if (aiService == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API KEY REQUIRED. CONFIGURE IN SETTINGS.', style: TextStyle(color: AppTheme.primaryColor))),
      );
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _analysisResult = null;
    });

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
  }

  void _showApiKeyDialog() {
    final TextEditingController _apiKeyController = TextEditingController(text: ref.read(apiKeyProvider));
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceColor,
        title: const Text('SYSTEM_CONFIG: API_KEY', style: TextStyle(color: AppTheme.secondaryColor)),
        content: TextField(
          controller: _apiKeyController,
          obscureText: true,
          style: const TextStyle(color: Colors.white, fontFamily: 'Courier'),
          decoration: const InputDecoration(
            hintText: 'ENTER GEMINI API KEY',
            hintStyle: TextStyle(color: Colors.grey),
            enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
            focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppTheme.secondaryColor)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              final newKey = _apiKeyController.text.trim();
              if (newKey.isNotEmpty) {
                final prefs = ref.read(sharedPreferencesProvider);
                await prefs.setString('gemini_api_key', newKey);
                ref.read(apiKeyProvider.notifier).state = newKey;
              }
              Navigator.pop(context);
            },
            child: const Text('SAVE', style: TextStyle(color: AppTheme.secondaryColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasApiKey = ref.watch(apiKeyProvider) != null && ref.watch(apiKeyProvider)!.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('ARCHITECT_INTERFACE'),
        actions: [
          IconButton(
            icon: Icon(Icons.settings, color: hasApiKey ? AppTheme.secondaryColor : AppTheme.primaryColor),
            onPressed: _showApiKeyDialog,
            tooltip: 'Configure API Key',
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!hasApiKey)
                    const Text('// WARNING: AI ARCHITECT DISCONNECTED. API KEY MISSING.', style: TextStyle(color: AppTheme.primaryColor))
                  else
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
                    decoration: InputDecoration(
                      hintText: hasApiKey ? 'INPUT DAILY DEBRIEF...' : 'SYSTEM OFFLINE...',
                      hintStyle: const TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                    ),
                    maxLines: null,
                    enabled: hasApiKey,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send, color: hasApiKey ? AppTheme.primaryColor : Colors.grey),
                  onPressed: _isAnalyzing || !hasApiKey ? null : _submitReport,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
