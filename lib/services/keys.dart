import 'keys_fallback.dart';

/// Provide the Gemini API key at build time:
/// flutter run -d chrome --dart-define=GEMINI_API_KEY=YOUR_KEY
const String _envGeminiKey = String.fromEnvironment('GEMINI_API_KEY');

/// Resolved Gemini API key used by the app.
/// Order of precedence:
/// 1) --dart-define GEMINI_API_KEY
/// 2) Local fallback from keys_fallback.dart (kept out of VCS)
// const needs ternary with compile-time checks. Use a helper getter below.
String get kGeminiApiKey => _envGeminiKey.isEmpty ? kGeminiApiKeyFallback : _envGeminiKey;


