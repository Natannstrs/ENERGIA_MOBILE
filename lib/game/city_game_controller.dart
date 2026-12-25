import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/building.dart';
import '../models/building_type.dart';
import '../models/city_state.dart';
import '../models/weather_state.dart';
import '../models/mission.dart';
import '../data/building_catalog.dart';
import '../game/world/city_map.dart';
import '../systems/energy_system.dart';
import '../systems/power_grid_system.dart';
import '../tutorial/tutorial_action.dart';

/// Controller utama simulasi kota & microgrid ENERGIA (ChangeNotifier Provider)
class CityGameController extends ChangeNotifier {
  final Mission _mission;
  Mission get mission => _mission;
  final bool isTutorial;
  void Function(TutorialAction action, dynamic payload)? onTutorialAction;
  bool Function(BuildingType? type)? isToolAllowedCheck;
  bool Function()? isTileSelectionAllowedCheck;
  void Function(String action)? onLockedActionAttempted;

  CityGameController({
    required Mission mission,
    this.isTutorial = false,
    this.onTutorialAction,
    this.isToolAllowedCheck,
    this.isTileSelectionAllowedCheck,
    this.onLockedActionAttempted,
  // ignore: prefer_initializing_formals
  }) : _mission = mission {
    _init();
  }

  late CityMap _cityMap;
  CityMap get cityMap => _cityMap;

  late CityState _cityState;
  CityState get cityState => _cityState;

  BuildingType? _selectedTool;
  BuildingType? get selectedTool => _selectedTool;

  Building? _selectedBuilding;
  Building? get selectedBuilding => _selectedBuilding;

  bool _missionComplete = false;
  bool get missionComplete => _missionComplete;

  double _batteryStored = 0.0;
  Timer? _simulationTimer;
  int _buildingIdCounter = 0;

  // Camera state
  double cameraX = 0.0;
  double cameraY = 0.0;
  double zoom = 1.0;
  static const double minZoom = 0.5;
  static const double maxZoom = 2.5;

  int get zoomPercentage => (zoom * 100).round();

  void _init() {
    _cityMap = CityMap(width: 20, height: 20, missionId: _mission.id);
    _cityState = CityState(
      missionId: _mission.id,
      cityName: _mission.subtitle.isNotEmpty ? _mission.subtitle : 'Kota ENERGIA',
      money: _mission.startingBudget,
    );

    _spawnMissionScenario();
    _recalculate();
    _startSimulation();
  }

