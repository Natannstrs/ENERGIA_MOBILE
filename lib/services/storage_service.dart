import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Layanan penyimpanan lokal sederhana berbasis SharedPreferences
class StorageService {
  static SharedPreferences? _prefs;

  // Keys
  static const String _keyPlayerName = 'energia_player_name';
  static const String _keyTotalScore = 'energia_total_score';
  static const String _keyCompletedLevels = 'energia_completed_levels';
  static const String _keyEnergySaved = 'energia_energy_saved';
  static const String _keySoundEnabled = 'energia_sound_enabled';
  static const String _keyMusicEnabled = 'energia_music_enabled';
  static const String _keyOnboardingDone = 'energia_onboarding_done';
  static const String _keyTutorialDone = 'energia_tutorial_done';
  static const String _keyTutorialStep = 'energia_tutorial_step';

  /// Inisialisasi SharedPreferences
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // --- Player Name ---
  static Future<bool> savePlayerName(String name) async {
    return await _prefs?.setString(_keyPlayerName, name) ?? false;
  }

  static String getPlayerName() {
    return _prefs?.getString(_keyPlayerName) ?? 'Energy Engineer';
  }

  // --- Total Score ---
  static Future<bool> saveTotalScore(int score) async {
    return await _prefs?.setInt(_keyTotalScore, score) ?? false;
  }

  static int getTotalScore() {
    return _prefs?.getInt(_keyTotalScore) ?? 0;
  }

  // --- Completed Levels ---
  static Future<bool> saveCompletedLevel(int levelId) async {
    final list = getCompletedLevels();
    if (!list.contains(levelId)) {
      list.add(levelId);
      final stringList = list.map((e) => e.toString()).toList();
      return await _prefs?.setStringList(_keyCompletedLevels, stringList) ?? false;
    }
    return true;
  }

  static List<int> getCompletedLevels() {
    final stringList = _prefs?.getStringList(_keyCompletedLevels);
    if (stringList == null) return [];
    return stringList
        .map((e) => int.tryParse(e))
        .whereType<int>()
        .toList();
  }

  // --- Energy Saved (kWh) ---
  static Future<bool> saveEnergySaved(double energy) async {
    return await _prefs?.setDouble(_keyEnergySaved, energy) ?? false;
  }

  static double getEnergySaved() {
    return _prefs?.getDouble(_keyEnergySaved) ?? 0.0;
  }

  // --- Sound & Music Settings ---
  static Future<bool> setSoundEnabled(bool enabled) async {
    return await _prefs?.setBool(_keySoundEnabled, enabled) ?? false;
  }

  static bool isSoundEnabled() {
    return _prefs?.getBool(_keySoundEnabled) ?? true;
  }

  static Future<bool> setMusicEnabled(bool enabled) async {
    return await _prefs?.setBool(_keyMusicEnabled, enabled) ?? false;
  }

  static bool isMusicEnabled() {
    return _prefs?.getBool(_keyMusicEnabled) ?? true;
  }

  // --- Onboarding Status ---
  static Future<bool> setOnboardingCompleted(bool completed) async {
    return await _prefs?.setBool(_keyOnboardingDone, completed) ?? false;
  }

  static bool isOnboardingCompleted() {
    return _prefs?.getBool(_keyOnboardingDone) ?? false;
  }

  // --- Tutorial Status & Progress ---
  static Future<bool> saveTutorialCompleted(bool completed) async {
    return await _prefs?.setBool(_keyTutorialDone, completed) ?? false;
  }

  static bool isTutorialCompleted() {
    return _prefs?.getBool(_keyTutorialDone) ?? false;
  }

  static Future<bool> saveTutorialStep(int step) async {
    return await _prefs?.setInt(_keyTutorialStep, step) ?? false;
  }

  static int getTutorialStep() {
    return _prefs?.getInt(_keyTutorialStep) ?? 1;
  }

  /// Reset progres tutorial (hanya untuk pengujian developer)
  static Future<void> resetTutorial() async {
    await _prefs?.remove(_keyTutorialDone);
    await _prefs?.remove(_keyTutorialStep);
  }

  /// Reset semua progres (menghapus seluruh data tersimpan)
  static Future<bool> resetAll() async {
    return await _prefs?.clear() ?? false;
  }

  /// Hanya untuk keperluan unit testing — paksa reinit SharedPreferences
  @visibleForTesting
  static void resetInstanceForTesting() {
    _prefs = null;
  }
}

