import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_colors.dart';
import '../game/city_game_controller.dart';
import '../models/building_type.dart';
import '../data/building_catalog.dart';
import '../tutorial/tutorial_target_registry.dart';

/// Toolbar bawah untuk memilih bangunan yang akan ditempatkan
class BuildingToolbar extends StatefulWidget {
  final TutorialTargetId? activeTargetId;

  const BuildingToolbar({
    super.key,
    this.activeTargetId,
  });

  @override
  State<BuildingToolbar> createState() => _BuildingToolbarState();
}

class _BuildingToolbarState extends State<BuildingToolbar> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  TutorialTargetId? _targetIdFor(BuildingType t) {
    switch (t) {
      case BuildingType.residentialHouse:
        return TutorialTargetId.residentialHouseButton;
      case BuildingType.solarPanel:
        return TutorialTargetId.solarPanelButton;
      case BuildingType.windTurbine:
        return TutorialTargetId.windTurbineButton;
      case BuildingType.batteryStorage:
        return TutorialTargetId.batteryStorageButton;
      case BuildingType.powerLine:
        return TutorialTargetId.powerLineButton;
      case BuildingType.substation:
        return TutorialTargetId.substationButton;
      default:
        return null;
    }
  }

  bool _isToolbarTargetActive() {
    final at = widget.activeTargetId;
    return at == TutorialTargetId.residentialHouseButton ||
        at == TutorialTargetId.solarPanelButton ||
        at == TutorialTargetId.windTurbineButton ||
        at == TutorialTargetId.batteryStorageButton ||
        at == TutorialTargetId.powerLineButton ||
        at == TutorialTargetId.substationButton;
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<CityGameController>();
    final hasToolbarTarget = _isToolbarTargetActive();

    return Container(
      color: AppColors.forestGreen.withValues(alpha: 0.95),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label kategori
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              'Pilih Bangunan',
              style: TextStyle(
                color: AppColors.softMint,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
          SingleChildScrollView(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Tombol hapus / deselect
                _ToolButton(
                  label: 'Hapus',
                  icon: Icons.delete_rounded,
                  color: AppColors.errorRed,
                  isSelected: ctrl.selectedTool == null,
                  onTap: () => ctrl.selectTool(null),
                ),
                const SizedBox(width: 6),
                const _CategoryDivider(label: 'Energi'),
                ..._buildButtons(
                  ctrl,
                  BuildingCategory.energy,
                  [
                    BuildingType.solarPanel,
                    BuildingType.windTurbine,
                    BuildingType.hydropower,
                    BuildingType.batteryStorage,
                  ],
                  hasToolbarTarget,
                ),
                const SizedBox(width: 6),
                const _CategoryDivider(label: 'Jaringan'),
                ..._buildButtons(
                  ctrl,
                  BuildingCategory.infrastructure,
                  [BuildingType.powerLine, BuildingType.substation],
                  hasToolbarTarget,
                ),
                const SizedBox(width: 6),
                const _CategoryDivider(label: 'Kota'),
                ..._buildButtons(
                  ctrl,
                  BuildingCategory.residential,
                  [
                    BuildingType.residentialHouse,
                    BuildingType.publicFacility,
                    BuildingType.factory,
                  ],
                  hasToolbarTarget,
                ),
                const SizedBox(width: 6),
                const _CategoryDivider(label: 'Alam'),
                ..._buildButtons(
                  ctrl,
                  BuildingCategory.nature,
                  [BuildingType.road, BuildingType.tree],
                  hasToolbarTarget,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildButtons(
    CityGameController ctrl,
    BuildingCategory cat,
    List<BuildingType> types,
    bool hasToolbarTarget,
  ) {
    return types.map((t) {
      final cost = BuildingCatalog.getBuildCost(t);
      final isLocked = ctrl.isTutorial && ctrl.isToolAllowedCheck != null && !ctrl.isToolAllowedCheck!(t);
      final targetId = _targetIdFor(t);
      final isTutorialTarget = targetId != null && widget.activeTargetId == targetId;
      final key = targetId != null ? TutorialTargetRegistry.instance.getKey(targetId) : null;

      return Padding(
        key: key,
        padding: const EdgeInsets.only(right: 6),
        child: _ToolButton(
          label: t.displayName,
          sublabel: isLocked ? 'Terkunci' : '\$$cost',
          icon: _iconFor(t),
          color: _colorFor(t),
          isSelected: ctrl.selectedTool == t,
          isLocked: isLocked,
          isHighlighted: isTutorialTarget,
          isDimmed: hasToolbarTarget && !isTutorialTarget,
          canAfford: ctrl.cityState.canAfford(cost),
          onTap: () {
            if (isLocked) {
              ctrl.onLockedActionAttempted?.call(t.displayName);
            } else {
              ctrl.selectTool(t);
            }
          },
        ),
      );
    }).toList();
  }

  IconData _iconFor(BuildingType t) {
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

  Color _colorFor(BuildingType t) {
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
}

class _ToolButton extends StatelessWidget {
  final String label;
  final String? sublabel;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final bool isLocked;
  final bool isHighlighted;
  final bool isDimmed;
  final bool canAfford;
  final VoidCallback onTap;

  const _ToolButton({
    required this.label,
    this.sublabel,
    required this.icon,
    required this.color,
    required this.isSelected,
    this.isLocked = false,
    this.isHighlighted = false,
    this.isDimmed = false,
    this.canAfford = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color effectiveColor = isLocked
        ? AppColors.secondaryText.withValues(alpha: 0.5)
        : (canAfford ? color : AppColors.secondaryText);

    if (isHighlighted) {
      effectiveColor = AppColors.orangeAccent;
    }

    final double buttonOpacity = isDimmed ? 0.45 : 1.0;

    return Opacity(
      opacity: buttonOpacity,
      child: GestureDetector(
        onTap: isLocked ? onTap : (canAfford ? onTap : null),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: isSelected
                ? effectiveColor.withValues(alpha: 0.25)
                : (isHighlighted
                    ? AppColors.orangeAccent.withValues(alpha: 0.18)
                    : Colors.white.withValues(alpha: isLocked ? 0.03 : 0.07)),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isHighlighted
                  ? AppColors.orangeAccent
                  : (isSelected
                      ? effectiveColor
                      : Colors.white.withValues(alpha: isLocked ? 0.08 : 0.15)),
              width: isHighlighted ? 2.0 : (isSelected ? 1.5 : 1.0),
            ),
            boxShadow: isHighlighted
                ? [
                    BoxShadow(
                      color: AppColors.orangeAccent.withValues(alpha: 0.45),
                      blurRadius: 10,
                      spreadRadius: 1.5,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(icon, color: effectiveColor, size: 18),
                  if (isLocked)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(1.5),
                        decoration: const BoxDecoration(
                          color: Colors.black87,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.lock_rounded, size: 9, color: Colors.orangeAccent),
                      ),
                    ),
                  if (isHighlighted)
                    Positioned(
                      right: -5,
                      top: -5,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.orangeAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: effectiveColor,
                  fontSize: 9,
                  fontWeight: isHighlighted ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
              if (sublabel != null)
                Text(
                  sublabel!,
                  style: TextStyle(
                    color: isLocked
                        ? Colors.orangeAccent.withValues(alpha: 0.7)
                        : (isHighlighted
                            ? AppColors.orangeAccent
                            : effectiveColor.withValues(alpha: 0.7)),
                    fontSize: 8,
                    fontWeight: isHighlighted ? FontWeight.w800 : FontWeight.normal,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryDivider extends StatelessWidget {
  final String label;
  const _CategoryDivider({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 1,
            height: 28,
            color: AppColors.softMint.withValues(alpha: 0.2),
          ),
          Text(
            label,
            style: TextStyle(
              color: AppColors.softMint.withValues(alpha: 0.4),
              fontSize: 7,
            ),
          ),
        ],
      ),
    );
  }
}
