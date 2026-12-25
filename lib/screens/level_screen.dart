import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/routes/app_routes.dart';
import '../data/mission_data.dart';
import '../models/mission.dart';
import '../services/storage_service.dart';
import '../widgets/primary_button.dart';

/// Halaman Pemilihan Misi & Level (Level Selection Screen)
class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  late List<Mission> _missions;
  bool _isTutorialDone = false;

  @override
  void initState() {
    super.initState();
    _checkTutorialStatus();
    _loadMissions();
  }

  void _checkTutorialStatus() {
    setState(() {
      _isTutorialDone = StorageService.isTutorialCompleted();
    });
  }

  void _loadMissions() {
    setState(() {
      _missions = MissionData.getMissions();
    });
  }

  void _onMissionSelected(Mission mission) {
    if (!_isTutorialDone) {
      _showMandatoryTutorialDialog();
      return;
    }

    if (!mission.unlocked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${mission.title} masih terkunci. Selesaikan level sebelumnya terlebih dahulu!',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.darkNavy,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    // Modal Dialog Preview Misi Siap Dimainkan
    _showMissionDetailDialog(mission);
  }

  /// Dialog wajib tutorial — tampil ketika pemain mencoba membuka level sebelum tutorial selesai
  void _showMandatoryTutorialDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF14241B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(
              Icons.lock_outline_rounded,
              color: Colors.orangeAccent,
              size: 24,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Permainan Mandiri Terkunci',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kamu harus menyelesaikan 9 Tahap Tutorial Interaktif Wajib terlebih dahulu untuk membuka akses Permainan Mandiri & Misi Resmi.',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orangeAccent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.orangeAccent.withValues(alpha: 0.4),
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14,
                    color: Colors.orangeAccent,
                  ),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Tutorial mengajarkanmu langsung melalui praktik di dalam simulasi nyata.',
                      style: TextStyle(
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
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Nanti Saja',
              style: TextStyle(color: AppColors.softMint),
            ),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emeraldGreen,
              foregroundColor: AppColors.darkNavy,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: const Icon(Icons.school_rounded, size: 16),
            label: const Text(
              'Mulai Tutorial',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, AppRoutes.interactiveTutorial).then((
                _,
              ) {
                _checkTutorialStatus();
              });
            },
          ),
        ],
      ),
    );
  }

  void _showMissionDetailDialog(Mission mission) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _getCategoryColor(mission.category)
                      .withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _getCategoryIcon(mission.category),
                  color: _getCategoryColor(mission.category),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission.category.toUpperCase(),
                      style: TextStyle(
                        color: _getCategoryColor(mission.category),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    Text(
                      mission.title,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (mission.location.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: AppColors.secondaryText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        mission.location,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                const Divider(height: 12),
                Text(
                  mission.description,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),

                // Target Grid Info Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.softMint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.emeraldGreen.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.bolt_rounded,
                                color: AppColors.primaryGreen,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Target Produksi:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '≥ ${mission.energyTarget.toStringAsFixed(0)} kW',
                            style: const TextStyle(
                              color: AppColors.primaryGreen,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      if (mission.minStorageKwh > 0) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.battery_charging_full_rounded,
                                  color: AppColors.windCyan,
                                  size: 18,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Cadangan Baterai:',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '≥ ${mission.minStorageKwh.toStringAsFixed(0)} kWh',
                              style: const TextStyle(
                                color: AppColors.primaryGreen,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.monetization_on_rounded,
                                color: AppColors.orangeAccent,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Anggaran Awal:',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '\$${mission.startingBudget}',
                            style: const TextStyle(
                              color: AppColors.darkNavy,
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Ketentuan rekayasa sistem riil
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.electrical_services_rounded,
                        color: AppColors.primaryGreen,
                        size: 18,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '100% bangunan konsumen harus teraliri listrik via kabel transmisi & gardu.',
                          style: TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 11,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Mainkan Misi Sekarang',
                  icon: Icons.play_arrow_rounded,
                  onPressed: () async {
                    Navigator.pop(ctx);
                    final result = await Navigator.pushNamed(
                      context,
                      AppRoutes.game,
                      arguments: mission,
                    );
                    if (result == true) {
                      _loadMissions();
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Solar Energy':
        return Icons.wb_sunny_rounded;
      case 'Wind Energy':
        return Icons.air_rounded;
      case 'Battery Storage':
        return Icons.battery_charging_full_rounded;
      case 'Hybrid Energy':
        return Icons.energy_savings_leaf_rounded;
      case 'Smart City':
        return Icons.location_city_rounded;
      default:
        return Icons.bolt_rounded;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Solar Energy':
        return AppColors.solarYellow;
      case 'Wind Energy':
        return AppColors.windCyan;
      case 'Battery Storage':
        return AppColors.emeraldGreen;
      case 'Hybrid Energy':
        return AppColors.primaryGreen;
      case 'Smart City':
        return AppColors.orangeAccent;
      default:
        return AppColors.primaryGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pilih Misi')),
      body: SafeArea(
        child: Column(
          children: [
            // ─── Banner Peringatan Tutorial Wajib (hanya tampil jika belum selesai) ───
            if (!_isTutorialDone)
              GestureDetector(
                onTap: () => _showMandatoryTutorialDialog(),
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orangeAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.orangeAccent.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 18,
                        color: Colors.orangeAccent,
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          '🔒 Permainan Mandiri Terkunci — Selesaikan 9 Tahap Tutorial Interaktif Terlebih Dahulu',
                          style: TextStyle(
                            color: Colors.orangeAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orangeAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Mulai »',
                          style: TextStyle(
                            color: Colors.orangeAccent,
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Progress Header Banner
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.forestGreen,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.forestGreen.withValues(alpha: 0.2),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldGreen.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.track_changes_rounded,
                        color: AppColors.emeraldGreen,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'JALUR KARIER ENERGY ENGINEER',
                            style: TextStyle(
                              color: AppColors.softMint,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.0,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Selesaikan 5 Level Tantangan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Missions List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                itemCount: _missions.length,
                separatorBuilder: (ctx, index) => const SizedBox(height: 14),
                itemBuilder: (ctx, index) {
                  final mission = _missions[index];
                  return _buildMissionCard(mission);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionCard(Mission mission) {
    final catColor = _getCategoryColor(mission.category);
    final isLocked = !mission.unlocked;

    return InkWell(
      onTap: () => _onMissionSelected(mission),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: isLocked
              ? AppColors.surface.withValues(alpha: 0.7)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: mission.unlocked
                ? AppColors.cardBorder
                : AppColors.cardBorder.withValues(alpha: 0.5),
            width: 1.2,
          ),
          boxShadow: isLocked
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Leading Badge / Icon
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isLocked
                    ? Colors.grey.withValues(alpha: 0.12)
                    : catColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Icon(
                  isLocked
                      ? Icons.lock_rounded
                      : _getCategoryIcon(mission.category),
                  color: isLocked ? AppColors.secondaryText : catColor,
                  size: 26,
                ),
              ),
            ),

            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category tag & Status Chip
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isLocked
                              ? Colors.grey.withValues(alpha: 0.1)
                              : catColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          mission.category,
                          style: TextStyle(
                            color: isLocked
                                ? AppColors.secondaryText
                                : catColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isLocked
                              ? Colors.grey.withValues(alpha: 0.1)
                              : AppColors.softMint,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isLocked
                                  ? Icons.lock_outline_rounded
                                  : Icons.lock_open_rounded,
                              size: 11,
                              color: isLocked
                                  ? AppColors.secondaryText
                                  : AppColors.primaryGreen,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isLocked ? 'Terkunci' : 'Terbuka',
                              style: TextStyle(
                                color: isLocked
                                    ? AppColors.secondaryText
                                    : AppColors.primaryGreen,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Mission Title
                  Text(
                    mission.title,
                    style: TextStyle(
                      color: isLocked
                          ? AppColors.secondaryText
                          : AppColors.primaryText,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // Target info
                  Row(
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 14,
                        color: isLocked
                            ? AppColors.secondaryText
                            : AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Target: ${mission.energyTarget.toStringAsFixed(0)} kWh',
                        style: TextStyle(
                          color: isLocked
                              ? AppColors.secondaryText
                              : AppColors.primaryGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
