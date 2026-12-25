import '../models/building.dart';
import '../models/building_type.dart';
import '../models/energy_state.dart';
import '../models/weather_state.dart';

/// Sistem kalkulasi energi terbarukan
class EnergySystem {
  EnergySystem._();

  /// Hitung produksi efektif sebuah panel surya berdasarkan cuaca
  static double calculateSolarProduction(Building b, WeatherState w) {
    if (b.type != BuildingType.solarPanel) return 0.0;
    return b.productionKw * w.solarFactor;
  }

  /// Hitung produksi efektif sebuah turbin angin berdasarkan cuaca
  static double calculateWindProduction(Building b, WeatherState w) {
    if (b.type != BuildingType.windTurbine) return 0.0;
    return b.productionKw * w.windFactor;
  }

  /// Hitung produksi efektif sebuah PLTA berdasarkan cuaca
  static double calculateHydroProduction(Building b, WeatherState w) {
    if (b.type != BuildingType.hydropower) return 0.0;
    return b.productionKw * w.hydroFactor;
  }

  /// Hitung produksi aktual sebuah bangunan
  static double calculateProduction(Building b, WeatherState w) {
    switch (b.type) {
      case BuildingType.solarPanel:
        return calculateSolarProduction(b, w);
      case BuildingType.windTurbine:
        return calculateWindProduction(b, w);
      case BuildingType.hydropower:
        return calculateHydroProduction(b, w);
      default:
        return 0.0;
    }
  }

  /// Hitung total produksi dari semua bangunan
  static double calculateTotalProduction(
      List<Building> buildings, WeatherState weather) {
    double total = 0.0;
    for (final b in buildings) {
      total += calculateProduction(b, weather);
    }
    return total;
  }

  /// Hitung total konsumsi dari semua bangunan
  static double calculateTotalConsumption(List<Building> buildings) {
    double total = 0.0;
    for (final b in buildings) {
      if (b.isConnected && b.type.isConsumer) {
        total += b.consumptionKw;
      }
    }
    return total;
  }

  /// Hitung total kapasitas penyimpanan baterai
  static double calculateTotalStorage(List<Building> buildings) {
    double total = 0.0;
    for (final b in buildings) {
      if (b.type == BuildingType.batteryStorage) {
        total += b.storageKwh;
      }
    }
    return total;
  }

  /// Kalkulasi EnergyState lengkap dari daftar bangunan
  static EnergyState calculateEnergyState({
    required List<Building> buildings,
    required WeatherState weather,
    required double currentBatteryStored,
  }) {
    final production = calculateTotalProduction(buildings, weather);
    final consumption = calculateTotalConsumption(buildings);
    final maxStorage = calculateTotalStorage(buildings);

    // Hitung faktor cuaca rata-rata
    final avgFactor =
        (weather.solarFactor + weather.windFactor + weather.hydroFactor) / 3.0;

    final consumers = buildings.where((b) => b.type.isConsumer).length;
    final connected = buildings.where((b) => b.isConnected && b.type.isConsumer).length;

    return EnergyState(
      totalProductionKw: production,
      totalConsumptionKw: consumption,
      batteryStoredKwh: currentBatteryStored.clamp(0.0, maxStorage),
      batteryMaxKwh: maxStorage,
      weatherFactor: avgFactor,
      connectedBuildings: connected,
      totalConsumers: consumers,
    );
  }
}

