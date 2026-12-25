import 'dart:math';
import 'package:flutter/material.dart';
import '../models/building.dart';
import '../models/building_type.dart';
import '../services/storage_service.dart';
import 'tutorial_action.dart';
import 'tutorial_data.dart';
import 'tutorial_step.dart';
import 'tutorial_target_registry.dart';

/// Controller state management untuk Mandatory Interactive In-Game Tutorial ENERGIA
class TutorialManager extends ChangeNotifier {
  int _currentStepIndex = 0;
  bool _isCompleted = false;
  bool _showHint = false;
  String? _feedbackMessage;
  String? _errorMessage;

  // State untuk dynamic target & substep
  BuildingType? _selectedTool;

  TutorialManager() {
    _loadSavedProgress();
  }

  int get currentStepIndex => _currentStepIndex;
  int get currentStepNumber => _currentStepIndex + 1;
  int get totalSteps => TutorialData.steps.length;
  double get progressPercent => (_currentStepIndex + 1) / totalSteps;
  bool get isCompleted => _isCompleted;
  bool get showHint => _showHint;
  String? get feedbackMessage => _feedbackMessage;
  String? get errorMessage => _errorMessage;
  BuildingType? get selectedTool => _selectedTool;

  TutorialStepData get currentStep => TutorialData.steps[_currentStepIndex];

  /// Memuat progres tutorial yang tersimpan di storage lokal (SharedPreferences)
  void _loadSavedProgress() {
    _isCompleted = StorageService.isTutorialCompleted();
    if (!_isCompleted) {
      final savedStep = StorageService.getTutorialStep();
      if (savedStep >= 1 && savedStep <= TutorialData.steps.length) {
        _currentStepIndex = savedStep - 1;
      }
    } else {
      _currentStepIndex = TutorialData.steps.length - 1;
    }
  }

  /// Memperbarui alat bangunan yang sedang aktif dipilih pemain
  void updateSelectedTool(BuildingType? tool) {
    if (_selectedTool == tool) return;
    _selectedTool = tool;
    notifyListeners();
  }

  /// Apakah saat ini berada di substep penempatan di peta (setelah alat dipilih)
  bool get isPlacementSubstep {
    final step = currentStep;
    if (step.placementTargetId == null) return false;

    switch (step.number) {
      case 3:
        return _selectedTool == BuildingType.residentialHouse;
      case 4:
        return _selectedTool == BuildingType.solarPanel;
      case 6:
        return _selectedTool == BuildingType.substation || _selectedTool == BuildingType.powerLine;
      case 8:
        return _selectedTool == BuildingType.batteryStorage;
      default:
        return false;
    }
  }

  /// Mendapatkan target visual aktif saat ini (dinamis mengikuti substep)
  TutorialTargetId get activeTargetId {
    if (_isCompleted) return TutorialTargetId.none;
    if (isPlacementSubstep) {
      return currentStep.placementTargetId!;
    }
    return currentStep.targetId;
  }

  /// Teks instruksi aktif (berubah dinamis antara memilih tombol vs menaruh di peta)
  String get activeInstruction {
    if (isPlacementSubstep && currentStep.placementInstruction != null) {
      return currentStep.placementInstruction!;
    }
    return currentStep.instruction;
  }

  /// Label penunjuk visual (badge pada panah spotlight)
  String get activeTargetLabel {
    if (isPlacementSubstep) {
      return 'TEMPATKAN DI SINI';
    }
    return currentStep.targetLabel;
  }

  /// Koordinat petak yang disarankan untuk langkah aktif
  Point<int>? get activeSuggestedTile => currentStep.suggestedTile;

  /// Daftar bangunan yang diizinkan untuk dipilih sesuai Progressive Interaction Lock
  Set<BuildingType> get allowedToolsForCurrentStep {
    switch (currentStep.number) {
      case 1:
      case 2:
        return const {};
      case 3:
        return const {BuildingType.residentialHouse};
      case 4:
        return const {BuildingType.solarPanel};
      case 5:
        return const {};
      case 6:
        return const {BuildingType.powerLine, BuildingType.substation};
      case 7:
        return const {};
      case 8:
        return const {BuildingType.batteryStorage};
      case 9:
        return const {
          BuildingType.residentialHouse,
          BuildingType.solarPanel,
          BuildingType.windTurbine,
          BuildingType.batteryStorage,
          BuildingType.powerLine,
          BuildingType.substation,
          BuildingType.road,
        };
      default:
        return const {};
    }
  }

