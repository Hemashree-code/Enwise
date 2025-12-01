import 'package:hive_flutter/hive_flutter.dart';

class BiometricPreference {
  static const String _boxName = 'biometric_preference_box';
  static const String _enabledKey = 'biometric_enabled';

  static Box? _box;

  /// Initialize the preference box
  static Future<void> init() async {
    if (_box == null || !_box!.isOpen) {
      _box = await Hive.openBox(_boxName);
    }
  }

  /// Check if biometric login is enabled
  static bool isBiometricEnabled() {
    try {
      if (_box == null || !_box!.isOpen) {
        return false;
      }
      return _box!.get(_enabledKey, defaultValue: false) as bool;
    } catch (e) {
      print('DEBUG: BiometricPreference - Error reading preference: $e');
      return false;
    }
  }

  /// Enable biometric login
  static Future<void> enableBiometric() async {
    try {
      await init();
      await _box!.put(_enabledKey, true);
      print('DEBUG: BiometricPreference - Biometric enabled');
    } catch (e) {
      print('DEBUG: BiometricPreference - Error enabling biometric: $e');
      rethrow;
    }
  }

  /// Disable biometric login
  static Future<void> disableBiometric() async {
    try {
      await init();
      await _box!.put(_enabledKey, false);
      print('DEBUG: BiometricPreference - Biometric disabled');
    } catch (e) {
      print('DEBUG: BiometricPreference - Error disabling biometric: $e');
      rethrow;
    }
  }

  /// Toggle biometric login
  static Future<void> toggleBiometric() async {
    if (isBiometricEnabled()) {
      await disableBiometric();
    } else {
      await enableBiometric();
    }
  }
}

