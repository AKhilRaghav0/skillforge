
/// Difficulty levels available for assessments.
enum AssessmentDifficulty { easy, medium, hard }

/// Represents a multiple-choice question.
class MCQQuestion {
  MCQQuestion({
    required this.id,
    required this.stem,
    required this.options,
    required this.correctIndex,
    this.explanation,
    this.tags = const <String>[],
    this.shuffledOptions,
    this.shuffledCorrectIndex,
  }) : assert(options.length == 4, 'MCQQuestion requires exactly 4 options');

  final String id;
  final String stem;
  final List<String> options;
  final int correctIndex;
  final String? explanation;
  final List<String> tags;
  
  // Shuffled version for display
  final List<String>? shuffledOptions;
  final int? shuffledCorrectIndex;

  factory MCQQuestion.fromJson(Map<String, dynamic> json) {
    return MCQQuestion(
      id: json['id'] as String? ?? 'q_${DateTime.now().millisecondsSinceEpoch}_${json.hashCode}',
      stem: json['question'] as String? ?? json['stem'] as String? ?? 'Question not available',
      options: (json['options'] as List?)?.cast<String>() ?? ['Option A', 'Option B', 'Option C', 'Option D'],
      correctIndex: json['correctIndex'] as int? ?? 0,
      explanation: json['explanation'] as String?,
      tags: (json['tags'] as List?)?.cast<String>() ?? const <String>[],
      shuffledOptions: json['shuffledOptions'] != null 
          ? (json['shuffledOptions'] as List).cast<String>()
          : null,
      shuffledCorrectIndex: json['shuffledCorrectIndex'] as int?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'stem': stem,
        'options': options,
        'correctIndex': correctIndex,
        'explanation': explanation,
        'tags': tags,
        'shuffledOptions': shuffledOptions,
        'shuffledCorrectIndex': shuffledCorrectIndex,
      };

  /// Creates a shuffled version of this question
  MCQQuestion shuffle() {
    final List<String> shuffled = List<String>.from(options);
    shuffled.shuffle();
    
    // Find the new index of the correct answer
    final String correctAnswer = options[correctIndex];
    final int newCorrectIndex = shuffled.indexOf(correctAnswer);
    
    return MCQQuestion(
      id: id,
      stem: stem,
      options: options,
      correctIndex: correctIndex,
      explanation: explanation,
      tags: tags,
      shuffledOptions: shuffled,
      shuffledCorrectIndex: newCorrectIndex,
    );
  }

  /// Gets the display options (shuffled if available, otherwise original)
  List<String> get displayOptions => shuffledOptions ?? options;
  
  /// Gets the correct index for display (shuffled if available, otherwise original)
  int get displayCorrectIndex => shuffledCorrectIndex ?? correctIndex;
}

/// Stores a user's answer selection.
class MCQAnswer {
  MCQAnswer({
    required this.questionId,
    required this.selectedIndex,
    required this.isCorrect,
    required this.answeredAtMs,
  });

  final String questionId;
  final int selectedIndex; // -1 for skipped
  final bool isCorrect;
  final int answeredAtMs;
}

/// Tracks answered questions to avoid repetition
class AnsweredQuestion {
  AnsweredQuestion({
    required this.questionId,
    required this.category,
    required this.subtopic,
    required this.difficulty,
    required this.answeredAtMs,
    required this.wasCorrect,
  });

  final String questionId;
  final String category;
  final String subtopic;
  final AssessmentDifficulty difficulty;
  final int answeredAtMs;
  final bool wasCorrect;

  factory AnsweredQuestion.fromJson(Map<String, dynamic> json) {
    return AnsweredQuestion(
      questionId: json['questionId'] as String,
      category: json['category'] as String,
      subtopic: json['subtopic'] as String,
      difficulty: AssessmentDifficulty.values[json['difficulty'] as int],
      answeredAtMs: json['answeredAtMs'] as int,
      wasCorrect: json['wasCorrect'] as bool,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'questionId': questionId,
        'category': category,
        'subtopic': subtopic,
        'difficulty': difficulty.index,
        'answeredAtMs': answeredAtMs,
        'wasCorrect': wasCorrect,
      };
}

/// Represents an assessment session.
class MCQSession {
  MCQSession({
    required this.id,
    required this.category,
    required this.subtopic,
    required this.difficulty,
    required this.questions,
    required this.startedAtMs,
  });

  final String id;
  final String category;
  final String subtopic;
  final AssessmentDifficulty difficulty;
  final List<MCQQuestion> questions;
  final int startedAtMs;

  int? completedAtMs;
  int scorePercent = 0; // 0..100
  List<String> badges = <String>[];
}


