import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/constants/app_colors.dart';
import '../game/city_game_controller.dart';

/// Kontrol Zoom Mengambang (Floating Zoom Controls) khusus antarmuka mobile & tablet
class GameZoomControls extends StatelessWidget {
  final CityGameController controller;

  const GameZoomControls({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final zoomPct = controller.zoomPercentage;
    final isMinZoom = controller.zoom <= CityGameController.minZoom + 0.01;
    final isMaxZoom = controller.zoom >= CityGameController.maxZoom - 0.01;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xE614241B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.emeraldGreen.withValues(alpha: 0.35), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 1. Tombol Zoom In (+)
          _buildZoomButton(
            icon: Icons.add_rounded,
            tooltip: 'Perbesar Peta (+)',
            disabled: isMaxZoom,
            onTap: () {
              HapticFeedback.selectionClick();
              controller.zoomIn();
            },
          ),

          // 2. Persentase Zoom (Ketuk untuk Reset ke 100%)
          InkWell(
            onTap: () {
              HapticFeedback.mediumImpact();
              controller.setZoom(1.0);
            },
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              margin: const EdgeInsets.symmetric(vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '$zoomPct%',
                style: const TextStyle(
                  color: AppColors.softMint,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ),
          ),

          // 3. Tombol Zoom Out (-)
          _buildZoomButton(
            icon: Icons.remove_rounded,
            tooltip: 'Perkecil Peta (-)',
            disabled: isMinZoom,
            onTap: () {
              HapticFeedback.selectionClick();
              controller.zoomOut();
            },
          ),

          Container(
            width: 22,
            height: 1,
            color: Colors.white.withValues(alpha: 0.12),
            margin: const EdgeInsets.symmetric(vertical: 2),
          ),

          // 4. Tombol Reset Sudut Pandang / Pusatkan Kamera
          _buildZoomButton(
            icon: Icons.center_focus_strong_rounded,
            tooltip: 'Pusatkan Kamera',
            disabled: false,
            onTap: () {
              HapticFeedback.mediumImpact();
              controller.resetCamera();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildZoomButton({
    required IconData icon,
    required String tooltip,
    required bool disabled,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 20,
            color: disabled
                ? Colors.white.withValues(alpha: 0.25)
                : AppColors.softMint,
          ),
        ),
      ),
    );
  }
}

