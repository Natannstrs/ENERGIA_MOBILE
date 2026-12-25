/// Snapshot kondisi energi kota saat ini
class EnergyState {
  final double totalProductionKw;
  final double totalConsumptionKw;
  final double batteryStoredKwh;
  final double batteryMaxKwh;
  final double weatherFactor;
  final int connectedBuildings;
  final int totalConsumers;

  const EnergyState({
    this.totalProductionKw = 0.0,
    this.totalConsumptionKw = 0.0,
    this.batteryStoredKwh = 0.0,
    this.batteryMaxKwh = 0.0,
    this.weatherFactor = 1.0,
    this.connectedBuildings = 0,
    this.totalConsumers = 0,
  });

  /// Selisih produksi - konsumsi
  double get surplus => totalProductionKw - totalConsumptionKw;

  /// Apakah kota dalam keadaan defisit
  bool get isDeficit => surplus < 0;

  /// Presentase baterai terisi (0.0 – 1.0)
  double get batteryPercent =>
      batteryMaxKwh > 0 ? (batteryStoredKwh / batteryMaxKwh).clamp(0.0, 1.0) : 0.0;

  /// Status keseimbangan energi
  String get balanceStatus {
    if (isDeficit) return 'Defisit';
    if (surplus > 5) return 'Surplus';
    return 'Seimbang';
  }

  EnergyState copyWith({
    double? totalProductionKw,
    double? totalConsumptionKw,
    double? batteryStoredKwh,
    double? batteryMaxKwh,
    double? weatherFactor,
    int? connectedBuildings,
    int? totalConsumers,
  }) {
    return EnergyState(
      totalProductionKw: totalProductionKw ?? this.totalProductionKw,
      totalConsumptionKw: totalConsumptionKw ?? this.totalConsumptionKw,
      batteryStoredKwh: batteryStoredKwh ?? this.batteryStoredKwh,
      batteryMaxKwh: batteryMaxKwh ?? this.batteryMaxKwh,
      weatherFactor: weatherFactor ?? this.weatherFactor,
      connectedBuildings: connectedBuildings ?? this.connectedBuildings,
      totalConsumers: totalConsumers ?? this.totalConsumers,
    );
  }
}

