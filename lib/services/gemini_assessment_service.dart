import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';

import '../models/mcq.dart';
import '../viewmodels/mcq_view_model.dart';
import 'question_tracking_service.dart';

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
    debugPrint('🔮 [Gemini] generating $numQuestions for $category/$subtopic (${difficulty.name})');
    
    // First, try to get available questions from pool
    final trackingService = QuestionTrackingService.instance;
    List<MCQQuestion> availableQuestions = await trackingService.getAvailableQuestions(
      category: category,
      subtopic: subtopic,
      difficulty: difficulty,
      count: numQuestions,
    );
    
    debugPrint('📚 [Pool] Found ${availableQuestions.length} available questions');
    
    // If we don't have enough questions, generate more
    if (availableQuestions.length < numQuestions) {
      final questionsNeeded = numQuestions - availableQuestions.length;
      debugPrint('🔄 [Gemini] Need to generate $questionsNeeded more questions');
      
      try {
        final newQuestions = await _generateNewQuestions(
          category: category,
          subtopic: subtopic,
          difficulty: difficulty,
          numQuestions: questionsNeeded,
        );
        
        // Add new questions to pool
        final currentPool = await trackingService.getQuestionPool(
          category: category,
          subtopic: subtopic,
          difficulty: difficulty,
        );
        currentPool.addAll(newQuestions);
        await trackingService.saveQuestionPool(
          category: category,
          subtopic: subtopic,
          difficulty: difficulty,
          questions: currentPool,
        );
        
        // Get available questions again (including new ones)
        availableQuestions = await trackingService.getAvailableQuestions(
          category: category,
          subtopic: subtopic,
          difficulty: difficulty,
          count: numQuestions,
        );
        
        debugPrint('✅ [Pool] Now have ${availableQuestions.length} available questions');
      } catch (e) {
        debugPrint('❌ [Gemini] Failed to generate new questions: $e');
        debugPrint('🔄 [Fallback] Using mock questions due to error');
        // Fall back to mock questions if Gemini fails
        return _getMockQuestions(category, subtopic, difficulty, numQuestions);
      }
    }
    
    // Shuffle the questions and take the requested number
    availableQuestions.shuffle();
    final selectedQuestions = availableQuestions.take(numQuestions).toList();
    
    // Shuffle the options for each question
    final shuffledQuestions = selectedQuestions.map((q) => q.shuffle()).toList();
    
    debugPrint('🎯 [Final] Returning ${shuffledQuestions.length} shuffled questions');
    
    // Debug: Print first question details after shuffling
    if (shuffledQuestions.isNotEmpty) {
      final firstQ = shuffledQuestions.first;
      debugPrint('🔍 [Final Debug] First question: ${firstQ.stem}');
      debugPrint('🔍 [Final Debug] Original options: ${firstQ.options}');
      debugPrint('🔍 [Final Debug] Display options: ${firstQ.displayOptions}');
      debugPrint('🔍 [Final Debug] Correct index: ${firstQ.correctIndex}');
      debugPrint('🔍 [Final Debug] Display correct index: ${firstQ.displayCorrectIndex}');
    }
    
    return shuffledQuestions;
  }
  
  Future<List<MCQQuestion>> _generateNewQuestions({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
    required int numQuestions,
  }) async {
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
      debugPrint('⚡ [Gemini] response received in ${stopwatch.elapsedMilliseconds}ms');
      
      final String? text = response.text;
      if (text == null) {
        throw Exception('Empty response from Gemini');
      }
      
      debugPrint('📝 [Gemini] raw response: ${text.substring(0, text.length > 200 ? 200 : text.length)}...');
      
      // Parse JSON response
      final List<MCQQuestion> questions = _parseQuestions(text);
      debugPrint('✅ [Gemini] parsed ${questions.length} questions');
      
      // Debug: Print first question details
      if (questions.isNotEmpty) {
        final firstQ = questions.first;
        debugPrint('🔍 [Debug] First question: ${firstQ.stem}');
        debugPrint('🔍 [Debug] Options: ${firstQ.options}');
        debugPrint('🔍 [Debug] Display options: ${firstQ.displayOptions}');
      }
      
      return questions;
    } catch (e) {
      debugPrint('❌ [Gemini] error: $e');
      rethrow;
    }
  }

  List<MCQQuestion> _parseQuestions(String jsonText) {
    try {
      // Try to parse as array first
      if (jsonText.trim().startsWith('[')) {
        final List<dynamic> questionsList = jsonDecode(jsonText);
        return questionsList
            .map((json) => MCQQuestion.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        // Try to parse as object with questions key
        final Map<String, dynamic> response = jsonDecode(jsonText);
        final List<dynamic> questionsList = response['questions'] as List<dynamic>;
        return questionsList
            .map((json) => MCQQuestion.fromJson(json as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      debugPrint('❌ [Gemini] JSON parse error: $e');
      debugPrint('📝 [Gemini] Raw text: $jsonText');
      throw Exception('Failed to parse Gemini response: $e');
    }
  }

  String _buildPrompt({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
    required int numQuestions,
  }) {
    final String diff = difficulty.name;
    return '''
You are an expert assessment generator. Create $numQuestions multiple-choice questions for $category → $subtopic.

Requirements:
- Create $numQuestions multiple-choice questions for $category → $subtopic.
- Difficulty: $diff. Prefer conceptual understanding and short snippets.
- Exactly 4 options per question with one correct answer (correctIndex 0..3).
- Keep stems concise; explanations clear and actionable.
''';
  }

  /// Fallback mock questions when Gemini fails
  List<MCQQuestion> _getMockQuestions(
    String category,
    String subtopic,
    AssessmentDifficulty difficulty,
    int numQuestions,
  ) {
    debugPrint('🎭 [Mock] Generating $numQuestions mock questions for $category/$subtopic');
    final mockQuestions = List<MCQQuestion>.generate(numQuestions, (int i) {
      return MCQQuestion(
        id: 'mock_${DateTime.now().millisecondsSinceEpoch}_$i',
        stem: '[$category/$subtopic] Mock question ${i + 1}?',
        options: <String>['Option A', 'Option B', 'Option C', 'Option D'],
        correctIndex: i % 4,
        explanation: 'This is a mock explanation for item ${i + 1}.',
        tags: <String>[difficulty.name],
      );
    });
    
    // Debug: Print first mock question
    if (mockQuestions.isNotEmpty) {
      final firstQ = mockQuestions.first;
      debugPrint('🎭 [Mock Debug] First mock question: ${firstQ.stem}');
      debugPrint('🎭 [Mock Debug] Mock options: ${firstQ.options}');
    }
    
    return mockQuestions;
  }
}