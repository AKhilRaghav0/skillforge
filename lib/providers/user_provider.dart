import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_data.dart';

class UserProvider extends ChangeNotifier {
  UserData _userData = UserData.empty;
  bool _isLoading = false;
  int _xp = 0;
  int _level = 1;
  int _assessmentsTaken = 0;
  int _bestScore = 0;
  int _lastScore = 0;

  UserData get userData => _userData;
  bool get isLoading => _isLoading;
  bool get isOnboarded => _userData.isOnboarded;
  int get xp => _xp;
  int get level => _level;
  int get assessmentsTaken => _assessmentsTaken;
  int get bestScore => _bestScore;
  int get lastScore => _lastScore;

  Future<void> loadUserData() async {
    debugPrint('📱 Loading user data...');
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataJson = prefs.getString('user_data');
      
      if (userDataJson != null) {
        debugPrint('📄 Found saved user data');
        final userDataMap = json.decode(userDataJson) as Map<String, dynamic>;
        _userData = UserData.fromJson(userDataMap);
        debugPrint('✅ User data loaded: ${_userData.name} (${_userData.isOnboarded ? 'onboarded' : 'not onboarded'})');
      } else {
        debugPrint('📭 No saved user data found');
      }
      _xp = prefs.getInt('xp') ?? 0;
      _level = prefs.getInt('level') ?? 1;
      _assessmentsTaken = prefs.getInt('assessmentsTaken') ?? 0;
      _bestScore = prefs.getInt('bestScore') ?? 0;
      _lastScore = prefs.getInt('lastScore') ?? 0;
    } catch (e) {
      debugPrint('❌ Error loading user data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> saveUserData(UserData userData) async {
    debugPrint('💾 Saving user data for: ${userData.name}');
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataJson = json.encode(userData.toJson());
      await prefs.setString('user_data', userDataJson);
      await prefs.setInt('xp', _xp);
      await prefs.setInt('level', _level);
      await prefs.setInt('assessmentsTaken', _assessmentsTaken);
      await prefs.setInt('bestScore', _bestScore);
      await prefs.setInt('lastScore', _lastScore);
      
      _userData = userData;
      debugPrint('✅ User data saved successfully');
    } catch (e) {
      debugPrint('❌ Error saving user data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addXp(int amount) async {
    _xp += amount;
    // Simple leveling: every 100 XP → next level
    while (_xp >= _level * 100) {
      _xp -= _level * 100;
      _level += 1;
    }
    await saveUserData(_userData);
  }

  Future<void> recordAssessment(int score) async {
    _assessmentsTaken += 1;
    _lastScore = score;
    if (score > _bestScore) _bestScore = score;
    await saveUserData(_userData);
  }

  Future<void> updateUserData(UserData userData) async {
    await saveUserData(userData);
  }

  Future<void> completeOnboarding(UserData userData) async {
    debugPrint('🎉 Completing onboarding for: ${userData.name}');
    final completedUserData = userData.copyWith(isOnboarded: true);
    await saveUserData(completedUserData);
    debugPrint('✅ Onboarding completed successfully');
  }

  Future<void> clearUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_data');
      _userData = UserData.empty;
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing user data: $e');
    }
  }
}