  /// Menempatkan bangunan awal skenario studi kasus riil
  void _spawnMissionScenario() {
    final scenarioBuildings = <Building>[];

    void addPreset(BuildingType type, int x, int y) {
      _buildingIdCounter++;
      final id = 'init_$_buildingIdCounter';
      final b = BuildingCatalog.create(
        type: type,
        id: id,
        gridX: x,
        gridY: y,
      );
      _cityMap.occupy(x, y, id);
      scenarioBuildings.add(b);
    }

    if (_mission.id == 0) {
      // Skenario Tutorial: Lahan terbuka bersih siap bangun
      addPreset(BuildingType.tree, 5, 5);
      addPreset(BuildingType.tree, 13, 12);
    } else if (_mission.id == 1) {
      // Level 1: Desa Sukamaju (3 rumah warga + 1 Puskesmas Pembantu)
      addPreset(BuildingType.residentialHouse, 7, 7);
      addPreset(BuildingType.residentialHouse, 8, 7);
      addPreset(BuildingType.residentialHouse, 7, 9);
      addPreset(BuildingType.publicFacility, 9, 8); // Puskesmas Pembantu
      // Pepohonan asri pedesaan (di atas lahan rumput hijau, bukan di tengah jalan)
      addPreset(BuildingType.tree, 6, 6);
      addPreset(BuildingType.tree, 8, 6);
      addPreset(BuildingType.tree, 9, 6);
    } else if (_mission.id == 2) {
      // Level 2: Pesisir Pulau Semau (4 rumah nelayan + 1 Cold Storage Ikan)
      addPreset(BuildingType.residentialHouse, 7, 6);
      addPreset(BuildingType.residentialHouse, 8, 6);
      addPreset(BuildingType.residentialHouse, 7, 8);
      addPreset(BuildingType.residentialHouse, 8, 8);
      addPreset(BuildingType.factory, 11, 7); // Fasilitas Cold Storage Ikan
      addPreset(BuildingType.tree, 6, 5);
      addPreset(BuildingType.tree, 12, 6);
    } else if (_mission.id == 3) {
      // Level 3: Kawasan Industri Citarum (2 Pabrik Manufaktur + 1 Fasilitas Publik)
      addPreset(BuildingType.factory, 7, 6);
      addPreset(BuildingType.factory, 8, 8);
      addPreset(BuildingType.publicFacility, 11, 6);
      addPreset(BuildingType.residentialHouse, 12, 8);
      addPreset(BuildingType.residentialHouse, 13, 8);
      addPreset(BuildingType.tree, 6, 8);
      addPreset(BuildingType.tree, 14, 7);
    } else if (_mission.id == 4) {
      // Level 4: Smart Campus IKN (Asrama, Lab Riset, Rektorat)
      addPreset(BuildingType.residentialHouse, 7, 6);
      addPreset(BuildingType.residentialHouse, 8, 6);
      addPreset(BuildingType.publicFacility, 7, 8); // Lab Riset Energi
      addPreset(BuildingType.publicFacility, 11, 7); // Rektorat
      addPreset(BuildingType.factory, 12, 8); // Pusat Data & Komputasi
      addPreset(BuildingType.tree, 6, 7);
      addPreset(BuildingType.tree, 8, 9);
    } else {
      // Level 5: Eco-Metropolis Natuna (RSUD, Hunian, Pusat Industri)
      addPreset(BuildingType.residentialHouse, 6, 6);
      addPreset(BuildingType.residentialHouse, 7, 6);
      addPreset(BuildingType.residentialHouse, 6, 8);
      addPreset(BuildingType.residentialHouse, 7, 8);
      addPreset(BuildingType.publicFacility, 11, 6); // RSUD Darurat
      addPreset(BuildingType.publicFacility, 11, 8); // Pusat Mitigasi Bencana
      addPreset(BuildingType.factory, 13, 7); // Pengolahan Air Bersih
      addPreset(BuildingType.tree, 8, 7);
      addPreset(BuildingType.tree, 12, 7);
    }

    _cityState = _cityState.copyWith(buildings: scenarioBuildings);
  }

  // ──────────────────────────────────────────────
  // Tool selection
  // ──────────────────────────────────────────────

  void selectTool(BuildingType? type) {
    if (isTutorial && type != null && isToolAllowedCheck != null) {
      if (!isToolAllowedCheck!(type)) {
        onLockedActionAttempted?.call(type.displayName);
        return;
      }
    }
    _selectedTool = type;
    _selectedBuilding = null;
    if (type != null) {
      onTutorialAction?.call(TutorialAction.toolSelected, type);
    }
    notifyListeners();
  }

  // ──────────────────────────────────────────────
  // Tile tapped
  // ──────────────────────────────────────────────

  void onTileTapped(int gridX, int gridY) {
    final tile = _cityMap.getTile(gridX, gridY);
    if (tile == null) return;

    if (isTutorial && isTileSelectionAllowedCheck != null && !isTileSelectionAllowedCheck!()) {
      onLockedActionAttempted?.call('Memilih petak lahan');
      return;
    }

    onTutorialAction?.call(TutorialAction.tileSelected, Point(gridX, gridY));

    // Jika ada bangunan di sini → pilih bangunan untuk melihat info
    if (tile.occupied && tile.buildingId != null) {
      _selectedBuilding = _cityState.buildings.cast<Building?>().firstWhere(
            (b) => b?.id == tile.buildingId,
            orElse: () => null,
          );
      _selectedTool = null;
      if (_selectedBuilding != null) {
        onTutorialAction?.call(TutorialAction.buildingInfoOpened, _selectedBuilding);
      }
      notifyListeners();
      return;
    }

    // Jika ada alat terpilih & tile kosong buildable
    if (_selectedTool != null && tile.isBuildable) {
      if (isTutorial && isToolAllowedCheck != null && !isToolAllowedCheck!(_selectedTool)) {
        onLockedActionAttempted?.call(_selectedTool!.displayName);
        return;
      }
      _placeBuilding(gridX, gridY);
    } else {
      if (_selectedTool != null && tile.terrain == TerrainType.road) {
        onLockedActionAttempted?.call('Membangun objek di tengah jalan raya');
      }
      _selectedBuilding = null;
      notifyListeners();
    }
  }

