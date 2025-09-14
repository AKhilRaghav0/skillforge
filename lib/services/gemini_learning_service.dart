import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/learning_path.dart';
import '../services/keys.dart';

class GeminiLearningService {
  static final GenerativeModel _model = GenerativeModel(
    model: 'gemini-2.0-flash',
    apiKey: kGeminiApiKey,
    generationConfig: GenerationConfig(
      responseMimeType: 'application/json',
      temperature: 0.4,
    ),
  );

  static Future<LearningPath> generateLearningPath({
    required String selectedPath,
    String? experienceLevel,
    String? timeHorizon,
  }) async {
    try {
      debugPrint('🚀 Generating learning path for: $selectedPath');
      debugPrint('   Experience: $experienceLevel');
      debugPrint('   Time Horizon: $timeHorizon');

      final prompt = _buildPrompt(selectedPath, experienceLevel, timeHorizon);
      
      final response = await _model.generateContent([
        Content.text(prompt),
      ]).timeout(const Duration(seconds: 30));

      debugPrint('✅ Gemini response received');
      debugPrint('Response: ${response.text}');

      if (response.text == null) {
        throw Exception('Empty response from Gemini');
      }

      final jsonData = jsonDecode(response.text!);
      return _parseLearningPath(jsonData, selectedPath);

    } catch (e) {
      debugPrint('❌ Error generating learning path: $e');
      return _createFallbackPath(selectedPath);
    }
  }

  static String _buildPrompt(String selectedPath, String? experienceLevel, String? timeHorizon) {
    final experience = experienceLevel ?? 'Beginner';
    final time = timeHorizon ?? '3 months';
    
    return '''
Generate a comprehensive learning path for "$selectedPath" specialization.

User Profile:
- Experience Level: $experience
- Time Horizon: $time
- Target Specialization: $selectedPath

Please create a structured learning path with the following requirements:

1. **Path Structure**: 8-12 learning steps
2. **Step Types**: Mix of courses, projects, assessments, readings, and practice
3. **Difficulty Progression**: Start with beginner concepts, gradually increase complexity
4. **Time Estimation**: Realistic hours per step based on the time horizon
5. **Prerequisites**: Clear dependencies between steps
6. **Resources**: Include specific learning resources, tools, and platforms

Return a JSON object with this exact structure:
{
  "title": "Complete $selectedPath Learning Path",
  "description": "A comprehensive roadmap to master $selectedPath",
  "category": "$selectedPath",
  "difficulty": "beginner|intermediate|advanced|expert",
  "totalEstimatedHours": 120,
  "steps": [
    {
      "id": "step_1",
      "title": "Step Title",
      "description": "Detailed description of what to learn",
      "type": "course|project|assessment|reading|practice|certification",
      "difficulty": "beginner|intermediate|advanced|expert",
      "estimatedHours": 10,
      "prerequisites": ["step_id_1", "step_id_2"],
      "resources": [
        "Resource 1: https://example.com",
        "Resource 2: Book Title",
        "Resource 3: Tool/Platform"
      ],
      "externalUrl": "https://optional-link.com"
    }
  ]
}

Make sure the path is practical, achievable within the time horizon, and includes hands-on projects and assessments.
''';
  }

  static LearningPath _parseLearningPath(Map<String, dynamic> jsonData, String selectedPath) {
    try {
      // Handle both direct object and nested "path" object
      final pathData = jsonData.containsKey('path') ? jsonData['path'] : jsonData;
      
      final steps = (pathData['steps'] as List<dynamic>?)
          ?.map((step) => LearningStep.fromJson(step))
          .toList() ?? [];

      final totalHours = steps.fold<int>(0, (sum, step) => sum + step.estimatedHours);

      return LearningPath(
        id: 'path_${DateTime.now().millisecondsSinceEpoch}',
        title: pathData['title'] ?? 'Complete $selectedPath Learning Path',
        description: pathData['description'] ?? 'A comprehensive roadmap to master $selectedPath',
        category: pathData['category'] ?? selectedPath,
        difficulty: LearningDifficulty.values.firstWhere(
          (e) => e.name == pathData['difficulty'],
          orElse: () => LearningDifficulty.beginner,
        ),
        totalEstimatedHours: totalHours,
        steps: steps,
        createdAt: DateTime.now(),
      );
    } catch (e) {
      debugPrint('❌ Error parsing learning path: $e');
      return _createFallbackPath(selectedPath);
    }
  }

  static LearningPath _createFallbackPath(String selectedPath) {
    debugPrint('🔄 Creating fallback learning path for: $selectedPath');
    
    return LearningPath(
      id: 'fallback_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Complete $selectedPath Learning Path',
      description: 'A comprehensive roadmap to master $selectedPath',
      category: selectedPath,
      difficulty: LearningDifficulty.beginner,
      totalEstimatedHours: 80,
      steps: [
        LearningStep(
          id: 'step_1',
          title: 'Introduction to $selectedPath',
          description: 'Learn the fundamentals and core concepts',
          type: LearningStepType.course,
          difficulty: LearningDifficulty.beginner,
          estimatedHours: 10,
          resources: ['Online Course: Introduction to $selectedPath'],
        ),
        LearningStep(
          id: 'step_2',
          title: 'Hands-on Practice',
          description: 'Apply your knowledge through practical exercises',
          type: LearningStepType.practice,
          difficulty: LearningDifficulty.beginner,
          estimatedHours: 15,
          prerequisites: ['step_1'],
          resources: ['Practice Platform', 'Tutorial Series'],
        ),
        LearningStep(
          id: 'step_3',
          title: 'Build Your First Project',
          description: 'Create a real-world project to showcase your skills',
          type: LearningStepType.project,
          difficulty: LearningDifficulty.intermediate,
          estimatedHours: 20,
          prerequisites: ['step_1', 'step_2'],
          resources: ['Project Templates', 'Code Repository'],
        ),
        LearningStep(
          id: 'step_4',
          title: 'Assessment & Review',
          description: 'Test your knowledge and identify areas for improvement',
          type: LearningStepType.assessment,
          difficulty: LearningDifficulty.intermediate,
          estimatedHours: 5,
          prerequisites: ['step_3'],
          resources: ['Assessment Platform', 'Peer Review'],
        ),
        LearningStep(
          id: 'step_5',
          title: 'Advanced Concepts',
          description: 'Dive deeper into advanced topics and techniques',
          type: LearningStepType.course,
          difficulty: LearningDifficulty.advanced,
          estimatedHours: 15,
          prerequisites: ['step_4'],
          resources: ['Advanced Course', 'Expert Articles'],
        ),
        LearningStep(
          id: 'step_6',
          title: 'Portfolio Project',
          description: 'Create a comprehensive portfolio piece',
          type: LearningStepType.project,
          difficulty: LearningDifficulty.advanced,
          estimatedHours: 15,
          prerequisites: ['step_5'],
          resources: ['Portfolio Guidelines', 'Showcase Platform'],
        ),
      ],
      createdAt: DateTime.now(),
    );
  }
}
