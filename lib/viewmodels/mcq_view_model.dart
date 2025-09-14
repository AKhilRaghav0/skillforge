import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/mcq.dart';
import '../services/question_tracking_service.dart';

/// Service interface so we can plug Gemini or a mock.
abstract class AssessmentService {
  Future<List<MCQQuestion>> generateQuestions({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
    required int numQuestions,
  });
}

/// Simple mock service for development and tests.
class MockAssessmentService implements AssessmentService {
  @override
  Future<List<MCQQuestion>> generateQuestions({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
    required int numQuestions,
  }) async {
    return List<MCQQuestion>.generate(numQuestions, (int i) {
      return MCQQuestion(
        id: 'q_${DateTime.now().millisecondsSinceEpoch}_$i',
        stem: '[$category/$subtopic] Sample question ${i + 1}?',
        options: <String>['Option A', 'Option B', 'Option C', 'Option D'],
        correctIndex: i % 4,
        explanation: 'Because this is a mock explanation for item ${i + 1}.',
        tags: <String>[describeEnum(difficulty)],
      );
    });
  }
}

/// ViewModel to drive the MCQ assessment UI and scoring.
class MCQViewModel extends ChangeNotifier {
  MCQViewModel({required AssessmentService service}) : _service = service;

  final AssessmentService _service;

  MCQSession? _session;
  List<MCQAnswer> _answers = <MCQAnswer>[];
  int _currentIndex = 0;
  bool _isLoading = false;
  int _xp = 0;
  int _streak = 0;
  int _lives = 3; // Only used for hard difficulty

  MCQSession? get session => _session;
  List<MCQAnswer> get answers => _answers;
  int get currentIndex => _currentIndex;
  bool get isLoading => _isLoading;
  int get xp => _xp;
  int get streak => _streak;
  int get lives => _lives;

  Future<void> startSession({
    required String category,
    required String subtopic,
    required AssessmentDifficulty difficulty,
    int numQuestions = 20,
  }) async {
    debugPrint('🧭 [MCQ] startSession category=$category subtopic=$subtopic difficulty=${describeEnum(difficulty)} num=$numQuestions');
    _isLoading = true;
    notifyListeners();

    final int t0 = DateTime.now().millisecondsSinceEpoch;
    final List<MCQQuestion> questions = await _service.generateQuestions(
          category: category,
          subtopic: subtopic,
          difficulty: difficulty,
          numQuestions: numQuestions,
        ).catchError((Object e, StackTrace st) {
      debugPrint('❌ [MCQ] generateQuestions failed: $e');
      return <MCQQuestion>[];
    });
    final int elapsedMs = DateTime.now().millisecondsSinceEpoch - t0;
    debugPrint('⏱️  [MCQ] generated ${questions.length} questions in ${elapsedMs}ms');

    // Check if we have valid questions
    if (questions.isEmpty) {
      debugPrint('❌ [MCQ] No questions generated, staying in loading state');
      _isLoading = false;
      notifyListeners();
      return;
    }

    _session = MCQSession(
      id: 's_${DateTime.now().millisecondsSinceEpoch}',
      category: category,
      subtopic: subtopic,
      difficulty: difficulty,
      questions: questions,
      startedAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    _answers = List<MCQAnswer>.filled(
      questions.length,
      MCQAnswer(
        questionId: '',
        selectedIndex: -1,
        isCorrect: false,
        answeredAtMs: 0,
      ),
      growable: false,
    );
    _currentIndex = 0;
    _xp = 0;
    _streak = 0;
    _lives = difficulty == AssessmentDifficulty.hard ? 3 : 9999; // effectively infinite
    _isLoading = false;
    debugPrint('✅ [MCQ] Session created with ${questions.length} questions');
    notifyListeners();
  }

  void selectAnswer(int optionIndex) {
    final MCQSession? s = _session;
    if (s == null) return;
    final MCQQuestion q = s.questions[_currentIndex];
    final bool isCorrect = optionIndex == q.displayCorrectIndex;
    _answers[_currentIndex] = MCQAnswer(
      questionId: q.id,
      selectedIndex: optionIndex,
      isCorrect: isCorrect,
      answeredAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    
    // Track the answered question
    _trackAnsweredQuestion(q, isCorrect);

    // RPG mechanics: streaks, XP, and lives (for hard)
    if (isCorrect) {
      _streak += 1;
      // Base XP 10; small combo bonus after 3+
      _xp += 10 + (_streak >= 3 ? 5 : 0);
    } else {
      _streak = 0;
      if (s.difficulty == AssessmentDifficulty.hard && _lives > 0) {
        _lives -= 1;
      }
    }

    // Auto-finish if out of lives in hard mode
    if (s.difficulty == AssessmentDifficulty.hard && _lives <= 0) {
      completeSession();
    } else {
      notifyListeners();
    }
  }

  bool nextQuestion() {
    if (_session == null) return false;
    if (_currentIndex < _session!.questions.length - 1) {
      _currentIndex += 1;
      notifyListeners();
      return true;
    }
    return false;
  }

  void previousQuestion() {
    if (_currentIndex > 0) {
      _currentIndex -= 1;
      notifyListeners();
    }
  }

  int calculateScorePercent() {
    final MCQSession? s = _session;
    if (s == null) return 0;
    int score = 0;
    for (int i = 0; i < s.questions.length; i++) {
      final bool answered = _answers[i].answeredAtMs != 0;
      if (!answered) continue; // skipped
      score += _answers[i].isCorrect ? 10 : -5; // +10/-5 rule
    }
    score = max(0, min(100, score));
    s.scorePercent = score;
    return score;
  }

  void completeSession() {
    final MCQSession? s = _session;
    if (s == null) return;
    s.completedAtMs = DateTime.now().millisecondsSinceEpoch;
    calculateScorePercent();
    // Assign simple badges
    final List<String> earned = <String>[];
    if (s.scorePercent >= 90) earned.add('Perfect Prep');
    if (_streak >= 5) earned.add('Streak Master');
    if (s.difficulty == AssessmentDifficulty.hard && _lives >= 2) earned.add('Hardcore Survivor');
    s.badges = earned;
    notifyListeners();
  }

  /// Track answered question to avoid repetition
  void _trackAnsweredQuestion(MCQQuestion question, bool isCorrect) {
    if (_session == null) return;
    
    QuestionTrackingService.instance.markQuestionAnswered(
      questionId: question.id,
      category: _session!.category,
      subtopic: _session!.subtopic,
      difficulty: _session!.difficulty,
      wasCorrect: isCorrect,
    );
  }

  // Resets the current session and all tracking state
  void resetSession() {
    debugPrint('🔄 [MCQ] resetSession');
    _session = null;
    _answers = <MCQAnswer>[];
    _currentIndex = 0;
    _isLoading = false;
    _xp = 0;
    _streak = 0;
    _lives = 3;
    notifyListeners();
  }
}


