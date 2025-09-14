
enum LearningStepType {
  course,
  project,
  assessment,
  reading,
  practice,
  certification,
}

enum LearningDifficulty {
  beginner,
  intermediate,
  advanced,
  expert,
}

class LearningStep {
  final String id;
  final String title;
  final String description;
  final LearningStepType type;
  final LearningDifficulty difficulty;
  final int estimatedHours;
  final List<String> prerequisites;
  final List<String> resources;
  final String? externalUrl;
  final bool isCompleted;
  final DateTime? completedAt;

  const LearningStep({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.difficulty,
    required this.estimatedHours,
    this.prerequisites = const [],
    this.resources = const [],
    this.externalUrl,
    this.isCompleted = false,
    this.completedAt,
  });

  LearningStep copyWith({
    String? id,
    String? title,
    String? description,
    LearningStepType? type,
    LearningDifficulty? difficulty,
    int? estimatedHours,
    List<String>? prerequisites,
    List<String>? resources,
    String? externalUrl,
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return LearningStep(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      difficulty: difficulty ?? this.difficulty,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      prerequisites: prerequisites ?? this.prerequisites,
      resources: resources ?? this.resources,
      externalUrl: externalUrl ?? this.externalUrl,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'type': type.name,
      'difficulty': difficulty.name,
      'estimatedHours': estimatedHours,
      'prerequisites': prerequisites,
      'resources': resources,
      'externalUrl': externalUrl,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory LearningStep.fromJson(Map<String, dynamic> json) {
    return LearningStep(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: LearningStepType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => LearningStepType.course,
      ),
      difficulty: LearningDifficulty.values.firstWhere(
        (e) => e.name == json['difficulty'],
        orElse: () => LearningDifficulty.beginner,
      ),
      estimatedHours: json['estimatedHours'] ?? 0,
      prerequisites: List<String>.from(json['prerequisites'] ?? []),
      resources: List<String>.from(json['resources'] ?? []),
      externalUrl: json['externalUrl'],
      isCompleted: json['isCompleted'] ?? false,
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt']) 
          : null,
    );
  }
}

class LearningPath {
  final String id;
  final String title;
  final String description;
  final String category;
  final LearningDifficulty difficulty;
  final int totalEstimatedHours;
  final List<LearningStep> steps;
  final DateTime createdAt;
  final DateTime? completedAt;
  final double progress; // 0.0 to 1.0

  const LearningPath({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.totalEstimatedHours,
    required this.steps,
    required this.createdAt,
    this.completedAt,
    this.progress = 0.0,
  });

  LearningPath copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    LearningDifficulty? difficulty,
    int? totalEstimatedHours,
    List<LearningStep>? steps,
    DateTime? createdAt,
    DateTime? completedAt,
    double? progress,
  }) {
    return LearningPath(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      totalEstimatedHours: totalEstimatedHours ?? this.totalEstimatedHours,
      steps: steps ?? this.steps,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      progress: progress ?? this.progress,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'difficulty': difficulty.name,
      'totalEstimatedHours': totalEstimatedHours,
      'steps': steps.map((step) => step.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'progress': progress,
    };
  }

  factory LearningPath.fromJson(Map<String, dynamic> json) {
    return LearningPath(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      difficulty: LearningDifficulty.values.firstWhere(
        (e) => e.name == json['difficulty'],
        orElse: () => LearningDifficulty.beginner,
      ),
      totalEstimatedHours: json['totalEstimatedHours'] ?? 0,
      steps: (json['steps'] as List<dynamic>?)
          ?.map((step) => LearningStep.fromJson(step))
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt']),
      completedAt: json['completedAt'] != null 
          ? DateTime.parse(json['completedAt']) 
          : null,
      progress: (json['progress'] ?? 0.0).toDouble(),
    );
  }

  // Helper methods
  int get completedSteps => steps.where((step) => step.isCompleted).length;
  int get totalSteps => steps.length;
  bool get isCompleted => progress >= 1.0;
  
  double calculateProgress() {
    if (steps.isEmpty) return 0.0;
    return completedSteps / totalSteps;
  }
}
