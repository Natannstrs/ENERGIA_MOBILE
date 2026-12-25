import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Widget yang merender cuplikan miniatur kota isometrik 2D di halaman Beranda
/// Terinspirasi dari pemandangan eco-city TheoTown: Pegunungan salju, turbin angin, panel surya atap & darat, sungai, dan mobil EV.
class MiniIsometricPreview extends StatelessWidget {
  final double height;

  const MiniIsometricPreview({
    super.key,
    this.height = 175,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0F1B14),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.emeraldGreen.withValues(alpha: 0.35), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // CustomPainter Mini Isometric Landscape Scene
            CustomPaint(
              size: Size(double.infinity, height),
              painter: _EcoCityScenePainter(),
            ),

            // Gradient Overlay at bottom for clean text legibility
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.88),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.solar_power_rounded, size: 14, color: AppColors.emeraldGreen),
                          SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'SIMULASI ECO-CITY ISOMETRIK 2D',
                              style: TextStyle(
                                color: AppColors.softMint,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primaryGreen, width: 0.8),
                      ),
                      child: const Text(
                        'TheoTown Style',
                        style: TextStyle(
                          color: AppColors.emeraldGreen,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Painter yang menggambar lanskap kota hijau isometrik 2D sesuai gambar referensi
class _EcoCityScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.44;

    // 0. Langit & Burung Terbang
    _drawSkyAndBirds(canvas, cx, size);

    // 1. Pegunungan Salju di Latar Belakang (Center-Top)
    _drawSnowMountain(canvas, cx, cy - 20);

    // 2. Tanah Isometrik Mengambang (Floating Green Island dengan Tebing Cokelat)
    _drawFloatingIsland(canvas, cx, cy);

    // 3. Sungai Biru Berkelok (Winding River)
    _drawRiver(canvas, cx, cy);

    // 4. Jalan Raya Aspal & Mobil EV Putih
    _drawRoadAndCar(canvas, cx, cy);

    // 5. Rumah-rumah Warga dengan Panel Surya Atap (Rooftop Solar)
    _drawEcoHouse(canvas, cx + 45, cy - 25);
    _drawEcoHouse(canvas, cx + 80, cy - 8);
    _drawEcoHouse(canvas, cx + 55, cy + 10);

    // 6. Ladang Panel Surya Tanah (Ground Photovoltaic Farm Array)
    _drawSolarFarm(canvas, cx - 75, cy + 22);

    // 7. Turbin Angin Aerodinamis Tinggi (Wind Turbines)
    _drawWindTurbine(canvas, cx - 85, cy - 10, 48);
    _drawWindTurbine(canvas, cx - 35, cy + 2, 44);
    _drawWindTurbine(canvas, cx + 15, cy + 24, 40);

    // 8. Hutan Pinus & Pepohonan Asri (Trees)
    _drawPineTree(canvas, cx - 55, cy - 28);
    _drawPineTree(canvas, cx - 40, cy - 35);
    _drawPineTree(canvas, cx + 40, cy - 45);
    _drawPineTree(canvas, cx + 65, cy - 38);
    _drawLeafyTree(canvas, cx + 100, cy - 20);
    _drawLeafyTree(canvas, cx + 85, cy + 25);
    _drawLeafyTree(canvas, cx - 20, cy + 38);
  }

  void _drawSkyAndBirds(Canvas canvas, double cx, Size size) {
    // Gradasi langit hijau gelap ke biru malam
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF0A140E), Color(0xFF112217)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), skyPaint);

    // Siluet kawanan burung terbang kecil
    final birdPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final birdOffsets = [
      Offset(cx - 95, 26),
      Offset(cx - 85, 22),
      Offset(cx - 75, 28),
      Offset(cx - 88, 33),
      Offset(cx - 68, 24),
    ];
    for (final b in birdOffsets) {
      final path = Path()
        ..moveTo(b.dx - 3, b.dy)
        ..quadraticBezierTo(b.dx - 1.5, b.dy - 2, b.dx, b.dy)
        ..quadraticBezierTo(b.dx + 1.5, b.dy - 2, b.dx + 3, b.dy);
      canvas.drawPath(path, birdPaint);
    }
  }

  void _drawSnowMountain(Canvas canvas, double cx, double cy) {
    // Sisi kiri gunung (abu-abu terang)
    final leftMountain = Path()
      ..moveTo(cx, cy - 56)
      ..lineTo(cx - 52, cy + 10)
      ..lineTo(cx, cy + 18)
      ..close();
    canvas.drawPath(leftMountain, Paint()..color = const Color(0xFF78909C));

    // Sisi kanan gunung (shading abu-abu gelap)
    final rightMountain = Path()
      ..moveTo(cx, cy - 56)
      ..lineTo(cx, cy + 18)
      ..lineTo(cx + 48, cy + 10)
      ..close();
    canvas.drawPath(rightMountain, Paint()..color = const Color(0xFF455A64));

    // Puncak salju putih (Snow-capped peak)
    final snowPeak = Path()
      ..moveTo(cx, cy - 56)
      ..lineTo(cx - 16, cy - 36)
      ..lineTo(cx - 8, cy - 38)
      ..lineTo(cx, cy - 33)
      ..lineTo(cx + 10, cy - 37)
      ..lineTo(cx + 14, cy - 35)
      ..close();
    canvas.drawPath(snowPeak, Paint()..color = const Color(0xFFECEFF1));

    // Shading salju sisi kanan
    final rightSnow = Path()
      ..moveTo(cx, cy - 56)
      ..lineTo(cx, cy - 33)
      ..lineTo(cx + 10, cy - 37)
      ..lineTo(cx + 14, cy - 35)
      ..close();
    canvas.drawPath(rightSnow, Paint()..color = const Color(0xFFCFD8DC));
  }

  void _drawFloatingIsland(Canvas canvas, double cx, double cy) {
    // Lapisan permukaan rumput isometrik hijau
    const w = 110.0;
    const h = 55.0;

    final grassPlateau = Path()
      ..moveTo(cx, cy - h)
      ..lineTo(cx + w, cy)
      ..lineTo(cx, cy + h)
      ..lineTo(cx - w, cy)
      ..close();
    canvas.drawPath(grassPlateau, Paint()..color = const Color(0xFF43A047));

    // Garis kontur rumput hijau muda
    final innerGrass = Path()
      ..moveTo(cx, cy - h + 6)
      ..lineTo(cx + w - 12, cy)
      ..lineTo(cx, cy + h - 6)
      ..lineTo(cx - w + 12, cy)
      ..close();
    canvas.drawPath(innerGrass, Paint()..color = const Color(0xFF4CAF50));

    // Tebing tanah/tanah liat cokelat isometrik di bagian bawah (Strata Bumi)
    final leftCliff = Path()
      ..moveTo(cx - w, cy)
      ..lineTo(cx, cy + h)
      ..lineTo(cx, cy + h + 18)
      ..lineTo(cx - w, cy + 18)
      ..close();
    canvas.drawPath(leftCliff, Paint()..color = const Color(0xFF5D4037));

    final rightCliff = Path()
      ..moveTo(cx, cy + h)
      ..lineTo(cx + w, cy)
      ..lineTo(cx + w, cy + 18)
      ..lineTo(cx, cy + h + 18)
      ..close();
    canvas.drawPath(rightCliff, Paint()..color = const Color(0xFF3E2723));

    // Tekstur strata lapisan batu di tebing
    final strataPaint = Paint()
      ..color = const Color(0xFF795548)
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(cx - w + 10, cy + 8), Offset(cx - 10, cy + h + 8), strataPaint);
    canvas.drawLine(Offset(cx + 10, cy + h + 8), Offset(cx + w - 10, cy + 8), strataPaint);
  }

  void _drawRiver(Canvas canvas, double cx, double cy) {
    // Aliran air sungai biru cerah berkelok dari lereng gunung ke kanan
    final riverPath = Path()
      ..moveTo(cx + 10, cy - 24)
      ..quadraticBezierTo(cx + 35, cy - 14, cx + 55, cy - 8)
      ..quadraticBezierTo(cx + 80, cy - 2, cx + 110, cy + 4)
      ..lineTo(cx + 105, cy + 12)
      ..quadraticBezierTo(cx + 75, cy + 6, cx + 50, cy - 1)
      ..quadraticBezierTo(cx + 30, cy - 6, cx + 5, cy - 16)
      ..close();

    canvas.drawPath(riverPath, Paint()..color = const Color(0xFF039BE5));

    // Riak ombak air putih tipis
    final ripple = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(cx + 25, cy - 13), Offset(cx + 35, cy - 10), ripple);
    canvas.drawLine(Offset(cx + 65, cy), Offset(cx + 78, cy + 3), ripple);
  }

  void _drawRoadAndCar(Canvas canvas, double cx, double cy) {
    // Jalur aspal abu-abu memotong kota secara diagonal
    final roadPath = Path()
      ..moveTo(cx - 105, cy - 14)
      ..lineTo(cx - 90, cy - 20)
      ..lineTo(cx + 30, cy + 42)
      ..lineTo(cx + 15, cy + 48)
      ..close();
    canvas.drawPath(roadPath, Paint()..color = const Color(0xFF37474F));

    // Garis marka putus-putus tengah jalan (putih)
    final markPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(cx - 85, cy - 12), Offset(cx - 72, cy - 6), markPaint);
    canvas.drawLine(Offset(cx - 55, cy + 2), Offset(cx - 42, cy + 8), markPaint);
    canvas.drawLine(Offset(cx - 25, cy + 16), Offset(cx - 12, cy + 22), markPaint);
    canvas.drawLine(Offset(cx + 5, cy + 30), Offset(cx + 18, cy + 36), markPaint);

    // Mobil Listrik (EV) Mini Putih di jalan
    final carX = cx - 45;
    final carY = cy + 4;
    // Badan mobil putih
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(carX - 8, carY - 4, 16, 7), const Radius.circular(2.5)),
      Paint()..color = const Color(0xFFECEFF1),
    );
    // Kaca kabin mobil biru muda
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(carX - 4, carY - 3, 8, 4), const Radius.circular(1.5)),
      Paint()..color = const Color(0xFF4FC3F7),
    );
    // Roda hitam kecil
    canvas.drawCircle(Offset(carX - 5, carY + 3), 1.3, Paint()..color = const Color(0xFF212121));
    canvas.drawCircle(Offset(carX + 5, carY + 3), 1.3, Paint()..color = const Color(0xFF212121));
  }

  void _drawEcoHouse(Canvas canvas, double x, double y) {
    // Dinding rumah krem/timber
    canvas.drawRect(Rect.fromLTWH(x - 9, y - 5, 18, 11), Paint()..color = const Color(0xFFFFE0B2));

    // Atap genteng terakota
    final roof = Path()
      ..moveTo(x, y - 15)
      ..lineTo(x + 11, y - 5)
      ..lineTo(x - 11, y - 5)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFD84315));

    // Panel Surya Atap Biru (Rooftop PV khas eco-city sesuai gambar referensi)
    final solarRoof = Path()
      ..moveTo(x - 2, y - 13)
      ..lineTo(x + 8, y - 8)
      ..lineTo(x + 2, y - 5)
      ..lineTo(x - 8, y - 9)
      ..close();
    canvas.drawPath(solarRoof, Paint()..color = const Color(0xFF0D47A1));
    canvas.drawPath(
      solarRoof,
      Paint()
        ..color = const Color(0xFF80D8FF).withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6,
    );
    // Garis kisi sel fotovoltaik atap
    canvas.drawLine(Offset(x - 4, y - 10), Offset(x + 4, y - 6), Paint()..color = const Color(0xFF40C4FF)..strokeWidth = 0.5);

    // Pintu kayu
    canvas.drawRect(Rect.fromLTWH(x - 3, y + 1, 4, 5), Paint()..color = const Color(0xFF6D4C41));
    // Jendela menyala kuning hangat
    canvas.drawRect(Rect.fromLTWH(x + 3, y - 2, 3, 3), Paint()..color = const Color(0xFFFFF59D));
  }

  void _drawSolarFarm(Canvas canvas, double x, double y) {
    // Array 3 baris panel surya tanah miring biru tua
    for (int row = 0; row < 3; row++) {
      final rx = x + row * 10;
      final ry = y + row * 6;

      // Rangka kaki penopang baja
      final legPaint = Paint()
        ..color = const Color(0xFF78909C)
        ..strokeWidth = 1.2;
      canvas.drawLine(Offset(rx - 12, ry + 4), Offset(rx - 12, ry - 3), legPaint);
      canvas.drawLine(Offset(rx + 12, ry + 4), Offset(rx + 12, ry - 3), legPaint);

      // Panel miring
      final panel = Path()
        ..moveTo(rx - 16, ry - 5)
        ..lineTo(rx + 16, ry - 5)
        ..lineTo(rx + 12, ry + 5)
        ..lineTo(rx - 12, ry + 5)
        ..close();
      canvas.drawPath(panel, Paint()..color = const Color(0xFF0D47A1));
      canvas.drawPath(
        panel,
        Paint()
          ..color = const Color(0xFFCFD8DC)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );

      // Garis sel silikon wafer
      final linePaint = Paint()
        ..color = const Color(0xFF80D8FF).withValues(alpha: 0.8)
        ..strokeWidth = 0.5;
      canvas.drawLine(Offset(rx - 14, ry), Offset(rx + 14, ry), linePaint);
      canvas.drawLine(Offset(rx - 5, ry - 5), Offset(rx - 4, ry + 5), linePaint);
      canvas.drawLine(Offset(rx + 5, ry - 5), Offset(rx + 4, ry + 5), linePaint);

      // Pantulan kilau kaca surya
      canvas.drawLine(
        Offset(rx - 10, ry + 3),
        Offset(rx + 6, ry - 4),
        Paint()..color = Colors.white.withValues(alpha: 0.5)..strokeWidth = 1.0,
      );
    }
  }

  void _drawWindTurbine(Canvas canvas, double x, double y, double height) {
    // Tiang meruncing putih
    final pole = Path()
      ..moveTo(x - 2.5, y + 6)
      ..lineTo(x + 2.5, y + 6)
      ..lineTo(x + 1.2, y - height)
      ..lineTo(x - 1.2, y - height)
      ..close();
    canvas.drawPath(pole, Paint()..color = const Color(0xFFECEFF1));

    // Nacelle silinder putih
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x - 4, y - height - 3, 8, 5), const Radius.circular(2)),
      Paint()..color = Colors.white,
    );

    // Lampu hazard merah puncak
    canvas.drawCircle(Offset(x, y - height - 4), 1.2, Paint()..color = const Color(0xFFE53935));

    // Rotor hub
    final hub = Offset(x - 2, y - height - 1);
    canvas.drawCircle(hub, 2.2, Paint()..color = const Color(0xFF78909C));

    // 3 Bilah baling-baling aerodinamis panjang
    final bladePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final bladeLen = height * 0.45;
    canvas.drawLine(hub, Offset(hub.dx, hub.dy - bladeLen), bladePaint);
    canvas.drawLine(hub, Offset(hub.dx + bladeLen * 0.86, hub.dy + bladeLen * 0.5), bladePaint);
    canvas.drawLine(hub, Offset(hub.dx - bladeLen * 0.86, hub.dy + bladeLen * 0.5), bladePaint);
  }

  void _drawPineTree(Canvas canvas, double x, double y) {
    // Batang
    canvas.drawRect(Rect.fromLTWH(x - 1.2, y - 2, 2.4, 6), Paint()..color = const Color(0xFF5D4037));
    // 3 tingkat cemara
    final p1 = Path()..moveTo(x, y - 10)..lineTo(x + 6, y)..lineTo(x - 6, y)..close();
    final p2 = Path()..moveTo(x, y - 16)..lineTo(x + 5, y - 6)..lineTo(x - 5, y - 6)..close();
    final p3 = Path()..moveTo(x, y - 22)..lineTo(x + 4, y - 12)..lineTo(x - 4, y - 12)..close();
    canvas.drawPath(p1, Paint()..color = const Color(0xFF1B5E20));
    canvas.drawPath(p2, Paint()..color = const Color(0xFF2E7D32));
    canvas.drawPath(p3, Paint()..color = const Color(0xFF388E3C));
  }

  void _drawLeafyTree(Canvas canvas, double x, double y) {
    // Batang
    canvas.drawRect(Rect.fromLTWH(x - 1.5, y - 2, 3, 7), Paint()..color = const Color(0xFF5D4037));
    // Tajuk daun bulat berlapis
    canvas.drawCircle(Offset(x, y - 8), 7, Paint()..color = const Color(0xFF2E7D32));
    canvas.drawCircle(Offset(x - 2, y - 10), 5.5, Paint()..color = const Color(0xFF388E3C));
    canvas.drawCircle(Offset(x + 1, y - 12), 3.5, Paint()..color = const Color(0xFF66BB6A));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