  void _placeBuilding(int gridX, int gridY) {
    final type = _selectedTool!;
    final cost = BuildingCatalog.getBuildCost(type);

    if (!_cityState.canAfford(cost)) return;

    _buildingIdCounter++;
    final id = 'b_$_buildingIdCounter';

    final building = BuildingCatalog.create(
      type: type,
      id: id,
      gridX: gridX,
      gridY: gridY,
    );

    _cityMap.occupy(gridX, gridY, id);
    if (type == BuildingType.road) {
      final t = _cityMap.getTile(gridX, gridY);
      if (t != null) t.terrain = TerrainType.road;
    }
    _cityState = _cityState.addBuilding(building);
    _selectedBuilding = building;
    _recalculate();
    _checkMission();

    onTutorialAction?.call(TutorialAction.buildingPlaced, building);
    if (type == BuildingType.batteryStorage) {
      onTutorialAction?.call(TutorialAction.batteryPlaced, building);
    }

    // Jika bangunan jaringan (kabel/gardu), cek apakah ada consumer yang sekarang terhubung
    // dan kirim event powerGridConnected agar step 6 dapat divalidasi oleh pemain
    if (type == BuildingType.powerLine || type == BuildingType.substation) {
      onTutorialAction?.call(TutorialAction.powerGridConnected, building);
    }

    notifyListeners();
  }

  // ──────────────────────────────────────────────
  // Remove selected building
  // ──────────────────────────────────────────────

  void removeSelectedBuilding() {
    if (_selectedBuilding == null) return;
    final b = _selectedBuilding!;
    _cityMap.vacate(b.gridX, b.gridY);
    _cityState = _cityState.removeBuilding(b.id);
    _selectedBuilding = null;
    _recalculate();
    notifyListeners();
  }

  // ──────────────────────────────────────────────
  // Recalculate energy & grid
  // ──────────────────────────────────────────────

  void _recalculate() {
    // 1. Update konektivitas jaringan transmisi listrik
    final updated = PowerGridSystem.updateConnectivity(
      List<Building>.from(_cityState.buildings),
      _cityMap.width,
      _cityMap.height,
    );

    // 2. Update produksi per pembangkit berdasarkan cuaca riil
    for (final b in updated) {
      b.currentProductionKw =
          EnergySystem.calculateProduction(b, _cityState.weather);
    }

    // 3. Kalkulasi agregat energi
    final energy = EnergySystem.calculateEnergyState(
      buildings: updated,
      weather: _cityState.weather,
      currentBatteryStored: _batteryStored,
    );

    // 4. Update status pengisian/pengosongan baterai ESS
    final surplus = energy.totalProductionKw - energy.totalConsumptionKw;
    if (surplus > 0) {
      _batteryStored =
          (_batteryStored + surplus * 0.95).clamp(0.0, energy.batteryMaxKwh);
    } else if (surplus < 0 && _batteryStored > 0) {
      _batteryStored =
          (_batteryStored + surplus / 0.95).clamp(0.0, energy.batteryMaxKwh);
    }

    _cityState = _cityState.copyWith(
      buildings: updated,
      energyState: energy,
      population: _cityState.calculatedPopulation,
    );

  }

  // ──────────────────────────────────────────────
  // Verifikasi Kemenangan Misi Realistis
  // ──────────────────────────────────────────────

