import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  AppConstants._();

  static const String appTitle = 'Storm Desk';

  static const String defaultApiBaseUrl =
      'https://storm-desk-web-gcs-5vta4wvhnq-uc.a.run.app';

  static String get apiBaseUrl {
    final fromEnv = dotenv.isInitialized
        ? (dotenv.env['API_BASE_URL'] ?? '').trim()
        : '';
    if (fromEnv.isNotEmpty) {
      return fromEnv.endsWith('/')
          ? fromEnv.substring(0, fromEnv.length - 1)
          : fromEnv;
    }
    return defaultApiBaseUrl;
  }

  /// Curated low-contention Gemini models (excludes high-demand preview tiers).
  static const Set<String> allowedGeminiModelIds = {
    'gemini-3.1-flash-lite',
    'gemini-3.5-flash-lite',
    'gemini-helium',
  };

  static bool isAllowedGeminiModel(String id) {
    final lower = id.toLowerCase().trim();
    if (allowedGeminiModelIds.contains(lower)) return true;
    return lower.contains('3.1') ||
        lower.contains('3.5') ||
        lower.contains('helium');
  }

  static const List<({String label, String prompt})> starterQuestions = [
    (
      label: 'Deadliest Storms',
      prompt: 'Which storms had the most deaths?',
    ),
    (
      label: 'Highest Damage',
      prompt: 'What is the total property damage and which report is highest?',
    ),
    (
      label: 'Trees / Homes',
      prompt: 'Show reports mentioning trees falling on homes.',
    ),
    (
      label: 'Biggest Hail',
      prompt: 'What was the largest hail reported?',
    ),
    (
      label: 'Refusal Check',
      prompt: 'What will the weather be in Texas tomorrow?',
    ),
  ];
}
