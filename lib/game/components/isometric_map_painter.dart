import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../data/building_catalog.dart';
import '../../models/building.dart';
import '../../models/building_type.dart';
import '../../game/world/city_map.dart';
import '../../game/isometric/iso_coordinates.dart';

/// CustomPainter yang merender peta isometrik 2D dan sprite bangunan Pixel Art
class IsometricMapPainter extends CustomPainter {
  final CityMap cityMap;
  final List<Building> buildings;
  final Building? selectedBuilding;
  final double cameraX;
  final double cameraY;
  final double zoom;
  final int? hoverGridX;
  final int? hoverGridY;
  final BuildingType? selectedTool;
  final Point<int>? highlightTile;
  final double tutorialPulse;

  const IsometricMapPainter({
    required this.cityMap,
    required this.buildings,
    this.selectedBuilding,
    required this.cameraX,
    required this.cameraY,
    required this.zoom,
    this.hoverGridX,
    this.hoverGridY,
    this.selectedTool,
    this.highlightTile,
    this.tutorialPulse = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();

    // Kamera berpusat di tengah viewport layar
    final cx = size.width / 2 + cameraX;
    final cy = size.height * 0.25 + cameraY;
    canvas.translate(cx, cy);
    canvas.scale(zoom);

    // Lookup cepat bangunan berdasarkan koordinat grid
    final gridBuildings = <String, Building>{};
    for (final b in buildings) {
      gridBuildings['${b.gridX},${b.gridY}'] = b;
    }

    // Urutan render isometrik (Painter's Algorithm): dari belakang ke depan
    final totalLines = cityMap.width + cityMap.height - 1;
    for (int sum = 0; sum < totalLines; sum++) {
      for (int gx = 0; gx <= sum; gx++) {
        final gy = sum - gx;
        if (gx < 0 || gx >= cityMap.width) continue;
        if (gy < 0 || gy >= cityMap.height) continue;

        final tile = cityMap.getTile(gx, gy);
        if (tile == null) continue;

        final screen = IsoCoordinates.gridToScreen(gx, gy);
        final key = '$gx,$gy';
        final building = gridBuildings[key];

        _drawTile(canvas, screen, tile, gx, gy);

        if (building != null) {
          _drawPixelBuilding(canvas, screen, building);
        } else if (highlightTile != null &&
            gx == highlightTile!.x &&
            gy == highlightTile!.y &&
            selectedTool != null) {
          _drawGhostBlueprintPreview(canvas, screen, selectedTool!, gx, gy);
        }
      }
    }

    canvas.restore();
  }

  // ─────────────────────────────────────────────────────────────
  // 1. RENDER BASE TILE ISOMETRIK
  // ─────────────────────────────────────────────────────────────

  void _drawTile(Canvas canvas, Offset screen, TileData tile, int gx, int gy) {
    final w = IsoCoordinates.tileWidth;
    final h = IsoCoordinates.tileHeight;
    final ox = screen.dx;
    final oy = screen.dy;

    Color topColor;
    Color leftColor;
    Color rightColor;

    switch (tile.terrain) {
      case TerrainType.grass:
        topColor = const Color(0xFF4CAF50);
        leftColor = const Color(0xFF388E3C);
        rightColor = const Color(0xFF2E7D32);
        break;
      case TerrainType.dirt:
        topColor = const Color(0xFFA1887F);
        leftColor = const Color(0xFF795548);
        rightColor = const Color(0xFF5D4037);
        break;
      case TerrainType.road:
        topColor = const Color(0xFF455A64);
        leftColor = const Color(0xFF37474F);
        rightColor = const Color(0xFF263238);
        break;
      case TerrainType.water:
        topColor = const Color(0xFF29B6F6);
        leftColor = const Color(0xFF0288D1);
        rightColor = const Color(0xFF01579B);
        break;
      case TerrainType.rock:
        topColor = const Color(0xFF9E9E9E);
        leftColor = const Color(0xFF757575);
        rightColor = const Color(0xFF616161);
        break;
    }

    // Diamond atas
    final topPath = Path()
      ..moveTo(ox, oy)
      ..lineTo(ox + w / 2, oy + h / 2)
      ..lineTo(ox, oy + h)
      ..lineTo(ox - w / 2, oy + h / 2)
      ..close();

    // Sisi kiri dasar
    final leftPath = Path()
      ..moveTo(ox - w / 2, oy + h / 2)
      ..lineTo(ox, oy + h)
      ..lineTo(ox, oy + h + 8)
      ..lineTo(ox - w / 2, oy + h / 2 + 8)
      ..close();

    // Sisi kanan dasar
    final rightPath = Path()
      ..moveTo(ox + w / 2, oy + h / 2)
      ..lineTo(ox, oy + h)
      ..lineTo(ox, oy + h + 8)
      ..lineTo(ox + w / 2, oy + h / 2 + 8)
      ..close();

    canvas.drawPath(topPath, Paint()..color = topColor);
    canvas.drawPath(leftPath, Paint()..color = leftColor);
    canvas.drawPath(rightPath, Paint()..color = rightColor);

    // Garis grid halus
    canvas.drawPath(
      topPath,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );

    // Tekstur khusus jalan jika terrain adalah road (sesuai arah arus jalan & garis putus-putus)
    if (tile.terrain == TerrainType.road) {
      _drawRoadMarkings(canvas, ox, oy, w, h, gx, gy);
    }

    // Efek riak air pada tile air
    if (tile.terrain == TerrainType.water) {
      _drawWaterRipples(canvas, ox, oy, w, h);
    }

    // Highlight khusus tutorial (Visual Spotlight untuk petak target — PURE WHITE PRECISION)
    if (highlightTile != null && gx == highlightTile!.x && gy == highlightTile!.y) {
      _drawTutorialWhiteHighlight(canvas, topPath, ox, oy, w, h);
    }

    // Highlight kursor penempatan (Hover)
    if (gx == hoverGridX && gy == hoverGridY && selectedTool != null) {
      final canBuild = tile.isBuildable;
      canvas.drawPath(
        topPath,
        Paint()
          ..color = (canBuild ? AppColors.emeraldGreen : AppColors.errorRed)
              .withValues(alpha: 0.4)
          ..style = PaintingStyle.fill,
      );
      canvas.drawPath(
        topPath,
        Paint()
          ..color = canBuild ? AppColors.emeraldGreen : AppColors.errorRed
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  /// Render highlight putih presisi tinggi untuk petak tutorial sesuai kotak piksel isometrik
  void _drawTutorialWhiteHighlight(
    Canvas canvas,
    Path topPath,
    double ox,
    double oy,
    double w,
    double h,
  ) {
    final pulse = tutorialPulse.clamp(0.0, 1.0);

    // 1. Fill putih transparan berpendar lembut
    final fillAlpha = (0.24 + (0.16 * pulse)).clamp(0.0, 1.0);
    canvas.drawPath(
      topPath,
      Paint()
        ..color = Colors.white.withValues(alpha: fillAlpha)
        ..style = PaintingStyle.fill,
    );

    // 2. Outer Glow Putih Neon Berpendar (Aura Cahaya)
    canvas.drawPath(
      topPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0),
    );

    // 3. Garis batas putih tegas presisi piksel mengikuti diamond isometrik
    canvas.drawPath(
      topPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // 4. Retikel Sudut Presisi (Corner Targeting Brackets pada 4 sudut diamond)
    _drawIsoCornerReticles(canvas, ox, oy, w, h);

    // 5. Titik pusat sasaran di tengah petak
    final center = Offset(ox, oy + h / 2);
    final pulseRadius = 3.0 + 2.0 * pulse;
    canvas.drawCircle(
      center,
      pulseRadius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(
      center,
      1.6,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.fill,
    );
  }

  /// Menggambar 4 siku penargetan presisi di setiap sudut diamond isometrik
  void _drawIsoCornerReticles(
    Canvas canvas,
    double ox,
    double oy,
    double w,
    double h,
  ) {
    final reticlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    const armLen = 7.0; // Panjang siku retikel piksel
    // Rasio isometrik 2:1 (dx = 2 * dy)
    final dx = armLen * (2 / sqrt(5));
    final dy = armLen * (1 / sqrt(5));

    // Sudut Atas: (ox, oy)
    canvas.drawLine(Offset(ox, oy), Offset(ox - dx, oy + dy), reticlePaint);
    canvas.drawLine(Offset(ox, oy), Offset(ox + dx, oy + dy), reticlePaint);

    // Sudut Kanan: (ox + w / 2, oy + h / 2)
    final rx = ox + w / 2;
    final ry = oy + h / 2;
    canvas.drawLine(Offset(rx, ry), Offset(rx - dx, ry - dy), reticlePaint);
    canvas.drawLine(Offset(rx, ry), Offset(rx - dx, ry + dy), reticlePaint);

    // Sudut Bawah: (ox, oy + h)
    final bx = ox;
    final by = oy + h;
    canvas.drawLine(Offset(bx, by), Offset(bx - dx, by - dy), reticlePaint);
    canvas.drawLine(Offset(bx, by), Offset(bx + dx, by - dy), reticlePaint);

    // Sudut Kiri: (ox - w / 2, oy + h / 2)
    final lx = ox - w / 2;
    final ly = oy + h / 2;
    canvas.drawLine(Offset(lx, ly), Offset(lx + dx, ly - dy), reticlePaint);
    canvas.drawLine(Offset(lx, ly), Offset(lx + dx, ly + dy), reticlePaint);
  }

  /// Ghost preview blueprint bangunan transparan di petak tutorial
  void _drawGhostBlueprintPreview(
    Canvas canvas,
    Offset screen,
    BuildingType type,
    int gx,
    int gy,
  ) {
    final preview = BuildingCatalog.create(
      type: type,
      id: 'ghost_preview',
      gridX: gx,
      gridY: gy,
    );
    preview.isPowered = true;
    final ghostAlpha = (0.55 + (0.15 * tutorialPulse)).clamp(0.0, 1.0);
    canvas.saveLayer(
      null,
      Paint()..color = Colors.white.withValues(alpha: ghostAlpha),
    );
    _drawPixelBuilding(canvas, screen, preview);
    canvas.restore();
  }

  bool _isRoad(int x, int y) {
    if (x < 0 || x >= cityMap.width || y < 0 || y >= cityMap.height) {
      return false;
    }
    return cityMap.tiles[y][x].terrain == TerrainType.road;
  }

  void _drawRoadMarkings(Canvas canvas, double ox, double oy, double w, double h, int gx, int gy) {
    final isMainX = gy == cityMap.height ~/ 2;
    final isMainY = gx == cityMap.width ~/ 2;
    final isBorderTop = gy == 0;
    final isBorderBottom = gy == cityMap.height - 1;
    final isBorderLeft = gx == 0;
    final isBorderRight = gx == cityMap.width - 1;

    // Deteksi koneksi ke 4 tetangga jalan
    final hasW = _isRoad(gx - 1, gy) || (isMainX && gx == 0) || ((isBorderTop || isBorderBottom) && gx > 0);
    final hasE = _isRoad(gx + 1, gy) || (isMainX && gx == cityMap.width - 1) || ((isBorderTop || isBorderBottom) && gx < cityMap.width - 1);
    final hasN = _isRoad(gx, gy - 1) || (isMainY && gy == 0) || ((isBorderLeft || isBorderRight) && gy > 0);
    final hasS = _isRoad(gx, gy + 1) || (isMainY && gy == cityMap.height - 1) || ((isBorderLeft || isBorderRight) && gy < cityMap.height - 1);

    // Titik sudut dan tengah diamond isometrik
    final top = Offset(ox, oy);
    final right = Offset(ox + w / 2, oy + h / 2);
    final bottom = Offset(ox, oy + h);
    final left = Offset(ox - w / 2, oy + h / 2);
    final center = Offset(ox, oy + h / 2);

    // Titik tengah ke-4 sisi jalan
    final mW = Offset(ox - w / 4, oy + h / 4);     // Arah -gx (Barat: atas-kiri)
    final mE = Offset(ox + w / 4, oy + h * 3 / 4); // Arah +gx (Timur: bawah-kanan)
    final mN = Offset(ox + w / 4, oy + h / 4);     // Arah -gy (Utara: atas-kanan)
    final mS = Offset(ox - w / 4, oy + h * 3 / 4); // Arah +gy (Selatan: bawah-kiri)

    // 1. Garis Putih Bahu/Tepi Jalan (Solid Shoulder Lines)
    final shoulderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..strokeWidth = 1.3
      ..style = PaintingStyle.stroke;

    // Sisi Barat (Top - Left): Digambar jika tidak tersambung ke jalan barat
    if (!hasW) {
      canvas.drawLine(
        Offset(left.dx + 2, left.dy - 1),
        Offset(top.dx - 2, top.dy + 1),
        shoulderPaint,
      );
    }
    // Sisi Timur (Right - Bottom): Digambar jika tidak tersambung ke jalan timur
    if (!hasE) {
      canvas.drawLine(
        Offset(bottom.dx + 2, bottom.dy - 1),
        Offset(right.dx - 2, right.dy + 1),
        shoulderPaint,
      );
    }
    // Sisi Utara (Top - Right): Digambar jika tidak tersambung ke jalan utara
    if (!hasN) {
      canvas.drawLine(
        Offset(top.dx + 2, top.dy + 1),
        Offset(right.dx - 2, right.dy - 1),
        shoulderPaint,
      );
    }
    // Sisi Selatan (Left - Bottom): Digambar jika tidak tersambung ke jalan selatan
    if (!hasS) {
      canvas.drawLine(
        Offset(left.dx + 2, left.dy + 1),
        Offset(bottom.dx - 2, bottom.dy - 1),
        shoulderPaint,
      );
    }

    // 2. Garis Kuning Marka Putus-Putus Sesuai Arah Arus Jalan
    final dashPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final connCount = (hasW ? 1 : 0) + (hasE ? 1 : 0) + (hasN ? 1 : 0) + (hasS ? 1 : 0);

    // KASUS A: Perempatan 4-Arah (Crossroads) atau Pertigaan T-Junction
    if (connCount >= 3 || ((hasW || hasE) && (hasN || hasS))) {
      // Marka garis putus-putus berhenti sebelum pusat persimpangan agar persimpangan bersih
      if (hasW) {
        canvas.drawLine(mW + (center - mW) * 0.12, mW + (center - mW) * 0.52, dashPaint);
      }
      if (hasE) {
        canvas.drawLine(mE + (center - mE) * 0.12, mE + (center - mE) * 0.52, dashPaint);
      }
      if (hasN) {
        canvas.drawLine(mN + (center - mN) * 0.12, mN + (center - mN) * 0.52, dashPaint);
      }
      if (hasS) {
        canvas.drawLine(mS + (center - mS) * 0.12, mS + (center - mS) * 0.52, dashPaint);
      }
      return;
    }

    // KASUS B: Tikungan / Belokan 90 Derajat (Bends)
    if (connCount == 2) {
      if (hasW && hasS) {
        canvas.drawLine(mW + (center - mW) * 0.15, mW + (center - mW) * 0.65, dashPaint);
        canvas.drawLine(mS + (center - mS) * 0.15, mS + (center - mS) * 0.65, dashPaint);
        return;
      }
      if (hasW && hasN) {
        canvas.drawLine(mW + (center - mW) * 0.15, mW + (center - mW) * 0.65, dashPaint);
        canvas.drawLine(mN + (center - mN) * 0.15, mN + (center - mN) * 0.65, dashPaint);
        return;
      }
      if (hasE && hasS) {
        canvas.drawLine(mE + (center - mE) * 0.15, mE + (center - mE) * 0.65, dashPaint);
        canvas.drawLine(mS + (center - mS) * 0.15, mS + (center - mS) * 0.65, dashPaint);
        return;
      }
      if (hasE && hasN) {
        canvas.drawLine(mE + (center - mE) * 0.15, mE + (center - mE) * 0.65, dashPaint);
        canvas.drawLine(mN + (center - mN) * 0.15, mN + (center - mN) * 0.65, dashPaint);
        return;
      }
    }

    // KASUS C: Jalan Lurus Arus Barat ↔ Timur (Sumbu X)
    if (hasW || hasE || isMainX) {
      final v = mE - mW;
      canvas.drawLine(mW + v * 0.12, mW + v * 0.42, dashPaint);
      canvas.drawLine(mW + v * 0.58, mW + v * 0.88, dashPaint);
      return;
    }

    // KASUS D: Jalan Lurus Arus Utara ↔ Selatan (Sumbu Y)
    if (hasN || hasS || isMainY) {
      final v = mS - mN;
      canvas.drawLine(mN + v * 0.12, mN + v * 0.42, dashPaint);
      canvas.drawLine(mN + v * 0.58, mN + v * 0.88, dashPaint);
      return;
    }

    // Fallback Jalan Tunggal
    final v = mE - mW;
    canvas.drawLine(mW + v * 0.2, mW + v * 0.8, dashPaint);
  }

  void _drawWaterRipples(Canvas canvas, double ox, double oy, double w, double h) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(ox - 8, oy + h / 2 - 2),
      Offset(ox + 8, oy + h / 2 - 2),
      paint,
    );
  }

  // ─────────────────────────────────────────────────────────────
  // 2. DISPATCHER SPRITE BANGUNAN 2D PIXEL ART
  // ─────────────────────────────────────────────────────────────

  void _drawPixelBuilding(Canvas canvas, Offset screen, Building b) {
    final ox = screen.dx;
    final oy = screen.dy;

    switch (b.type) {
      case BuildingType.solarPanel:
        _drawPixelSolarPanel(canvas, ox, oy, b);
        break;
      case BuildingType.substation:
        _drawPixelSubstation(canvas, ox, oy, b);
        break;
      case BuildingType.windTurbine:
        _drawPixelWindTurbine(canvas, ox, oy, b);
        break;
      case BuildingType.batteryStorage:
        _drawPixelBattery(canvas, ox, oy, b);
        break;
      case BuildingType.hydropower:
        _drawPixelHydro(canvas, ox, oy, b);
        break;
      case BuildingType.powerLine:
        _drawPixelPowerLine(canvas, ox, oy, b);
        break;
      case BuildingType.residentialHouse:
        _drawPixelHouse(canvas, ox, oy, b);
        break;
      case BuildingType.publicFacility:
        _drawPixelPublicFacility(canvas, ox, oy, b);
        break;
      case BuildingType.factory:
        _drawPixelFactory(canvas, ox, oy, b);
        break;
      case BuildingType.road:
        // Sudah dirender pada tile
        break;
      case BuildingType.tree:
        _drawPixelTree(canvas, ox, oy, (b.gridX + b.gridY) % 2);
        break;
    }

    // Outline seleksi bangunan aktif
    if (selectedBuilding?.id == b.id) {
      _drawSelectionRing(canvas, ox, oy);
    }

    // Indikator peringatan jika terputus dari jaringan listrik
    if (b.type.needsPower && !b.isPowered) {
      _drawDisconnectedBadge(canvas, ox, oy - 26);
    }

    // Indikator output produksi energi bersih
    if (b.currentProductionKw > 0) {
      _drawEnergyBadge(canvas, ox, oy - 32, '+${b.currentProductionKw.toStringAsFixed(0)} kW');
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 3. SPRITE: PANEL SURYA (SOLAR PHOTOVOLTAIC ARRAY)
  // ─────────────────────────────────────────────────────────────

  void _drawPixelSolarPanel(Canvas canvas, double ox, double oy, Building b) {
    // Kaki penopang metalik (galvanized steel mounting rack)
    final rackPaint = Paint()
      ..color = const Color(0xFF78909C)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    // Rangka penopang kaki belakang (lebih tinggi) & kaki depan (lebih pendek)
    canvas.drawLine(Offset(ox - 14, oy + 12), Offset(ox - 14, oy - 4), rackPaint);
    canvas.drawLine(Offset(ox + 14, oy + 12), Offset(ox + 14, oy - 4), rackPaint);
    canvas.drawLine(Offset(ox - 6, oy + 20), Offset(ox - 6, oy + 10), rackPaint);
    canvas.drawLine(Offset(ox + 6, oy + 20), Offset(ox + 6, oy + 10), rackPaint);

    // Kotak Inverter di kaki belakang
    final inverterPaint = Paint()..color = const Color(0xFF37474F);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(ox - 4, oy - 2, 8, 8), const Radius.circular(1.5)),
      inverterPaint,
    );
    // LED Status inverter hijau menyala
    canvas.drawCircle(Offset(ox, oy + 2), 1.2, Paint()..color = const Color(0xFF00E676));

    // Modul Panel Fotovoltaik Miring (Tilted Array)
    final panelPath = Path()
      ..moveTo(ox - 22, oy - 6)
      ..lineTo(ox + 22, oy - 6)
      ..lineTo(ox + 16, oy + 14)
      ..lineTo(ox - 16, oy + 14)
      ..close();

    // Latar belakang sel surya silikon biru tua
    canvas.drawPath(panelPath, Paint()..color = const Color(0xFF0D47A1));

    // Bingkai aluminium perak
    canvas.drawPath(
      panelPath,
      Paint()
        ..color = const Color(0xFFCFD8DC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Kisi-kisi sel surya (photovoltaic wafer cells & busbars)
    final cellPaint = Paint()
      ..color = const Color(0xFF1976D2)
      ..style = PaintingStyle.fill;

    // Sel wafer kiri, tengah, kanan
    canvas.drawRect(Rect.fromLTWH(ox - 18, oy - 3, 10, 6), cellPaint);
    canvas.drawRect(Rect.fromLTWH(ox - 5, oy - 3, 10, 6), cellPaint);
    canvas.drawRect(Rect.fromLTWH(ox + 8, oy - 3, 10, 6), cellPaint);

    canvas.drawRect(Rect.fromLTWH(ox - 14, oy + 5, 8, 6), cellPaint);
    canvas.drawRect(Rect.fromLTWH(ox - 4, oy + 5, 8, 6), cellPaint);
    canvas.drawRect(Rect.fromLTWH(ox + 6, oy + 5, 8, 6), cellPaint);

    // Garis busbar perak tipis
    final gridPaint = Paint()
      ..color = const Color(0xFF80D8FF).withValues(alpha: 0.8)
      ..strokeWidth = 0.6;
    canvas.drawLine(Offset(ox - 20, oy + 4), Offset(ox + 20, oy + 4), gridPaint);
    canvas.drawLine(Offset(ox - 6, oy - 6), Offset(ox - 5, oy + 14), gridPaint);
    canvas.drawLine(Offset(ox + 6, oy - 6), Offset(ox + 5, oy + 14), gridPaint);

    // Pantulan kilau kaca surya (diagonal glass glint)
    final glintPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(ox - 14, oy + 10), Offset(ox + 8, oy - 4), glintPaint);
  }

  // ─────────────────────────────────────────────────────────────
  // 4. SPRITE: GARDU INDUK (POWER SUBSTATION)
  // ─────────────────────────────────────────────────────────────

  void _drawPixelSubstation(Canvas canvas, double ox, double oy, Building b) {
    // Pad dasar kerikil & beton substation
    final baseRect = Rect.fromCenter(center: Offset(ox, oy + 14), width: 38, height: 16);
    canvas.drawOval(baseRect, Paint()..color = const Color(0xFF78909C));

    // Tiang pagar kawat pengaman perimeter
    final fencePaint = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = 1.0;
    for (int i = -16; i <= 16; i += 8) {
      canvas.drawLine(Offset(ox + i, oy + 12), Offset(ox + i, oy + 4), fencePaint);
    }
    canvas.drawLine(Offset(ox - 16, oy + 6), Offset(ox + 16, oy + 6), fencePaint);

    // Tangki Transformator Utama (Industrial Transformer Tank)
    final tankPaint = Paint()..color = const Color(0xFF263238);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(ox - 11, oy - 8, 22, 18), const Radius.circular(2)),
      tankPaint,
    );

    // Sirip-sirip pendingin radiator (cooling fins)
    final finPaint = Paint()
      ..color = const Color(0xFF455A64)
      ..strokeWidth = 1.2;
    for (int i = -9; i <= 9; i += 3) {
      canvas.drawLine(Offset(ox + i, oy - 6), Offset(ox + i, oy + 8), finPaint);
    }

    // Drum konservator minyak pendingin di atas tangki
    final drumPaint = Paint()..color = const Color(0xFF607D8B);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(ox - 8, oy - 14, 16, 5), const Radius.circular(2)),
      drumPaint,
    );

    // Bushing Isolator Keramik Tegangan Tinggi (3 isolator bergelombang)
    final bushingPaint = Paint()..color = const Color(0xFFD7CCC8);
    final capPaint = Paint()..color = const Color(0xFFFFB300);
    for (int i = -6; i <= 6; i += 6) {
      canvas.drawRect(Rect.fromLTWH(ox + i - 1.5, oy - 22, 3, 8), bushingPaint);
      canvas.drawCircle(Offset(ox + i, oy - 22), 2.0, capPaint);
    }

    // Menara Gantry Baja Lattice di samping
    final towerPaint = Paint()
      ..color = const Color(0xFF90A4AE)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(ox + 13, oy + 10), Offset(ox + 13, oy - 28), towerPaint);
    canvas.drawLine(Offset(ox + 7, oy - 26), Offset(ox + 19, oy - 26), towerPaint);
    canvas.drawLine(Offset(ox + 8, oy - 14), Offset(ox + 18, oy - 24), towerPaint);