  void _checkMission() {
    if (_missionComplete) return;

    final es = _cityState.energyState;
    final targetProductionMet = es.totalProductionKw >= _mission.energyTarget;
    final storageMet = es.batteryMaxKwh >= _mission.minStorageKwh;
    final noDeficit = !es.isDeficit;

    // Verifikasi seluruh konsumen (rumah, fasilitas, pabrik) bertenaga
    final consumers = _cityState.buildings.where((b) => b.type.isConsumer).toList();
    final allConsumersPowered = consumers.isNotEmpty && consumers.every((b) => b.isPowered);

    final gridCoverageMet = !_mission.requireAllPowered || allConsumersPowered;

    // Misi tercapai jika seluruh kriteria rekayasa terpenuhi
    if (targetProductionMet && storageMet && noDeficit && gridCoverageMet) {
      _missionComplete = true;
      notifyListeners();
    }
  }

  // ──────────────────────────────────────────────
  // Simulasi Waktu & Cuaca
  // ──────────────────────────────────────────────

  void _startSimulation() {
    _simulationTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _tick();
    });
  }

  void _tick() {
    int newHour = (_cityState.hour + 1) % 24;
    int newDay = _cityState.day + (newHour == 0 ? 1 : 0);

    // Ganti cuaca setiap 6 jam simulasi
    WeatherState newWeather = _cityState.weather;
    if (newHour % 6 == 0) {
      newWeather = _randomWeather();
    }

    // Biaya perawatan berkala infrastruktur
    int maintenance = _cityState.buildings
        .fold(0, (sum, b) => sum + b.maintenanceCostPerHour);
    int newMoney = _cityState.money - maintenance;

    _cityState = _cityState.copyWith(
      hour: newHour,
      day: newDay,
      money: newMoney.clamp(0, 999999),
      weather: newWeather,
    );

    _recalculate();
    _checkMission();
    notifyListeners();
  }

  WeatherState _randomWeather() {
    final types = WeatherType.values;
    final rng = Random();
    return WeatherState.fromType(types[rng.nextInt(types.length)]);
  }

  // ──────────────────────────────────────────────
  // Camera controls dengan batasan rapi (clamped)
  // ──────────────────────────────────────────────

  void panCamera(double dx, double dy) {
    cameraX = (cameraX + dx).clamp(-600.0, 600.0);
    cameraY = (cameraY + dy).clamp(-400.0, 450.0);
    onTutorialAction?.call(TutorialAction.cameraMoved, Offset(dx, dy));
    notifyListeners();
  }

  void adjustZoom(double factor, Offset focalPoint) {
    final newZoom = (zoom * factor).clamp(minZoom, maxZoom);
    cameraX = (focalPoint.dx - (focalPoint.dx - cameraX) * (newZoom / zoom))
        .clamp(-600.0, 600.0);
    cameraY = (focalPoint.dy - (focalPoint.dy - cameraY) * (newZoom / zoom))
        .clamp(-400.0, 450.0);
    zoom = newZoom;
    onTutorialAction?.call(TutorialAction.cameraZoomed, zoom);
    notifyListeners();
  }

  /// Perbesar tampilan kamera (Zoom In)
  void zoomIn({double step = 0.25}) {
    final target = (zoom + step).clamp(minZoom, maxZoom);
    if ((target - zoom).abs() > 0.001) {
      zoom = target;
      onTutorialAction?.call(TutorialAction.cameraZoomed, zoom);
      notifyListeners();
    }
  }

  /// Perkecil tampilan kamera (Zoom Out)
  void zoomOut({double step = 0.25}) {
    final target = (zoom - step).clamp(minZoom, maxZoom);
    if ((target - zoom).abs() > 0.001) {
      zoom = target;
      onTutorialAction?.call(TutorialAction.cameraZoomed, zoom);
      notifyListeners();
    }
  }

  /// Atur nilai zoom langsung
  void setZoom(double newZoom) {
    zoom = newZoom.clamp(minZoom, maxZoom);
    onTutorialAction?.call(TutorialAction.cameraZoomed, zoom);
    notifyListeners();
  }

  void resetCamera() {
    cameraX = 0;
    cameraY = 0;
    zoom = 1.0;
    notifyListeners();
  }

  @override
  void dispose() {
    _simulationTimer?.cancel();
    super.dispose();
  }
}
