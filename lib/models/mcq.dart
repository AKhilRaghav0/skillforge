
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
  }) : assert(options.length == 4, 'MCQQuestion requires exactly 4 options');

  final String id;
  final String stem;
  final List<String> options;
  final int correctIndex;
  final String? explanation;
  final List<String> tags;

  factory MCQQuestion.fromJson(Map<String, dynamic> json) {
    return MCQQuestion(
      id: json['id'] as String,
      stem: json['stem'] as String,
      options: (json['options'] as List).cast<String>(),
      correctIndex: json['correctIndex'] as int,
      explanation: json['explanation'] as String?,
      tags: (json['tags'] as List?)?.cast<String>() ?? const <String>[],
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'stem': stem,
        'options': options,
        'correctIndex': correctIndex,
        'explanation': explanation,
        'tags': tags,
      };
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


