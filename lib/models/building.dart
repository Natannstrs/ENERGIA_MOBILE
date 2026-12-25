import 'building_type.dart';

/// Model data satu bangunan yang ditempatkan di peta kota
class Building {
  final String id;
  final BuildingType type;
  final int gridX;
  final int gridY;
  final int width;
  final int height;
  final int buildCost;
  final int maintenanceCostPerHour;
  final double productionKw;
  final double consumptionKw;
  final double storageKwh;
  bool isConnected;
  bool isPowered;
  double currentProductionKw; // setelah faktor cuaca

  Building({
    required this.id,
    required this.type,
    required this.gridX,
    required this.gridY,
    this.width = 1,
    this.height = 1,
    required this.buildCost,
    this.maintenanceCostPerHour = 0,
    this.productionKw = 0.0,
    this.consumptionKw = 0.0,
    this.storageKwh = 0.0,
    this.isConnected = false,
    this.isPowered = false,
    this.currentProductionKw = 0.0,
  });

  /// Buat salinan bangunan dengan nilai yang diperbarui
  Building copyWith({
    String? id,
    BuildingType? type,
    int? gridX,
    int? gridY,
    int? width,
    int? height,
    int? buildCost,
    int? maintenanceCostPerHour,
    double? productionKw,
    double? consumptionKw,
    double? storageKwh,
    bool? isConnected,
    bool? isPowered,
    double? currentProductionKw,
  }) {
    return Building(
      id: id ?? this.id,
      type: type ?? this.type,
      gridX: gridX ?? this.gridX,
      gridY: gridY ?? this.gridY,
      width: width ?? this.width,
      height: height ?? this.height,
      buildCost: buildCost ?? this.buildCost,
      maintenanceCostPerHour:
          maintenanceCostPerHour ?? this.maintenanceCostPerHour,
      productionKw: productionKw ?? this.productionKw,
      consumptionKw: consumptionKw ?? this.consumptionKw,
      storageKwh: storageKwh ?? this.storageKwh,
      isConnected: isConnected ?? this.isConnected,
      isPowered: isPowered ?? this.isPowered,
      currentProductionKw: currentProductionKw ?? this.currentProductionKw,
    );
  }

  @override
  String toString() =>
      'Building(id: $id, type: ${type.displayName}, pos: ($gridX,$gridY))';
}

