import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../models/city_state.dart';
import '../models/mission.dart';
import '../widgets/primary_button.dart';

/// Dialog kemenangan misi
class MissionCompleteOverlay extends StatelessWidget {
  final Mission mission;
  final CityState cityState;
  final VoidCallback onContinue;

  const MissionCompleteOverlay({
    super.key,
    required this.mission,
    required this.cityState,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final es = cityState.energyState;

    return Container(
      color: Colors.black.withValues(alpha: 0.6),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryGreen.withValues(alpha: 0.3),
                blurRadius: 32,
                spreadRadius: 4,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Trophy icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.softMint,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.emeraldGreen.withValues(alpha: 0.4),
                      blurRadius: 20,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: AppColors.emeraldGreen,
                  size: 44,
                ),
              ),
              const SizedBox(height: 20),

              const Text(
                'MISI SELESAI!',
                style: TextStyle(
                  color: AppColors.primaryGreen,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                mission.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 20),

              // Stars
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star_rounded, color: AppColors.orangeAccent, size: 36),
                  Icon(Icons.star_rounded, color: AppColors.orangeAccent, size: 36),
                  Icon(Icons.star_rounded, color: AppColors.orangeAccent, size: 36),
                ],
              ),
              const SizedBox(height: 20),

              // Stats box
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Column(
                  children: [
                    _statRow('Produksi Energi',
                        '${es.totalProductionKw.toStringAsFixed(1)} kW'),
                    const SizedBox(height: 6),
                    _statRow('Target Misi',
                        '${mission.energyTarget.toStringAsFixed(0)} kW'),
                    const SizedBox(height: 6),
                    _statRow('Bangunan Terbangun',
                        '${cityState.buildings.length}'),
                    const SizedBox(height: 6),
                    _statRow('Saldo Tersisa', '\$${cityState.money}'),
                    const SizedBox(height: 6),
                    _statRow('Skor Diperoleh', '+250 Poin'),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                label: 'Kembali ke Pilihan Level',
                icon: Icons.arrow_back_rounded,
                onPressed: onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.secondaryText, fontSize: 12)),
        Text(value,
            style: const TextStyle(
                color: AppColors.primaryText,
                fontSize: 12,
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}