    // Plat Tanda Bahaya Listrik Tegangan Tinggi (Yellow Warning Badge ⚡)
    canvas.drawRect(Rect.fromLTWH(ox - 3, oy, 6, 6), Paint()..color = const Color(0xFFFFD600));
    final boltPath = Path()
      ..moveTo(ox, oy + 1)
      ..lineTo(ox - 1.5, oy + 3.5)
      ..lineTo(ox, oy + 3.5)
      ..lineTo(ox - 0.5, oy + 5)
      ..lineTo(ox + 1.5, oy + 2.5)
      ..lineTo(ox, oy + 2.5)
      ..close();
    canvas.drawPath(boltPath, Paint()..color = Colors.black);
  }

  // ─────────────────────────────────────────────────────────────
  // 5. SPRITE: TURBIN ANGIN (WIND TURBINE)
  // ─────────────────────────────────────────────────────────────

  void _drawPixelWindTurbine(Canvas canvas, double ox, double oy, Building b) {
    // Pondasi silinder beton
    canvas.drawOval(
      Rect.fromCenter(center: Offset(ox, oy + 16), width: 14, height: 6),
      Paint()..color = const Color(0xFF9E9E9E),
    );

    // Menara tiang kerucut putih aerodinamis (56 piksel tinggi)
    final towerPath = Path()
      ..moveTo(ox - 3.5, oy + 16)
      ..lineTo(ox + 3.5, oy + 16)
      ..lineTo(ox + 1.8, oy - 38)
      ..lineTo(ox - 1.8, oy - 38)
      ..close();
    canvas.drawPath(towerPath, Paint()..color = const Color(0xFFECEFF1));

    // Shading bayangan tiang sebelah kanan
    final towerShadow = Path()
      ..moveTo(ox, oy + 16)
      ..lineTo(ox + 3.5, oy + 16)
      ..lineTo(ox + 1.8, oy - 38)
      ..lineTo(ox, oy - 38)
      ..close();
    canvas.drawPath(towerShadow, Paint()..color = const Color(0xFFCFD8DC));

    // Pintu inspeksi dasar tiang
    canvas.drawRect(Rect.fromLTWH(ox - 1, oy + 10, 2, 5), Paint()..color = const Color(0xFF455A64));

    // Nacelle (rumah generator di puncak menara)
    final nacelleRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(ox - 5, oy - 43, 10, 6),
      const Radius.circular(2),
    );
    canvas.drawRRect(nacelleRect, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawRRect(
      nacelleRect,
      Paint()
        ..color = const Color(0xFF90A4AE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // Lampu peringatan penerbangan merah berkedip di atas nacelle
    canvas.drawCircle(Offset(ox, oy - 44), 1.5, Paint()..color = const Color(0xFFE53935));

    // Rotor hub tengah
    final hubOffset = Offset(ox - 3, oy - 40);
    canvas.drawCircle(hubOffset, 2.8, Paint()..color = const Color(0xFF78909C));

    // 3 Bilah Turbin Angin (Rotor Blades)
    final bladePaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    final bladeEdge = Paint()
      ..color = const Color(0xFFB0BEC5)
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    // Bilah 1 (arah atas)
    canvas.drawLine(hubOffset, Offset(ox - 3, oy - 62), bladePaint);
    canvas.drawLine(hubOffset, Offset(ox - 3, oy - 62), bladeEdge);

    // Bilah 2 (arah kanan-bawah)
    canvas.drawLine(hubOffset, Offset(ox + 16, oy - 30), bladePaint);
    canvas.drawLine(hubOffset, Offset(ox + 16, oy - 30), bladeEdge);

    // Bilah 3 (arah kiri-bawah)
    canvas.drawLine(hubOffset, Offset(ox - 20, oy - 30), bladePaint);
    canvas.drawLine(hubOffset, Offset(ox - 20, oy - 30), bladeEdge);
  }

  // ─────────────────────────────────────────────────────────────
  // 6. SPRITE: BATERAI ESS (UTILITY BATTERY STORAGE)
  // ─────────────────────────────────────────────────────────────

  void _drawPixelBattery(Canvas canvas, double ox, double oy, Building b) {
    // Kontainer ESS Modular (Mirip Tesla Megapack)
    final containerPath = Path()
      ..moveTo(ox - 16, oy + 4)
      ..lineTo(ox, oy + 12)
      ..lineTo(ox + 16, oy + 4)
      ..lineTo(ox + 16, oy - 10)
      ..lineTo(ox, oy - 18)
      ..lineTo(ox - 16, oy - 10)
      ..close();
    canvas.drawPath(containerPath, Paint()..color = const Color(0xFFECEFF1));

    // Dinding sisi kiri kontainer (shading)
    final leftWall = Path()
      ..moveTo(ox - 16, oy + 4)
      ..lineTo(ox, oy + 12)
      ..lineTo(ox, oy - 4)
      ..lineTo(ox - 16, oy - 10)
      ..close();
    canvas.drawPath(leftWall, Paint()..color = const Color(0xFFB0BEC5));

    // Dinding sisi kanan kontainer
    final rightWall = Path()
      ..moveTo(ox, oy + 12)
      ..lineTo(ox + 16, oy + 4)
      ..lineTo(ox + 16, oy - 10)
      ..lineTo(ox, oy - 4)
      ..close();
    canvas.drawPath(rightWall, Paint()..color = const Color(0xFFCFD8DC));

    // Kisi-kisi ventilasi pendingin AC di samping
    final ventPaint = Paint()
      ..color = const Color(0xFF455A64)
      ..strokeWidth = 0.8;
    for (double vy = -6; vy <= 0; vy += 2) {
      canvas.drawLine(Offset(ox - 13, oy + vy), Offset(ox - 3, oy + vy + 5), ventPaint);
    }

    // Bar Meter Indikator Kapasitas Baterai LED Digital (Glowing Green/Cyan)
    final ledPaint = Paint()..color = const Color(0xFF00E676);
    canvas.drawRect(Rect.fromLTWH(ox + 3, oy - 2, 10, 2), ledPaint);
    canvas.drawRect(Rect.fromLTWH(ox + 3, oy + 1, 10, 2), ledPaint);
    canvas.drawRect(Rect.fromLTWH(ox + 3, oy + 4, 10, 2), ledPaint);

    // Logo baterai kecil pada badan
    canvas.drawCircle(Offset(ox - 8, oy - 4), 2.0, Paint()..color = const Color(0xFF2E7D32));
  }

  // ─────────────────────────────────────────────────────────────
  // 7. SPRITE: PLTA MIKROHIDRO (HYDROPOWER)
  // ─────────────────────────────────────────────────────────────

  void _drawPixelHydro(Canvas canvas, double ox, double oy, Building b) {
    // Gedung powerhouse turbin beton kokoh
    final houseRect = Rect.fromLTWH(ox - 14, oy - 12, 28, 20);
    canvas.drawRect(houseRect, Paint()..color = const Color(0xFF607D8B));
    canvas.drawRect(
      Rect.fromLTWH(ox - 14, oy - 16, 28, 6),
      Paint()..color = const Color(0xFF455A64),
    );

    // Pipa Penstock silinder baja besar yang menyalurkan air
    final pipePaint = Paint()
      ..color = const Color(0xFF37474F)
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(ox - 16, oy - 8), Offset(ox - 4, oy + 10), pipePaint);

    // Saluran buang air deras (tailrace) dengan busa ombak putih
    final foamPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(ox - 4, oy + 12), Offset(ox + 12, oy + 16), foamPaint);
    canvas.drawLine(Offset(ox - 2, oy + 14), Offset(ox + 14, oy + 18), foamPaint);

    // Menara insulator kabel output pada atap
    canvas.drawRect(Rect.fromLTWH(ox + 2, oy - 22, 4, 8), Paint()..color = const Color(0xFF90A4AE));
    canvas.drawCircle(Offset(ox + 4, oy - 22), 2, Paint()..color = const Color(0xFFFFB300));
  }

  // ─────────────────────────────────────────────────────────────
  // 8. SPRITE: TIANG & KABEL LISTRIK (POWER LINE TRANSMISSION)
  // ─────────────────────────────────────────────────────────────

  void _drawPixelPowerLine(Canvas canvas, double ox, double oy, Building b) {
    // Tiang listrik beton/kayu vertikal
    final polePaint = Paint()
      ..color = const Color(0xFF5D4037)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.square;
    canvas.drawLine(Offset(ox, oy + 14), Offset(ox, oy - 20), polePaint);

    // Palang horizontal (crossarm)
    final armPaint = Paint()
      ..color = const Color(0xFF3E2723)
      ..strokeWidth = 2.0;
    canvas.drawLine(Offset(ox - 10, oy - 16), Offset(ox + 10, oy - 16), armPaint);

    // Insulator keramik gantung kaca
    final insPaint = Paint()..color = const Color(0xFF80DEEA);
    canvas.drawCircle(Offset(ox - 9, oy - 14), 1.5, insPaint);
    canvas.drawCircle(Offset(ox, oy - 18), 1.5, insPaint);
    canvas.drawCircle(Offset(ox + 9, oy - 14), 1.5, insPaint);

    // Tabung transformator distribusi tiang
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(ox + 2, oy - 12, 5, 8), const Radius.circular(1)),
      Paint()..color = const Color(0xFF78909C),
    );

    // Kabel transmisi listrik melengkung (catenary sagging wires)
    final wirePaint = Paint()
      ..color = const Color(0xFF212121)
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;

    final leftWire = Path()
      ..moveTo(ox - 9, oy - 14)
      ..quadraticBezierTo(ox - 20, oy - 8, ox - 32, oy - 2);
    final rightWire = Path()
      ..moveTo(ox + 9, oy - 14)
      ..quadraticBezierTo(ox + 20, oy - 8, ox + 32, oy - 2);

    canvas.drawPath(leftWire, wirePaint);
    canvas.drawPath(rightWire, wirePaint);
  }

  // ─────────────────────────────────────────────────────────────
  // 9. SPRITE: RUMAH WARGA (RESIDENTIAL HOUSE)
  // ─────────────────────────────────────────────────────────────

  void _drawPixelHouse(Canvas canvas, double ox, double oy, Building b) {
    // Dinding rumah krem/timber
    final wallPaint = Paint()..color = const Color(0xFFFFE0B2);
    final wallShadow = Paint()..color = const Color(0xFFFFCC80);

    // Sisi kiri dinding
    final leftWall = Path()
      ..moveTo(ox - 14, oy + 6)
      ..lineTo(ox, oy + 13)
      ..lineTo(ox, oy + 2)
      ..lineTo(ox - 14, oy - 5)
      ..close();
    canvas.drawPath(leftWall, wallPaint);

    // Sisi kanan dinding
    final rightWall = Path()
      ..moveTo(ox, oy + 13)
      ..lineTo(ox + 14, oy + 6)
      ..lineTo(ox + 14, oy - 5)
      ..lineTo(ox, oy + 2)
      ..close();
    canvas.drawPath(rightWall, wallShadow);

    // Pintu depan kayu
    canvas.drawRect(Rect.fromLTWH(ox - 6, oy + 3, 5, 8), Paint()..color = const Color(0xFF6D4C41));
    canvas.drawCircle(Offset(ox - 2.5, oy + 7), 0.7, Paint()..color = const Color(0xFFFFD54F));

    // Jendela kaca berpanel (Menyala kuning jika bertenaga, gelap jika blackout)
    final windowColor = b.isPowered ? const Color(0xFFFFF59D) : const Color(0xFF37474F);
    canvas.drawRect(Rect.fromLTWH(ox + 4, oy + 2, 6, 6), Paint()..color = windowColor);
    canvas.drawRect(
      Rect.fromLTWH(ox + 4, oy + 2, 6, 6),
      Paint()
        ..color = const Color(0xFF8D6E63)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // Atap genteng segitiga merah bata (pitched terracotta roof)
    final roofPath = Path()
      ..moveTo(ox, oy - 18) // puncak bubungan atap
      ..lineTo(ox + 16, oy - 7)
      ..lineTo(ox, oy + 1)
      ..lineTo(ox - 16, oy - 7)
      ..close();
    canvas.drawPath(roofPath, Paint()..color = const Color(0xFFD84315));

    // Shading sisi kanan atap
    final roofRight = Path()
      ..moveTo(ox, oy - 18)
      ..lineTo(ox + 16, oy - 7)
      ..lineTo(ox, oy + 1)
      ..close();
    canvas.drawPath(roofRight, Paint()..color = const Color(0xFFBF360C));

    // Panel Surya Atap (Rooftop Solar PV khas Eco-House sesuai Gambar Referensi)
    final solarRoofPath = Path()
      ..moveTo(ox - 3, oy - 14)
      ..lineTo(ox + 10, oy - 8)
      ..lineTo(ox + 2, oy - 3)
      ..lineTo(ox - 11, oy - 9)
      ..close();
    // Latar silikon biru kobalt
    canvas.drawPath(solarRoofPath, Paint()..color = const Color(0xFF0D47A1));
    // Bingkai aluminium
    canvas.drawPath(
      solarRoofPath,
      Paint()
        ..color = const Color(0xFF90CAF9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    // Garis sel fotovoltaik atap
    final roofGridPaint = Paint()
      ..color = const Color(0xFF64B5F6).withValues(alpha: 0.8)
      ..strokeWidth = 0.5;
    canvas.drawLine(Offset(ox - 7, oy - 11), Offset(ox + 6, oy - 5), roofGridPaint);
    canvas.drawLine(Offset(ox - 2, oy - 13), Offset(ox - 6, oy - 6), roofGridPaint);
    canvas.drawLine(Offset(ox + 4, oy - 10), Offset(ox, oy - 3), roofGridPaint);
    // Kilau pantulan cahaya kaca
    canvas.drawLine(
      Offset(ox - 9, oy - 9),
      Offset(ox + 1, oy - 13),
      Paint()..color = Colors.white.withValues(alpha: 0.6)..strokeWidth = 1.0,
    );

    // Cerobong asap bata di atap
    canvas.drawRect(Rect.fromLTWH(ox + 6, oy - 16, 4, 6), Paint()..color = const Color(0xFF8D6E63));
  }

  // ─────────────────────────────────────────────────────────────
  // 10. SPRITE: FASILITAS PUBLIK (PUSKESMAS / SEKOLAH)
  // ─────────────────────────────────────────────────────────────

  void _drawPixelPublicFacility(Canvas canvas, double ox, double oy, Building b) {
    // Gedung bertingkat 2 modern putih bersih
    final leftWall = Path()
      ..moveTo(ox - 18, oy + 6)
      ..lineTo(ox, oy + 15)
      ..lineTo(ox, oy - 8)
      ..lineTo(ox - 18, oy - 17)
      ..close();
    canvas.drawPath(leftWall, Paint()..color = const Color(0xFFFFFFFF));

    final rightWall = Path()
      ..moveTo(ox, oy + 15)
      ..lineTo(ox + 18, oy + 6)
      ..lineTo(ox + 18, oy - 17)
      ..lineTo(ox, oy - 8)
      ..close();
    canvas.drawPath(rightWall, Paint()..color = const Color(0xFFE0E0E0));

    // Atap dak beton datar dengan gravel
    final roofPath = Path()
      ..moveTo(ox, oy - 18)
      ..lineTo(ox + 18, oy - 9)
      ..lineTo(ox, oy)
      ..lineTo(ox - 18, oy - 9)
      ..close();
    canvas.drawPath(roofPath, Paint()..color = const Color(0xFFB0BEC5));

    // Lambang Palang Merah Medis / Puskesmas ➕
    final crossPaint = Paint()..color = const Color(0xFFE53935);
    canvas.drawRect(Rect.fromLTWH(ox - 8, oy - 6, 6, 2), crossPaint);
    canvas.drawRect(Rect.fromLTWH(ox - 6, oy - 8, 2, 6), crossPaint);

    // Pintu kaca ganda
    canvas.drawRect(Rect.fromLTWH(ox - 7, oy + 6, 6, 7), Paint()..color = const Color(0xFF81D4FA));

    // Deretan jendela lantai 1 & 2 (Menyala jika bertenaga)
    final winColor = b.isPowered ? const Color(0xFFFFF9C4) : const Color(0xFF455A64);
    for (double wx = 3; wx <= 11; wx += 5) {
      canvas.drawRect(Rect.fromLTWH(ox + wx, oy + 4, 3, 4), Paint()..color = winColor);
      canvas.drawRect(Rect.fromLTWH(ox + wx, oy - 3, 3, 4), Paint()..color = winColor);
    }

    // Unit AC Kompresor di atap
    canvas.drawRect(Rect.fromLTWH(ox + 4, oy - 13, 6, 4), Paint()..color = const Color(0xFF78909C));
  }

  // ─────────────────────────────────────────────────────────────
  // 11. SPRITE: PABRIK / COLD STORAGE INDUSTRI
  // ─────────────────────────────────────────────────────────────

  void _drawPixelFactory(Canvas canvas, double ox, double oy, Building b) {
    // Gedung industri baja (sawtooth warehouse)
    final leftWall = Path()
      ..moveTo(ox - 18, oy + 6)
      ..lineTo(ox, oy + 15)
      ..lineTo(ox, oy - 6)
      ..lineTo(ox - 18, oy - 15)
      ..close();
    canvas.drawPath(leftWall, Paint()..color = const Color(0xFF607D8B));

    final rightWall = Path()
      ..moveTo(ox, oy + 15)
      ..lineTo(ox + 18, oy + 6)
      ..lineTo(ox + 18, oy - 15)
      ..lineTo(ox, oy - 6)
      ..close();
    canvas.drawPath(rightWall, Paint()..color = const Color(0xFF455A64));

    // Atap gerigi industri (sawtooth roof)
    final roof = Path()
      ..moveTo(ox - 18, oy - 15)
      ..lineTo(ox - 6, oy - 22)
      ..lineTo(ox - 6, oy - 15)
      ..lineTo(ox + 6, oy - 22)
      ..lineTo(ox + 6, oy - 15)
      ..lineTo(ox + 18, oy - 15)
      ..lineTo(ox, oy - 6)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFF90A4AE));

    // Pintu garasi bongkar muat kargo (dengan garis hazard kuning-hitam)
    canvas.drawRect(Rect.fromLTWH(ox - 8, oy + 4, 8, 8), Paint()..color = const Color(0xFF37474F));
    canvas.drawRect(Rect.fromLTWH(ox - 8, oy + 11, 8, 2), Paint()..color = const Color(0xFFFFD600));

    // Cerobong asap pabrik bata tinggi dengan filter ramah lingkungan
    canvas.drawRect(Rect.fromLTWH(ox + 10, oy - 28, 4, 18), Paint()..color = const Color(0xFF8D6E63));
    canvas.drawOval(
      Rect.fromCenter(center: Offset(ox + 12, oy - 28), width: 6, height: 2),
      Paint()..color = const Color(0xFFCFD8DC),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // 12. SPRITE: POHON (THEOTOWN STYLE PIXEL TREE)
  // ─────────────────────────────────────────────────────────────

  void _drawPixelTree(Canvas canvas, double ox, double oy, [int variant = 0]) {
    // Batang kayu pohon
    final trunkPath = Path()
      ..moveTo(ox - 2, oy + 12)
      ..lineTo(ox + 2, oy + 12)
      ..lineTo(ox + 1.5, oy - 2)
      ..lineTo(ox - 1.5, oy - 2)
      ..close();
    canvas.drawPath(trunkPath, Paint()..color = const Color(0xFF5D4037));

    if (variant == 1) {
      // Pohon Pinus / Cemara Hijau Pegunungan (Coniferous Pine Tree sesuai Gambar Referensi)
      final pineBottom = Path()
        ..moveTo(ox, oy - 14)
        ..lineTo(ox + 10, oy + 2)
        ..lineTo(ox - 10, oy + 2)
        ..close();
      final pineMid = Path()
        ..moveTo(ox, oy - 20)
        ..lineTo(ox + 8, oy - 7)
        ..lineTo(ox - 8, oy - 7)
        ..close();
      final pineTop = Path()
        ..moveTo(ox, oy - 27)
        ..lineTo(ox + 6, oy - 15)
        ..lineTo(ox - 6, oy - 15)
        ..close();

      canvas.drawPath(pineBottom, Paint()..color = const Color(0xFF1B5E20));
      canvas.drawPath(pineMid, Paint()..color = const Color(0xFF2E7D32));
      canvas.drawPath(pineTop, Paint()..color = const Color(0xFF388E3C));

      // Shading sisi kanan pinus
      canvas.drawPath(
        Path()
          ..moveTo(ox, oy - 27)
          ..lineTo(ox + 6, oy - 15)
          ..lineTo(ox, oy - 15)
          ..close(),
        Paint()..color = const Color(0xFF1B5E20).withValues(alpha: 0.5),
      );
    } else {
      // Tajuk daun bertingkat isometrik (Cluster pixel art)
      final cluster1 = Rect.fromCenter(center: Offset(ox, oy - 4), width: 18, height: 14);
      final cluster2 = Rect.fromCenter(center: Offset(ox - 2, oy - 11), width: 14, height: 12);
      final cluster3 = Rect.fromCenter(center: Offset(ox + 1, oy - 17), width: 10, height: 10);

      // Bayangan bawah tajuk
      canvas.drawOval(cluster1, Paint()..color = const Color(0xFF1B5E20));
      canvas.drawOval(cluster2, Paint()..color = const Color(0xFF2E7D32));
      canvas.drawOval(cluster3, Paint()..color = const Color(0xFF388E3C));

      // Highlight sinar matahari di pucuk daun
      canvas.drawOval(
        Rect.fromCenter(center: Offset(ox - 1, oy - 19), width: 6, height: 5),
        Paint()..color = const Color(0xFF81C784),
      );
    }
  }

  // ─────────────────────────────────────────────────────────────
  // 13. OVERLAY STATUS & BADGES
  // ─────────────────────────────────────────────────────────────

  void _drawSelectionRing(Canvas canvas, double ox, double oy) {
    final ringPaint = Paint()
      ..color = AppColors.orangeAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawOval(
      Rect.fromCenter(center: Offset(ox, oy + 16), width: 34, height: 18),
      ringPaint,
    );
  }

  void _drawDisconnectedBadge(Canvas canvas, double ox, double oy) {
    // Lingkaran merah peringatan
    canvas.drawCircle(Offset(ox, oy), 7, Paint()..color = AppColors.errorRed);
    // Tanda silang putih
    final xPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(ox - 3, oy - 3), Offset(ox + 3, oy + 3), xPaint);
    canvas.drawLine(Offset(ox + 3, oy - 3), Offset(ox - 3, oy + 3), xPaint);
  }

  void _drawEnergyBadge(Canvas canvas, double ox, double oy, String text) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: AppColors.emeraldGreen,
          fontSize: 8,
          fontWeight: FontWeight.w900,
          shadows: [
            Shadow(color: Colors.black, blurRadius: 3),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(ox - tp.width / 2, oy));
  }

  @override
  bool shouldRepaint(IsometricMapPainter old) =>
      old.buildings != buildings ||
      old.selectedBuilding != selectedBuilding ||
      old.cameraX != cameraX ||
      old.cameraY != cameraY ||
      old.zoom != zoom ||
      old.hoverGridX != hoverGridX ||
      old.hoverGridY != hoverGridY ||
      old.selectedTool != selectedTool ||
      old.highlightTile != highlightTile ||
      old.tutorialPulse != tutorialPulse;
}
