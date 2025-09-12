import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _notificationsKey = 'notifications_enabled';
  static const String _hapticsKey = 'haptics_enabled';
  static const String _lightModeKey = 'light_mode_enabled';

  bool _notificationsEnabled = true;
  bool _hapticsEnabled = true;
  bool _lightModeEnabled = false;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get lightModeEnabled => _lightModeEnabled;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = prefs.getBool(_notificationsKey) ?? true;
    _hapticsEnabled = prefs.getBool(_hapticsKey) ?? true;
    _lightModeEnabled = prefs.getBool(_lightModeKey) ?? false;
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, enabled);
    notifyListeners();
  }

  Future<void> setHapticsEnabled(bool enabled) async {
    _hapticsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticsKey, enabled);
    notifyListeners();
  }

  Future<void> setLightModeEnabled(bool enabled) async {
    _lightModeEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lightModeKey, enabled);
    notifyListeners();
  }

  Future<void> triggerHaptic() async {
    if (_hapticsEnabled) {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(duration: 50);
      }
    }
  }

  Future<void> triggerSuccessHaptic() async {
    if (_hapticsEnabled) {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(pattern: [0, 100, 50, 100]);
      }
    }
  }

  Future<void> triggerErrorHaptic() async {
    if (_hapticsEnabled) {
      if (await Vibration.hasVibrator() ?? false) {
        Vibration.vibrate(pattern: [0, 200, 100, 200]);
      }
    }
  }
}
