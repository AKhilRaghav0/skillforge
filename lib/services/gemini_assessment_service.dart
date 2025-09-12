import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';

import '../models/mcq.dart';
import '../viewmodels/mcq_view_model.dart';

/// Placeholder for a real Gemini-backed implementation.
/// Wire in Google's Generative AI client and map strict JSON schema to [MCQQuestion].
class GeminiAssessmentService implements AssessmentService {
  GeminiAssessmentService({required this.apiKey});

  final String apiKey;

  @override
  Future<List<MCQQuestion>> generateQuestions({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
    required int numQuestions,
  }) async {
    debugPrint('🔮 [Gemini] generating $numQuestions for $category/$subtopic (${describeEnum(difficulty)})');
    try {
      final model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: apiKey,
        generationConfig: GenerationConfig(
          temperature: 0.4,
          responseMimeType: 'application/json',
        ),
      );
      final prompt = _buildPrompt(
        category: category,
        subtopic: subtopic,
        difficulty: difficulty,
        numQuestions: numQuestions,
      );
      final stopwatch = Stopwatch()..start();
      GenerateContentResponse response;
      int attempt = 0;
      while (true) {
        attempt += 1;
        try {
          debugPrint('🛰️  [Gemini] attempt $attempt');
          response = await model
              .generateContent(<Content>[Content.text(prompt)])
              .timeout(const Duration(seconds: 30));
          break;
        } catch (e) {
          if (attempt >= 3) rethrow;
          // exponential backoff
          final delayMs = 500 * attempt * attempt;
          debugPrint('⏳ [Gemini] retrying after ${delayMs}ms due to: $e');
          await Future<void>.delayed(Duration(milliseconds: delayMs));
        }
      }
      stopwatch.stop();
      debugPrint('✅ [Gemini] response received in ${stopwatch.elapsedMilliseconds}ms');

      final String text = response.text ?? '[]';
      debugPrint('📝 [Gemini] raw length=${text.length}');
      final String trimmed = text.trim();
      List<dynamic> list;
      try {
        if (trimmed.startsWith('[')) {
          list = (json.decode(trimmed) as List<dynamic>);
        } else {
          final Map<String, dynamic> jsonMap = json.decode(trimmed) as Map<String, dynamic>;
          list = jsonMap['questions'] as List<dynamic>? ?? <dynamic>[];
        }
      } catch (e) {
        debugPrint('❌ [Gemini] JSON parse failed: $e');
        list = <dynamic>[];
      }
      final questions = list
          .map((dynamic e) => MCQQuestion.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
      debugPrint('📦 [Gemini] parsed ${questions.length} questions');
      if (questions.isEmpty) {
        debugPrint('⚠️  [Gemini] empty list, falling back to mock');
        return MockAssessmentService().generateQuestions(
          category: category,
          subtopic: subtopic,
          difficulty: difficulty,
          numQuestions: numQuestions,
        );
      }
      return questions;
    } catch (e, st) {
      debugPrint('❌ [Gemini] error: $e');
      debugPrint(st.toString());
      return MockAssessmentService().generateQuestions(
        category: category,
        subtopic: subtopic,
        difficulty: difficulty,
        numQuestions: numQuestions,
      );
    }
  }
}

String _buildPrompt({
  required String category,
  required String subtopic,
  required AssessmentDifficulty difficulty,
  required int numQuestions,
}) {
  final diff = describeEnum(difficulty);
  return '''
You are an expert assessment generator. Produce ONLY valid JSON conforming to this schema, no prose:
{
  "questions": [
    {
      "id": "string",
      "stem": "string",
      "options": ["string","string","string","string"],
      "correctIndex": 0,
      "explanation": "string",
      "tags": ["string"]
    }
  ]
}

Requirements:
- Create $numQuestions multiple-choice questions for $category → $subtopic.
- Difficulty: $diff. Prefer conceptual understanding and short snippets.
- Exactly 4 options per question with one correct answer (correctIndex 0..3).
- Keep stems concise; explanations clear and actionable.
''';
}


