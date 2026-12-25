import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/routes/app_routes.dart';

/// Layar / Dialog kelulusan tutorial interaktif ENERGIA
class TutorialCompletionScreen extends StatelessWidget {
  final VoidCallback onRestart;
  final VoidCallback onExit;

  const TutorialCompletionScreen({
    super.key,
    required this.onRestart,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.85),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 440),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF14241B),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.emeraldGreen, width: 2),
            boxShadow: [
              BoxShadow(
                color: AppColors.emeraldGreen.withValues(alpha: 0.3),
                blurRadius: 24,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Badge Trofi Emas
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.emeraldGreen.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.emeraldGreen, width: 2),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.orangeAccent,
                  size: 44,
                ),
              ),

              const SizedBox(height: 16),

              const Text(
                'CONGRATULATIONS!',
                style: TextStyle(
                  color: AppColors.emeraldGreen,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.0,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                'Pelatihan Selesai!',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Kamu telah menguasai seluruh mekanisme dasar rekayasa microgrid dan tata kota isometrik ENERGIA.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 18),

              // Ringkasan Materi yang Dikuasai
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Column(
                  children: [
                    _buildPillarItem(Icons.layers_rounded, 'Peta Isometrik 2D & Grid Navigasi'),
                    const SizedBox(height: 6),
                    _buildPillarItem(Icons.solar_power_rounded, 'Pembangkit Energi Bersih (PLTS/PLTB)'),
                    const SizedBox(height: 6),
                    _buildPillarItem(Icons.electrical_services_rounded, 'Jaringan Transmisi Kabel & Gardu (BFS)'),
                    const SizedBox(height: 6),
                    _buildPillarItem(Icons.battery_charging_full_rounded, 'Penyimpanan Baterai ESS (Zero Blackout)'),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Banner Akses Free Play Terbuka
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.emeraldGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.emeraldGreen.withValues(alpha: 0.5)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_open_rounded, color: AppColors.emeraldGreen, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Akses Penuh Permainan Mandiri (Free Play) & Misi Resmi Terbuka!',
                        style: TextStyle(
                          color: AppColors.softMint,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Tombol Tindakan
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: onRestart,
                      child: const Text(
                        'Ulangi Tutorial',
                        style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emeraldGreen,
                        foregroundColor: AppColors.darkNavy,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                      ),
                      icon: const Icon(Icons.rocket_launch_rounded, size: 18),
                      label: const Text(
                        'Mulai Free Play',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, AppRoutes.levels);
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              TextButton(
                onPressed: onExit,
                child: Text(
                  'Kembali ke Beranda',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPillarItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.emeraldGreen),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.softMint,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.emeraldGreen),
      ],
    );
  }
}

