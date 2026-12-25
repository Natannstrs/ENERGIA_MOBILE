import 'dart:math';

/// Tipe terrain sebuah tile pada peta
enum TerrainType {
  grass,   // Rumput hijau (buildable)
  dirt,    // Tanah kosong (buildable)
  road,    // Jalan (sudah ada)
  water,   // Air (tidak buildable)
  rock,    // Batu (tidak buildable)
}

/// Data satu tile pada peta kota
class TileData {
  final int gridX;
  final int gridY;
  TerrainType terrain;
  bool occupied;   // apakah sudah ada bangunan di sini
  String? buildingId;

  TileData({
    required this.gridX,
    required this.gridY,
    this.terrain = TerrainType.grass,
    this.occupied = false,
    this.buildingId,
  });

  /// Apakah tile ini bisa dibangun (objek/bangunan dilarang di tengah jalan)
  bool get isBuildable =>
      !occupied &&
      terrain != TerrainType.water &&
      terrain != TerrainType.rock &&
      terrain != TerrainType.road;
}

/// Peta kota berukuran [width] × [height] tile
class CityMap {
  final int width;
  final int height;
  final int missionId;
  late final List<List<TileData>> tiles;

  CityMap({
    this.width = 20,
    this.height = 20,
    this.missionId = 1,
  }) {
    _generateMap();
  }

  void _generateMap() {
    final rng = Random(missionId * 100 + 42);

    tiles = List.generate(height, (y) {
      return List.generate(width, (x) {
        TerrainType terrain;

        // Jalan tepi luar peta
        if (x == 0 || y == 0 || x == width - 1 || y == height - 1) {
          terrain = TerrainType.road;
        }
        // Jalan arteri utama kota
        else if (y == height ~/ 2 || x == width ~/ 2) {
          terrain = TerrainType.road;
        }
        // Variasi terrain berdasarkan level studi kasus:
        // Level 2 & 5 (Pesisir & Pulau): Wilayah laut/pantai di sisi barat
        else if ((missionId == 2 || missionId == 5) && x >= 1 && x <= 4 && y >= 1 && y <= height - 2) {
          terrain = TerrainType.water;
        }
        // Level 3 (Sungai Citarum): Aliran sungai membelah kota secara diagonal untuk PLTA
        else if (missionId == 3 && (y == x + 2 || y == x + 3 || y == x + 4)) {
          terrain = TerrainType.water;
        }
        // Level 1: Kolam/embung kecil di pojok
        else if (missionId == 1 && x >= 2 && x <= 4 && y >= 14 && y <= 16) {
          terrain = TerrainType.water;
        }
        // Level 4: Danau buatan kampus
        else if (missionId == 4 && x >= 13 && x <= 16 && y >= 3 && y <= 6) {
          terrain = TerrainType.water;
        }
        // Tanah kosong / dirt (8% acak)
        else if (rng.nextDouble() < 0.08) {
          terrain = TerrainType.dirt;
        }
        // Rumput hijau subur
        else {
          terrain = TerrainType.grass;
        }

        return TileData(gridX: x, gridY: y, terrain: terrain);
      });
    });
  }

  /// Ambil tile berdasarkan koordinat grid; null jika di luar batas
  TileData? getTile(int x, int y) {
    if (x < 0 || x >= width || y < 0 || y >= height) return null;
    return tiles[y][x];
  }

  /// Tandai tile sebagai terisi oleh bangunan tertentu
  void occupy(int x, int y, String buildingId) {
    final t = getTile(x, y);
    if (t != null) {
      t.occupied = true;
      t.buildingId = buildingId;
    }
  }

  /// Kosongkan tile (bangunan dihapus)
  void vacate(int x, int y) {
    final t = getTile(x, y);
    if (t != null) {
      t.occupied = false;
      t.buildingId = null;
    }
  }
}
