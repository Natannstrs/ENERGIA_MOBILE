import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../game/city_game_controller.dart';
import '../models/building_type.dart';

/// Panel info bangunan yang dipilih (muncul dari bawah)
class BuildingInfoPanel extends StatelessWidget {
  const BuildingInfoPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<CityGameController>();
    final building = ctrl.selectedBuilding;
    if (building == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _categoryColor(building.type).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _categoryIcon(building.type),
                  color: _categoryColor(building.type),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      building.type.displayName,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      building.type.description,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              // Delete button
              GestureDetector(
                onTap: () => ctrl.removeSelectedBuilding(),
                child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.delete_rounded,
                    color: AppColors.errorRed,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),

          // Stats
          Row(
            children: [
              if (building.productionKw > 0)
                _StatChip(
                  label: 'Produksi',
                  value:
                      '${building.currentProductionKw.toStringAsFixed(1)} kW',
                  color: AppColors.emeraldGreen,
                  icon: Icons.bolt_rounded,
                ),
              if (building.consumptionKw > 0)
                _StatChip(
                  label: 'Konsumsi',
                  value: '${building.consumptionKw.toStringAsFixed(1)} kW',
                  color: AppColors.orangeAccent,
                  icon: Icons.power_rounded,
                ),
              if (building.storageKwh > 0)
                _StatChip(
                  label: 'Kapasitas',
                  value: '${building.storageKwh.toStringAsFixed(0)} kWh',
                  color: AppColors.windCyan,
                  icon: Icons.battery_charging_full_rounded,
                ),
              if (building.type.needsPower)
                _StatChip(
                  label: 'Jaringan',
                  value: building.isConnected ? 'Terhubung' : 'Terputus',
                  color: building.isConnected
                      ? AppColors.primaryGreen
                      : AppColors.errorRed,
                  icon: building.isConnected
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                ),
              _StatChip(
                label: 'Posisi',
                value: '(${building.gridX}, ${building.gridY})',
                color: AppColors.secondaryText,
                icon: Icons.place_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _categoryColor(BuildingType t) {
    switch (t.category) {
      case BuildingCategory.energy:
        return AppColors.emeraldGreen;
      case BuildingCategory.infrastructure:
        return AppColors.orangeAccent;
      case BuildingCategory.residential:
        return AppColors.windCyan;
      case BuildingCategory.nature:
        return const Color(0xFF66BB6A);
    }
  }

  IconData _categoryIcon(BuildingType t) {
    switch (t) {
      case BuildingType.solarPanel:
        return Icons.solar_power_rounded;
      case BuildingType.windTurbine:
        return Icons.air_rounded;
      case BuildingType.hydropower:
        return Icons.water_rounded;
      case BuildingType.batteryStorage:
        return Icons.battery_charging_full_rounded;
      case BuildingType.powerLine:
        return Icons.electrical_services_rounded;
      case BuildingType.substation:
        return Icons.account_balance_rounded;
      case BuildingType.residentialHouse:
        return Icons.home_rounded;
      case BuildingType.factory:
        return Icons.factory_rounded;
      case BuildingType.publicFacility:
        return Icons.local_hospital_rounded;
      case BuildingType.road:
        return Icons.add_road_rounded;
      case BuildingType.tree:
        return Icons.park_rounded;
    }
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 8,
            ),
          ),
        ],
      ),
    );
  }
}
