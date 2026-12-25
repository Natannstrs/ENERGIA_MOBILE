import 'dart:math';
import 'package:flutter/material.dart';

/// Utilitas konversi koordinat grid isometrik ↔ koordinat layar
///
/// Tile isometrik berukuran 64×32 piksel.
/// Rumus proyeksi isometrik standar (2:1):
///   screenX = (gridX - gridY) * tileWidth  / 2
///   screenY = (gridX + gridY) * tileHeight / 2
class IsoCoordinates {
  IsoCoordinates._();

  static const double tileWidth = 64.0;
  static const double tileHeight = 32.0;
  static const double halfTileW = tileWidth / 2;
  static const double halfTileH = tileHeight / 2;

  /// Konversi posisi grid → offset layar (pojok kiri-atas bounding box tile)
  static Offset gridToScreen(int gridX, int gridY) {
    final sx = (gridX - gridY) * halfTileW;
    final sy = (gridX + gridY) * halfTileH;
    return Offset(sx, sy);
  }

  /// Konversi posisi layar → koordinat grid terdekat
  static Point<int> screenToGrid(double screenX, double screenY) {
    // Invers matriks transformasi isometrik
    final gx = (screenX / halfTileW + screenY / halfTileH) / 2;
    final gy = (screenY / halfTileH - screenX / halfTileW) / 2;
    return Point<int>(gx.floor(), gy.floor());
  }

  /// Hitung posisi tengah tile pada koordinat layar
  static Offset tileCenter(int gridX, int gridY) {
    final base = gridToScreen(gridX, gridY);
    return base + const Offset(0, halfTileH);
  }
}

