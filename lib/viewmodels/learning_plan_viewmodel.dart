import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/learning_path.dart';
import '../services/gemini_learning_service.dart';

class LearningPlanViewModel extends ChangeNotifier {
  bool _isLoading = false;
  String? _error;
  LearningPath? _currentPath;
  List<LearningPath> _savedPaths = [];
  String? _selectedPath;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  LearningPath? get currentPath => _currentPath;
  List<LearningPath> get savedPaths => _savedPaths;
  String? get selectedPath => _selectedPath;

  // Available learning paths
  static const List<String> availablePaths = [
    'UX Research',
    'UI Design',
    'Interaction Design',
    'Product Design',
    'Service Design',
    'Mobile Development',
    'Web Development',
    'Data Science',
    'Machine Learning',
    'DevOps',
    'Backend Development',
    'Frontend Development',
  ];

  LearningPlanViewModel() {
    _loadSavedPaths();
  }

  Future<void> generateLearningPath({
    required String path,
    String? experienceLevel,
    String? timeHorizon,
  }) async {
    _setLoading(true);
    _error = null;
    _selectedPath = path;

    try {
      debugPrint('🎯 Generating learning path for: $path');
      
      final learningPath = await GeminiLearningService.generateLearningPath(
        selectedPath: path,
        experienceLevel: experienceLevel,
        timeHorizon: timeHorizon,
      );

      _currentPath = learningPath;
      debugPrint('✅ Learning path generated successfully');
      debugPrint('   Title: ${learningPath.title}');
      debugPrint('   Steps: ${learningPath.steps.length}');
      debugPrint('   Total Hours: ${learningPath.totalEstimatedHours}');

      notifyListeners();
    } catch (e) {
      _error = 'Failed to generate learning path: $e';
      debugPrint('❌ Error generating learning path: $e');
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> saveCurrentPath() async {
    if (_currentPath == null) return;

    try {
      _savedPaths.add(_currentPath!);
      await _savePathsToStorage();
      debugPrint('💾 Learning path saved successfully');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to save learning path: $e';
      debugPrint('❌ Error saving learning path: $e');
      notifyListeners();
    }
  }

  Future<void> deletePath(String pathId) async {
    try {
      _savedPaths.removeWhere((path) => path.id == pathId);
      await _savePathsToStorage();
      debugPrint('🗑️ Learning path deleted: $pathId');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to delete learning path: $e';
      debugPrint('❌ Error deleting learning path: $e');
      notifyListeners();
    }
  }

  Future<void> loadPath(String pathId) async {
    try {
      final path = _savedPaths.firstWhere((path) => path.id == pathId);
      _currentPath = path;
      _selectedPath = path.category;
      debugPrint('📂 Learning path loaded: ${path.title}');
      notifyListeners();
    } catch (e) {
      _error = 'Learning path not found: $e';
      debugPrint('❌ Error loading learning path: $e');
      notifyListeners();
    }
  }

  void markStepCompleted(String stepId) {
    if (_currentPath == null) return;

    try {
      final updatedSteps = _currentPath!.steps.map((step) {
        if (step.id == stepId && !step.isCompleted) {
          return step.copyWith(
            isCompleted: true,
            completedAt: DateTime.now(),
          );
        }
        return step;
      }).toList();

      final updatedPath = _currentPath!.copyWith(
        steps: updatedSteps,
        progress: _calculateProgress(updatedSteps),
      );

      _currentPath = updatedPath;
      debugPrint('✅ Step completed: $stepId');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to mark step as completed: $e';
      debugPrint('❌ Error marking step completed: $e');
      notifyListeners();
    }
  }

  void markStepIncomplete(String stepId) {
    if (_currentPath == null) return;

    try {
      final updatedSteps = _currentPath!.steps.map((step) {
        if (step.id == stepId && step.isCompleted) {
          return step.copyWith(
            isCompleted: false,
            completedAt: null,
          );
        }
        return step;
      }).toList();

      final updatedPath = _currentPath!.copyWith(
        steps: updatedSteps,
        progress: _calculateProgress(updatedSteps),
      );

      _currentPath = updatedPath;
      debugPrint('↩️ Step marked incomplete: $stepId');
      notifyListeners();
    } catch (e) {
      _error = 'Failed to mark step as incomplete: $e';
      debugPrint('❌ Error marking step incomplete: $e');
      notifyListeners();
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  void setSelectedPath(String path) {
    _selectedPath = path;
    notifyListeners();
  }

  void clearCurrentPath() {
    _currentPath = null;
    _selectedPath = null;
    notifyListeners();
  }

  double _calculateProgress(List<LearningStep> steps) {
    if (steps.isEmpty) return 0.0;
    final completedSteps = steps.where((step) => step.isCompleted).length;
    return completedSteps / steps.length;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> _loadSavedPaths() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pathsJson = prefs.getString('saved_learning_paths');
      
      if (pathsJson != null) {
        final List<dynamic> pathsList = jsonDecode(pathsJson);
        _savedPaths = pathsList
            .map((pathJson) => LearningPath.fromJson(pathJson))
            .toList();
        debugPrint('📂 Loaded ${_savedPaths.length} saved learning paths');
      }
    } catch (e) {
      debugPrint('❌ Error loading saved paths: $e');
    }
  }

  Future<void> _savePathsToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final pathsJson = jsonEncode(
        _savedPaths.map((path) => path.toJson()).toList(),
      );
      await prefs.setString('saved_learning_paths', pathsJson);
      debugPrint('💾 Saved ${_savedPaths.length} learning paths to storage');
    } catch (e) {
      debugPrint('❌ Error saving paths to storage: $e');
    }
  }

  @override
  void dispose() {
    super.dispose();
  }
}
