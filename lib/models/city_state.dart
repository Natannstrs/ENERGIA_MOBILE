import 'building.dart';
import 'building_type.dart';
import 'energy_state.dart';
import 'weather_state.dart';

/// State global kota yang sedang dimainkan
class CityState {
  final String cityName;
  final int money;
  final int population;
  final int hour;        // 0–23 (jam simulasi)
  final int day;         // hari ke-berapa
  final List<Building> buildings;
  final EnergyState energyState;
  final WeatherState weather;
  final int missionId;

  const CityState({
    this.cityName = 'Kota ENERGIA',
    this.money = 5000,
    this.population = 0,
    this.hour = 6,
    this.day = 1,
    this.buildings = const [],
    this.energyState = const EnergyState(),
    WeatherState? weather,
    this.missionId = 1,
  }) : weather = weather ?? const WeatherState(
          type: WeatherType.sunny,
          solarFactor: 1.0,
          windFactor: 0.5,
          hydroFactor: 0.7,
          displayName: 'Cerah',
          description: 'Sinar matahari penuh, produksi surya maksimal.',
        );

  /// Apakah pemain mampu membeli bangunan seharga [cost]
  bool canAfford(int cost) => money >= cost;

  /// Tambah bangunan ke daftar
  CityState addBuilding(Building building) {
    return copyWith(
      buildings: [...buildings, building],
      money: money - building.buildCost,
    );
  }

  /// Hapus bangunan berdasarkan ID
  CityState removeBuilding(String buildingId) {
    final removed = buildings.firstWhere(
      (b) => b.id == buildingId,
      orElse: () => buildings.first,
    );
    return copyWith(
      buildings: buildings.where((b) => b.id != buildingId).toList(),
      money: money + (removed.buildCost ~/ 2), // refund 50%
    );
  }

  /// Hitung populasi dari bangunan residensial
  int get calculatedPopulation {
    return buildings
        .where((b) => b.type == BuildingType.residentialHouse)
        .length * 20;
  }

  CityState copyWith({
    String? cityName,
    int? money,
    int? population,
    int? hour,
    int? day,
    List<Building>? buildings,
    EnergyState? energyState,
    WeatherState? weather,
    int? missionId,
  }) {
    return CityState(
      cityName: cityName ?? this.cityName,
      money: money ?? this.money,
      population: population ?? this.population,
      hour: hour ?? this.hour,
      day: day ?? this.day,
      buildings: buildings ?? this.buildings,
      energyState: energyState ?? this.energyState,
      weather: weather ?? this.weather,
      missionId: missionId ?? this.missionId,
    );
  }
}

