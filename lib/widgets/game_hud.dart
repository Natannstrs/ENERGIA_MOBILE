import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../game/city_game_controller.dart';
import '../tutorial/tutorial_target_registry.dart';

/// HUD atas: Waktu, Saldo, Produksi, Konsumsi, Baterai, dan Status Jaringan Transmisi
class GameHUD extends StatelessWidget {
  final TutorialTargetId? activeTargetId;

  const GameHUD({
    super.key,
    this.activeTargetId,
  });

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<CityGameController>();
    final cs = ctrl.cityState;
    final es = cs.energyState;
    final mission = ctrl.mission;

    return Container(
      margin: const EdgeInsets.fromLTRB(10, 6, 10, 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.forestGreen,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // 1. Waktu & Cuaca
          _HUDChip(
            icon: Icons.access_time_rounded,
            label: _formatTime(cs.hour),
            sub: cs.weather.displayName,
            color: AppColors.softMint,
          ),
          const SizedBox(width: 4),
          Text(
            cs.weather.emoji,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(width: 4),

          const _Divider(),

          // 2. Saldo Anggaran
          _HUDChip(
            icon: Icons.monetization_on_rounded,
            label: '\$${cs.money}',
            sub: 'Saldo',
            color: AppColors.orangeAccent,
          ),

          const _Divider(),

          // 3. Produksi Bersih vs Target
          _HUDChip(
            key: TutorialTargetRegistry.instance.getKey(TutorialTargetId.productionIndicator),
            icon: Icons.bolt_rounded,
            label: '${es.totalProductionKw.toStringAsFixed(0)} kW',
            sub: 'Target: ${mission.energyTarget.toStringAsFixed(0)}',
            color: es.totalProductionKw >= mission.energyTarget
                ? AppColors.emeraldGreen
                : AppColors.solarYellow,
            isHighlighted: activeTargetId == TutorialTargetId.productionIndicator,
          ),

          const _Divider(),

          // 4. Beban Konsumsi
          _HUDChip(
            key: TutorialTargetRegistry.instance.getKey(TutorialTargetId.consumptionIndicator),
            icon: Icons.location_city_rounded,
            label: '${es.totalConsumptionKw.toStringAsFixed(0)} kW',
            sub: es.isDeficit ? 'Defisit!' : 'Beban',
            color: es.isDeficit ? AppColors.errorRed : AppColors.softMint,
            isHighlighted: activeTargetId == TutorialTargetId.consumptionIndicator,
          ),

          const _Divider(),

          // 5. Baterai Cadangan ESS
          _HUDChip(
            key: TutorialTargetRegistry.instance.getKey(TutorialTargetId.batteryIndicator),
            icon: Icons.battery_charging_full_rounded,
            label: '${(es.batteryPercent * 100).toStringAsFixed(0)}%',
            sub: '${es.batteryStoredKwh.toStringAsFixed(0)}/${es.batteryMaxKwh.toStringAsFixed(0)}',
            color: AppColors.windCyan,
            isHighlighted: activeTargetId == TutorialTargetId.batteryIndicator,
          ),

          const _Divider(),

          // 6. Elektrifikasi Jaringan Listrik (Connected / Total Consumers)
          _HUDChip(
            key: TutorialTargetRegistry.instance.getKey(TutorialTargetId.gridConnectionIndicator),
            icon: Icons.electrical_services_rounded,
            label: '${es.connectedBuildings}/${es.totalConsumers}',
            sub: es.connectedBuildings == es.totalConsumers && es.totalConsumers > 0
                ? '100% Nyala'
                : 'Jaringan',
            color: es.connectedBuildings == es.totalConsumers && es.totalConsumers > 0
                ? AppColors.emeraldGreen
                : AppColors.orangeAccent,
            isHighlighted: activeTargetId == TutorialTargetId.gridConnectionIndicator,
          ),
        ],
      ),
    );
  }

  String _formatTime(int hour) {
    final ampm = hour < 12 ? 'AM' : 'PM';
    final h = hour % 12 == 0 ? 12 : hour % 12;
    return '$h:00 $ampm';
  }
}

class _HUDChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sub;
  final Color color;
  final bool isHighlighted;

  const _HUDChip({
    super.key,
    required this.icon,
    required this.label,
    required this.sub,
    required this.color,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
        decoration: BoxDecoration(
          color: isHighlighted ? AppColors.orangeAccent.withValues(alpha: 0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isHighlighted ? Border.all(color: AppColors.orangeAccent, width: 1.5) : null,
          boxShadow: isHighlighted
              ? [
                  BoxShadow(
                    color: AppColors.orangeAccent.withValues(alpha: 0.4),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: isHighlighted ? AppColors.orangeAccent : color, size: 13),
            const SizedBox(height: 1),
            Text(
              label,
              style: TextStyle(
                color: isHighlighted ? AppColors.orangeAccent : color,
                fontSize: 10,
                fontWeight: isHighlighted ? FontWeight.w900 : FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              sub,
              style: TextStyle(
                color: isHighlighted
                    ? AppColors.orangeAccent.withValues(alpha: 0.9)
                    : AppColors.softMint.withValues(alpha: 0.65),
                fontSize: 7.5,
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 24,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: Colors.white.withValues(alpha: 0.1),
    );
  }
}
