import '../models/building.dart';
import '../models/building_type.dart';

/// Katalog semua spesifikasi bangunan yang tersedia
class BuildingCatalog {
  BuildingCatalog._();

  /// Buat instance Building dari tipe dengan ID dan posisi tertentu
  static Building create({
    required BuildingType type,
    required String id,
    required int gridX,
    required int gridY,
  }) {
    final spec = _specs[type]!;
    return Building(
      id: id,
      type: type,
      gridX: gridX,
      gridY: gridY,
      width: spec.width,
      height: spec.height,
      buildCost: spec.buildCost,
      maintenanceCostPerHour: spec.maintenanceCostPerHour,
      productionKw: spec.productionKw,
      consumptionKw: spec.consumptionKw,
      storageKwh: spec.storageKwh,
      currentProductionKw: spec.productionKw,
    );
  }

  /// Biaya bangun sebuah tipe bangunan
  static int getBuildCost(BuildingType type) => _specs[type]?.buildCost ?? 0;

  /// Semua spesifikasi bangunan
  static final Map<BuildingType, _BuildingSpec> _specs = {
    BuildingType.solarPanel: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 200,
      maintenanceCostPerHour: 1,
      productionKw: 5.0,
    ),
    BuildingType.windTurbine: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 500,
      maintenanceCostPerHour: 2,
      productionKw: 10.0,
    ),
    BuildingType.hydropower: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 1000,
      maintenanceCostPerHour: 4,
      productionKw: 20.0,
    ),
    BuildingType.batteryStorage: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 300,
      maintenanceCostPerHour: 1,
      storageKwh: 20.0,
    ),
    BuildingType.powerLine: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 50,
      maintenanceCostPerHour: 0,
    ),
    BuildingType.substation: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 800,
      maintenanceCostPerHour: 3,
    ),
    BuildingType.residentialHouse: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 150,
      maintenanceCostPerHour: 0,
      consumptionKw: 3.0,
    ),
    BuildingType.factory: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 400,
      maintenanceCostPerHour: 2,
      consumptionKw: 12.0,
    ),
    BuildingType.publicFacility: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 250,
      maintenanceCostPerHour: 1,
      consumptionKw: 6.0,
    ),
    BuildingType.road: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 30,
      maintenanceCostPerHour: 0,
    ),
    BuildingType.tree: const _BuildingSpec(
      width: 1,
      height: 1,
      buildCost: 20,
      maintenanceCostPerHour: 0,
    ),
  };
}

/// Data spesifikasi internal untuk katalog
class _BuildingSpec {
  final int width;
  final int height;
  final int buildCost;
  final int maintenanceCostPerHour;
  final double productionKw;
  final double consumptionKw;
  final double storageKwh;

  const _BuildingSpec({
    required this.width,
    required this.height,
    required this.buildCost,
    required this.maintenanceCostPerHour,
    this.productionKw = 0.0,
    this.consumptionKw = 0.0,
    this.storageKwh = 0.0,
  });
}

