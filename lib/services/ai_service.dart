import 'package:google_generative_ai/google_generative_ai.dart';
import '../core/constants/app_constants.dart';

class AiService {
  late GenerativeModel _model;

  AiService(String apiKey) {
    _model = GenerativeModel(
      model: 'gemini-3.1-flash-lite-preview', // Requested model
      apiKey: apiKey,
    );
  }

  Future<String> analyzeDay(String dailyLogSummary, String statsSummary) async {
    final prompt =
        '''
${AppConstants.aiSystemPrompt}

User Input:
Stats: $statsSummary
Daily Log: $dailyLogSummary
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ?? "Analysis failed. Command: Retry.";
    } catch (e) {
      return "System Error. No excuses. Keep working. ($e)";
    }
  }

  Future<String> generateInitialPlan(String userDetails) async {
    final prompt =
        '''
${AppConstants.aiSystemPrompt}

New Recruit Details:
$userDetails

Generate an initial 3-day mission plan and set base stats analysis.
''';

    try {
      final response = await _model.generateContent([Content.text(prompt)]);
      return response.text ??
          "Initialization failed. Command: Start with 100 pushups.";
    } catch (e) {
      return "System Error. Proceed with basic operations. ($e)";
    }
  }
}
