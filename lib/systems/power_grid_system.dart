import '../models/building.dart';
import '../models/building_type.dart';

/// Sistem konektivitas jaringan listrik menggunakan BFS
class PowerGridSystem {
  PowerGridSystem._();

  /// Periksa apakah sebuah bangunan konsumen terhubung ke setidaknya satu produsen
  /// melalui kabel listrik atau gardu induk.
  ///
  /// Algoritma BFS:
  /// 1. Mulai dari bangunan konsumen
  /// 2. Cari tetangga (atas, bawah, kiri, kanan) yang merupakan kabel atau substation
  /// 3. Dari kabel/substation, lanjutkan mencari tetangga
  /// 4. Jika bertemu produsen → terhubung
  static bool isConnectedToGrid(
    Building target,
    List<Building> allBuildings,
    List<List<String?>> gridMap, // gridMap[y][x] = buildingId atau null
  ) {
    if (!target.type.needsPower) return true; // produsen tidak butuh koneksi

    final visited = <String>{};
    final queue = <String>[target.id];
    visited.add(target.id);

    // Buat lookup cepat: id → Building
    final buildingById = {for (final b in allBuildings) b.id: b};

    while (queue.isNotEmpty) {
      final currentId = queue.removeAt(0);
      final current = buildingById[currentId];
      if (current == null) continue;

      // Dapatkan tetangga pada grid
      final neighbors = _getNeighborIds(current.gridX, current.gridY, gridMap);

      for (final neighborId in neighbors) {
        if (visited.contains(neighborId)) continue;
        visited.add(neighborId);

        final neighbor = buildingById[neighborId];
        if (neighbor == null) continue;

        // Jika tetangga adalah produsen → terhubung!
        if (neighbor.type.isProducer) return true;

        // Jika tetangga adalah kabel atau gardu → lanjutkan BFS
        if (neighbor.type == BuildingType.powerLine ||
            neighbor.type == BuildingType.substation) {
          queue.add(neighborId);
        }
      }
    }

    return false;
  }

  /// Perbarui status koneksi semua bangunan dalam daftar
  static List<Building> updateConnectivity(
    List<Building> buildings,
    int mapWidth,
    int mapHeight,
  ) {
    // Bangun grid map
    final gridMap = List.generate(
      mapHeight,
      (_) => List<String?>.filled(mapWidth, null),
    );
    for (final b in buildings) {
      if (b.gridY < mapHeight && b.gridX < mapWidth) {
        gridMap[b.gridY][b.gridX] = b.id;
      }
    }

    // Perbarui status koneksi tiap bangunan
    return buildings.map((b) {
      if (!b.type.isConsumer) {
        return b..isConnected = true;
      }
      final connected = isConnectedToGrid(b, buildings, gridMap);
      b.isConnected = connected;
      b.isPowered = connected;
      return b;
    }).toList();
  }

  static List<String> _getNeighborIds(
    int x,
    int y,
    List<List<String?>> gridMap,
  ) {
    final result = <String>[];
    final maxY = gridMap.length;
    final maxX = maxY > 0 ? gridMap[0].length : 0;

    final offsets = [
      [-1, 0],
      [1, 0],
      [0, -1],
      [0, 1],
    ];
    for (final off in offsets) {
      final nx = x + off[0];
      final ny = y + off[1];
      if (nx >= 0 && nx < maxX && ny >= 0 && ny < maxY) {
        final id = gridMap[ny][nx];
        if (id != null) result.add(id);
      }
    }
    return result;
  }
}