  /// Memeriksa apakah suatu tipe bangunan diizinkan pada tahap saat ini
  bool isToolAllowed(BuildingType? type) {
    if (type == null) return true; // Deselect / Hapus alat selalu diizinkan
    return allowedToolsForCurrentStep.contains(type);
  }

  /// Memeriksa apakah interaksi tap petak diizinkan
  bool get isTileTappingAllowed => currentStep.number >= 2;

  /// Memeriksa apakah membuka info panel diizinkan
  bool get isInfoInspectionAllowed => currentStep.number >= 5;

  /// Menampilkan pesan peringatan jika pemain mencoba aksi yang masih terkunci
  void notifyLockedAction(String actionDescription) {
    _errorMessage = 'Terkunci! $actionDescription belum diizinkan pada tahap ini.';
    _feedbackMessage = null;
    notifyListeners();
  }

  /// Memicu validasi Tantangan Final (Step 9) secara eksplisit oleh pemain
  void triggerFinalChallengeCheck({
    required List<Building> buildings,
    required double batteryCapacity,
    required double totalProductionKw,
    required double totalConsumptionKw,
  }) {
    if (currentStep.number != 9) return;
    handleAction(
      action: TutorialAction.finalChallengeMet,
      payload: null,
      buildings: buildings,
      batteryCapacity: batteryCapacity,
      totalProductionKw: totalProductionKw,
      totalConsumptionKw: totalConsumptionKw,
    );
  }

  /// Menerima dan memvalidasi event nyata dari gameplay simulasi
  void handleAction({
    required TutorialAction action,
    dynamic payload,
    required List<Building> buildings,
    required double batteryCapacity,
    required double totalProductionKw,
    required double totalConsumptionKw,
  }) {
    if (_isCompleted) return;

    final step = currentStep;
    bool isValid = false;

    switch (step.number) {
      case 1:
        // TAHAP 1: Navigasi kamera (drag atau zoom)
        if (action == TutorialAction.cameraMoved || action == TutorialAction.cameraZoomed) {
          isValid = true;
        }
        break;

      case 2:
        // TAHAP 2: Ketuk petak peta
        if (action == TutorialAction.tileSelected) {
          isValid = true;
        }
        break;

      case 3:
        // TAHAP 3: Membangun Rumah Warga
        if (action == TutorialAction.buildingPlaced &&
            payload is Building &&
            payload.type == BuildingType.residentialHouse) {
          isValid = true;
        }
        break;

      case 4:
        // TAHAP 4: Membangun Panel Surya
        if (action == TutorialAction.buildingPlaced &&
            payload is Building &&
            payload.type == BuildingType.solarPanel) {
          isValid = true;
        }
        break;

      case 5:
        // TAHAP 5: Membuka Panel Informasi Bangunan Pembangkit
        if (action == TutorialAction.buildingInfoOpened &&
            payload is Building &&
            (payload.type == BuildingType.solarPanel || payload.type.isProducer)) {
          isValid = true;
        }
        break;

      case 6:
        // TAHAP 6: Menghubungkan jaringan listrik
        if (action == TutorialAction.powerGridConnected) {
          final consumers = buildings.where((b) => b.type.isConsumer).toList();
          final hasPoweredConsumer = consumers.any((b) => b.isPowered);
          if (hasPoweredConsumer) {
            isValid = true;
          } else {
            _errorMessage = 'Rumah belum terhubung ke jaringan. Tambahkan Gardu Induk atau Kabel Listrik di antara Panel Surya dan Rumah.';
            _feedbackMessage = null;
            notifyListeners();
          }
        }
        break;

      case 7:
        // TAHAP 7: Memeriksa HUD — hanya dari tombol konfirmasi manual "Paham & Lanjut"
        if (action == TutorialAction.energyDashboardInspected) {
          isValid = true;
        }
        break;

      case 8:
        // TAHAP 8: Memasang Baterai ESS
        if (action == TutorialAction.batteryPlaced &&
            payload is Building &&
            payload.type == BuildingType.batteryStorage) {
          isValid = true;
        }
        break;

      case 9:
        // TAHAP 9: Tantangan Final
        if (action == TutorialAction.finalChallengeMet) {
          final hasHouse = buildings.any((b) => b.type == BuildingType.residentialHouse);
          final hasProducer = buildings.any((b) => b.type.isProducer && b.currentProductionKw > 0);
          final consumersList = buildings.where((b) => b.type.isConsumer).toList();
          final allPowered = consumersList.isNotEmpty && consumersList.every((b) => b.isPowered);
          final hasBattery = batteryCapacity >= 20.0;
          final noDeficit = totalProductionKw >= totalConsumptionKw;

          if (hasHouse && hasProducer && allPowered && hasBattery && noDeficit) {
            isValid = true;
          } else {
            final issues = <String>[];
            if (!hasHouse) issues.add('Rumah belum ada');
            if (!hasProducer) issues.add('Pembangkit belum aktif');
            if (!allPowered) issues.add('ada bangunan belum teraliri listrik');
            if (!hasBattery) issues.add('baterai cadangan belum cukup (min 20 kWh)');
            if (!noDeficit) issues.add('produksi masih kurang dari konsumsi');
            _errorMessage = 'Kondisi belum terpenuhi: ${issues.join('; ')}.';
            _feedbackMessage = null;
            notifyListeners();
          }
        }
        break;
    }

    if (isValid) {
      _errorMessage = null;
      _feedbackMessage = step.successMessage;
      _advanceNextStep();
    }
  }

