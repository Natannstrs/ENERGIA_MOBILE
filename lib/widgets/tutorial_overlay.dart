import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../tutorial/tutorial_manager.dart';
import '../tutorial/tutorial_target_registry.dart';

/// Overlay panduan interaktif wajib yang melayang di atas peta permainan simulasi ENERGIA
class TutorialOverlay extends StatelessWidget {
  final TutorialManager manager;
  final VoidCallback onExit;
  /// Callback untuk Step 7: "Paham & Lanjut" (konfirmasi HUD dipahami)
  final VoidCallback? onConfirmStep;
  /// Callback untuk Step 9: "Periksa Kondisi" (validasi tantangan final)
  final VoidCallback? onCheckFinalChallenge;

  const TutorialOverlay({
    super.key,
    required this.manager,
    required this.onExit,
    this.onConfirmStep,
    this.onCheckFinalChallenge,
  });

  bool get _isHudTargeted {
    final t = manager.activeTargetId;
    return t == TutorialTargetId.productionIndicator ||
        t == TutorialTargetId.consumptionIndicator ||
        t == TutorialTargetId.batteryIndicator ||
        t == TutorialTargetId.gridConnectionIndicator ||
        t == TutorialTargetId.targetStatusBar;
  }

  @override
  Widget build(BuildContext context) {
    final step = manager.currentStep;

    return SafeArea(
      child: Stack(
        children: [
          // ─── Instruction Floating Card ───
          Positioned(
            left: 14,
            right: 14,
            top: _isHudTargeted ? 98 : 10,
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF14241B).withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.emeraldGreen, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Baris 1: Step Indicator, Progress, Exit (Jeda & Simpan)
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'TAHAP ${manager.currentStepNumber}/${manager.totalSteps}',
                            style: const TextStyle(
                              color: AppColors.darkNavy,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: manager.progressPercent,
                              backgroundColor: Colors.white.withValues(alpha: 0.1),
                              valueColor: const AlwaysStoppedAnimation(AppColors.emeraldGreen),
                              minHeight: 5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // Tombol Jeda (Progres Tersimpan Otomatis — tidak ada tombol Skip)
                        GestureDetector(
                          onTap: onExit,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.pause_circle_outline_rounded, size: 12, color: AppColors.softMint),
                                SizedBox(width: 4),
                                Text(
                                  'Jeda',
                                  style: TextStyle(color: AppColors.softMint, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Judul Langkah
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.school_rounded, size: 18, color: AppColors.orangeAccent),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                step.subtitle,
                                style: const TextStyle(
                                  color: AppColors.softMint,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    // Teks Instruksi Dinamis (Berubah mengikuti Substep Tindakan)
                    Text(
                      manager.activeInstruction,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),

                    // Feedback Error jika aksi salah atau terkunci
                    if (manager.errorMessage != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.errorRed.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.errorRed.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded, size: 14, color: Colors.orangeAccent),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                manager.errorMessage!,
                                style: const TextStyle(
                                  color: Colors.orangeAccent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Feedback Sukses
                    if (manager.feedbackMessage != null && manager.errorMessage == null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldGreen.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.emeraldGreen.withValues(alpha: 0.5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.emeraldGreen),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                manager.feedbackMessage!,
                                style: const TextStyle(
                                  color: AppColors.softMint,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Kotak Petunjuk (Jika dibuka)
                    if (manager.showHint) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.orangeAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.orangeAccent.withValues(alpha: 0.4)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.lightbulb_rounded, size: 14, color: AppColors.orangeAccent),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                step.hint,
                                style: const TextStyle(
                                  color: AppColors.orangeAccent,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 10),

                    // Baris Aksi Bawah: Hint Toggle, Target Element, Tombol Konfirmasi
                    Row(
                      children: [
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: Icon(
                            manager.showHint ? Icons.visibility_off_rounded : Icons.lightbulb_outline_rounded,
                            size: 14,
                            color: AppColors.orangeAccent,
                          ),
                          label: Text(
                            manager.showHint ? 'Tutup Petunjuk' : 'Petunjuk',
                            style: const TextStyle(fontSize: 11, color: AppColors.orangeAccent, fontWeight: FontWeight.w700),
                          ),
                          onPressed: () => manager.toggleHint(),
                        ),
                        const Spacer(),
                        // Target Element indicator badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.touch_app_rounded, size: 12, color: AppColors.softMint),
                              const SizedBox(width: 4),
                              Text(
                                manager.activeTargetLabel,
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppColors.softMint,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Step 7: Tombol konfirmasi manual "Paham & Lanjut"
                        if (step.number == 7) ...[
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.emeraldGreen,
                              foregroundColor: AppColors.darkNavy,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              minimumSize: Size.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: onConfirmStep,
                            child: const Text('Paham & Lanjut', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                          ),
                        ],
                        // Step 9: Tombol "Periksa Kondisi" untuk validasi tantangan final
                        if (step.number == 9) ...[
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.orangeAccent,
                              foregroundColor: AppColors.darkNavy,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              minimumSize: Size.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: onCheckFinalChallenge,
                            icon: const Icon(Icons.check_circle_outline_rounded, size: 13),
                            label: const Text('Periksa Kondisi', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
