import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mcq.dart';

/// Service to track answered questions and avoid repetition
class QuestionTrackingService {
  static const String _answeredQuestionsKey = 'answered_questions';
  static const String _questionPoolKey = 'question_pool';
  
  static QuestionTrackingService? _instance;
  static QuestionTrackingService get instance => _instance ??= QuestionTrackingService._();
  
  QuestionTrackingService._();
  
  /// Get all answered questions
  Future<List<AnsweredQuestion>> getAnsweredQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? answeredJson = prefs.getString(_answeredQuestionsKey);
    
    if (answeredJson == null) return [];
    
    try {
      final List<dynamic> answeredList = jsonDecode(answeredJson);
      return answeredList
          .map((json) => AnsweredQuestion.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading answered questions: $e');
      return [];
    }
  }
  
  /// Add a question to answered list
  Future<void> markQuestionAnswered({
    required String questionId,
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
    required bool wasCorrect,
  }) async {
    final answeredQuestions = await getAnsweredQuestions();
    
    // Remove any existing entry for this question
    answeredQuestions.removeWhere((q) => q.questionId == questionId);
    
    // Add new entry
    answeredQuestions.add(AnsweredQuestion(
      questionId: questionId,
      category: category,
      subtopic: subtopic,
      difficulty: difficulty,
      answeredAtMs: DateTime.now().millisecondsSinceEpoch,
      wasCorrect: wasCorrect,
    ));
    
    // Save back to storage
    await _saveAnsweredQuestions(answeredQuestions);
  }
  
  /// Get answered question IDs for a specific category/subtopic/difficulty
  Future<Set<String>> getAnsweredQuestionIds({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
  }) async {
    final answeredQuestions = await getAnsweredQuestions();
    
    return answeredQuestions
        .where((q) => 
            q.category == category &&
            q.subtopic == subtopic &&
            q.difficulty == difficulty)
        .map((q) => q.questionId)
        .toSet();
  }
  
  /// Check if a question has been answered before
  Future<bool> hasQuestionBeenAnswered(String questionId) async {
    final answeredQuestions = await getAnsweredQuestions();
    return answeredQuestions.any((q) => q.questionId == questionId);
  }
  
  /// Filter out already answered questions from a list
  Future<List<MCQQuestion>> filterUnansweredQuestions({
    required List<MCQQuestion> questions,
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
  }) async {
    final answeredIds = await getAnsweredQuestionIds(
      category: category,
      subtopic: subtopic,
      difficulty: difficulty,
    );
    
    return questions.where((q) => !answeredIds.contains(q.id)).toList();
  }
  
  /// Get question pool for a category/subtopic/difficulty
  Future<List<MCQQuestion>> getQuestionPool({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final String poolKey = '${_questionPoolKey}_${category}_${subtopic}_${difficulty.name}';
    final String? poolJson = prefs.getString(poolKey);
    
    if (poolJson == null) return [];
    
    try {
      final List<dynamic> poolList = jsonDecode(poolJson);
      return poolList
          .map((json) => MCQQuestion.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading question pool: $e');
      return [];
    }
  }
  
  /// Save question pool for a category/subtopic/difficulty
  Future<void> saveQuestionPool({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
    required List<MCQQuestion> questions,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final String poolKey = '${_questionPoolKey}_${category}_${subtopic}_${difficulty.name}';
    
    final List<Map<String, dynamic>> poolList = questions
        .map((q) => q.toJson())
        .toList();
    
    await prefs.setString(poolKey, jsonEncode(poolList));
  }
  
  /// Get available questions (unanswered from pool)
  Future<List<MCQQuestion>> getAvailableQuestions({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
    int count = 10,
  }) async {
    // Get question pool
    List<MCQQuestion> pool = await getQuestionPool(
      category: category,
      subtopic: subtopic,
      difficulty: difficulty,
    );
    
    // Filter out answered questions
    pool = await filterUnansweredQuestions(
      questions: pool,
      category: category,
      subtopic: subtopic,
      difficulty: difficulty,
    );
    
    // Shuffle and take requested count
    pool.shuffle();
    return pool.take(count).toList();
  }
  
  /// Clear all answered questions (for testing or reset)
  Future<void> clearAnsweredQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_answeredQuestionsKey);
  }
  
  /// Clear question pool for a specific category/subtopic/difficulty
  Future<void> clearQuestionPool({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final String poolKey = '${_questionPoolKey}_${category}_${subtopic}_${difficulty.name}';
    await prefs.remove(poolKey);
  }
  
  /// Get statistics about answered questions
  Future<Map<String, dynamic>> getAnsweredStats() async {
    final answeredQuestions = await getAnsweredQuestions();
    
    final totalAnswered = answeredQuestions.length;
    final correctAnswers = answeredQuestions.where((q) => q.wasCorrect).length;
    final accuracy = totalAnswered > 0 ? (correctAnswers / totalAnswered) * 100 : 0.0;
    
    // Group by difficulty
    final Map<AssessmentDifficulty, int> byDifficulty = {};
    for (final difficulty in AssessmentDifficulty.values) {
      byDifficulty[difficulty] = answeredQuestions
          .where((q) => q.difficulty == difficulty)
          .length;
    }
    
    // Group by category
    final Map<String, int> byCategory = {};
    for (final question in answeredQuestions) {
      byCategory[question.category] = (byCategory[question.category] ?? 0) + 1;
    }
    
    return {
      'totalAnswered': totalAnswered,
      'correctAnswers': correctAnswers,
      'accuracy': accuracy,
      'byDifficulty': byDifficulty.map((k, v) => MapEntry(k.name, v)),
      'byCategory': byCategory,
    };
  }
  
  /// Save answered questions to storage
  Future<void> _saveAnsweredQuestions(List<AnsweredQuestion> questions) async {
    final prefs = await SharedPreferences.getInstance();
    final List<Map<String, dynamic>> questionsList = questions
        .map((q) => q.toJson())
        .toList();
    
    await prefs.setString(_answeredQuestionsKey, jsonEncode(questionsList));
  }
}