  void _advanceNextStep() {
    if (_currentStepIndex < TutorialData.steps.length - 1) {
      _currentStepIndex++;
      _showHint = false;
      _selectedTool = null;
      StorageService.saveTutorialStep(_currentStepIndex + 1);
      notifyListeners();

      // Auto scroll toolbar jika langkah baru menargetkan tombol di toolbar
      final nextTarget = activeTargetId;
      if (nextTarget == TutorialTargetId.residentialHouseButton ||
          nextTarget == TutorialTargetId.solarPanelButton ||
          nextTarget == TutorialTargetId.substationButton ||
          nextTarget == TutorialTargetId.powerLineButton ||
          nextTarget == TutorialTargetId.batteryStorageButton) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          TutorialTargetRegistry.instance.scrollToTarget(nextTarget);
        });
      }
    } else {
      completeTutorial();
    }
  }

  /// Mengaktifkan atau menyembunyikan petunjuk langkah
  void toggleHint() {
    _showHint = !_showHint;
    notifyListeners();
  }

  /// Menandai seluruh tutorial selesai dan membuka Free Play secara permanen
  Future<void> completeTutorial() async {
    _isCompleted = true;
    _feedbackMessage = 'Selamat! Seluruh tahapan tutorial wajib telah berhasil diselesaikan!';
    _errorMessage = null;
    await StorageService.saveTutorialCompleted(true);
    await StorageService.saveTutorialStep(TutorialData.steps.length);
    notifyListeners();
  }

  /// Reset progres tutorial (hanya untuk pengujian developer)
  Future<void> resetForTesting() async {
    _currentStepIndex = 0;
    _isCompleted = false;
    _showHint = false;
    _feedbackMessage = null;
    _errorMessage = null;
    _selectedTool = null;
    await StorageService.resetTutorial();
    notifyListeners();
  }

  /// Restart tutorial untuk pemain (dari TutorialCompletionScreen setelah selesai)
  void restartTutorial() {
    _currentStepIndex = 0;
    _isCompleted = false;
    _showHint = false;
    _feedbackMessage = null;
    _errorMessage = null;
    _selectedTool = null;
    StorageService.saveTutorialStep(1);
    StorageService.saveTutorialCompleted(false);
    notifyListeners();
  }

  /// Method pembantu untuk developer/unit test saja
  @visibleForTesting
  void testAdvanceStep() {
    _advanceNextStep();
  }

  /// Alias untuk testAdvanceStep — dipertahankan agar unit test yang ada tetap kompilasi
  @visibleForTesting
  void skipCurrentStep() {
    _advanceNextStep();
  }
}
