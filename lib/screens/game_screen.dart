import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/routes/app_routes.dart';
import '../data/mission_data.dart';
import '../models/mission.dart';
import '../services/storage_service.dart';
import '../game/city_game_controller.dart';
import '../game/components/isometric_map_painter.dart';
import '../game/isometric/iso_coordinates.dart';
import '../widgets/game_hud.dart';
import '../widgets/building_toolbar.dart';
import '../widgets/building_info_panel.dart';
import '../widgets/game_zoom_controls.dart';
import '../widgets/mission_complete_overlay.dart';
import '../tutorial/tutorial_action.dart';
import '../tutorial/tutorial_manager.dart';
import '../tutorial/tutorial_target_registry.dart';
import '../widgets/tutorial_overlay.dart';
import '../widgets/tutorial_spotlight_overlay.dart';
import '../widgets/tutorial_completion_screen.dart';

/// Halaman utama gameplay — Isometric 2D Pixel Art City Builder ENERGIA
class GameScreen extends StatefulWidget {
  final Mission? initialMission;
  final bool isTutorialMode;

  const GameScreen({
    super.key,
    this.initialMission,
    this.isTutorialMode = false,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late CityGameController _ctrl;
  TutorialManager? _tutorialManager;
  bool _overlayShown = false;

  final GlobalKey _canvasKey = GlobalKey();
  late AnimationController _highlightPulseController;

  // Hover/touch tracking for placement previesw
  int? _hoverGridX;
  int? _hoverGridY;

  // Gesture state
  Offset? _lastPanPoint;
  double _lastScale = 1.0;

  @override
  void initState() {
    super.initState();

    _highlightPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    if (widget.isTutorialMode) {
      _highlightPulseController.repeat(reverse: true);
      _tutorialManager = TutorialManager();
      _tutorialManager!.addListener(_onTutorialChanged);
    }

    _ctrl = CityGameController(
      mission: widget.isTutorialMode
          ? MissionData.tutorialMission
          : (widget.initialMission ?? MissionData.initialMissions.first),
      isTutorial: widget.isTutorialMode,
      isToolAllowedCheck: (type) {
        if (_tutorialManager == null) return true;
        return _tutorialManager!.isToolAllowed(type);
      },
      isTileSelectionAllowedCheck: () {
        if (_tutorialManager == null) return true;
        return _tutorialManager!.isTileTappingAllowed;
      },
      onLockedActionAttempted: (action) {
        _tutorialManager?.notifyLockedAction(action);
      },
      onTutorialAction: (action, payload) {
        if (_tutorialManager != null) {
          _tutorialManager!.handleAction(
            action: action,
            payload: payload,
            buildings: _ctrl.cityState.buildings,
            batteryCapacity: _ctrl.cityState.energyState.batteryMaxKwh,
            totalProductionKw: _ctrl.cityState.energyState.totalProductionKw,
            totalConsumptionKw: _ctrl.cityState.energyState.totalConsumptionKw,
          );
        }
      },
    );
    _ctrl.addListener(_onGameStateChanged);
  }

  void _onTutorialChanged() {
    if (mounted) setState(() {});
  }

  void _onGameStateChanged() {
    if (widget.isTutorialMode && _tutorialManager != null) {
      _tutorialManager!.updateSelectedTool(_ctrl.selectedTool);
    }
    if (!widget.isTutorialMode &&
        _ctrl.missionComplete &&
        !_overlayShown &&
        mounted) {
      _overlayShown = true;
      _handleMissionVictory();
    }
  }

  Future<void> _handleMissionVictory() async {
    await StorageService.saveCompletedLevel(_ctrl.mission.id);
    final score = StorageService.getTotalScore();
    await StorageService.saveTotalScore(score + 250);
  }

  @override
  void dispose() {
    _highlightPulseController.dispose();
    _tutorialManager?.removeListener(_onTutorialChanged);
    _tutorialManager?.dispose();
    _ctrl.removeListener(_onGameStateChanged);
    _ctrl.dispose();
    super.dispose();
  }

  Point<int>? _screenToGrid(Offset localPos, Size canvasSize) {
    final cx = canvasSize.width / 2 + _ctrl.cameraX;
    final cy = canvasSize.height * 0.25 + _ctrl.cameraY;
    final relX = (localPos.dx - cx) / _ctrl.zoom;
    final relY = (localPos.dy - cy) / _ctrl.zoom;
    return IsoCoordinates.screenToGrid(relX, relY);
  }

  /// Menghitung Bounding Box Rect presisi global untuk sebuah petak isometrik
  /// Mengikuti zoom dan pan kamera secara presisi piksel
  Rect? _gridTileGlobalRect(int gridX, int gridY) {
    final renderBox =
        _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.attached) return null;
    final size = renderBox.size;
    final cx = size.width / 2 + _ctrl.cameraX;
    final cy = size.height * 0.25 + _ctrl.cameraY;
    final center = IsoCoordinates.tileCenter(gridX, gridY);
    final canvasLocalCenter = Offset(
      cx + center.dx * _ctrl.zoom,
      cy + center.dy * _ctrl.zoom,
    );
    final globalCenter = renderBox.localToGlobal(canvasLocalCenter);
    final w = IsoCoordinates.tileWidth * _ctrl.zoom;
    final h = IsoCoordinates.tileHeight * _ctrl.zoom;
    return Rect.fromCenter(center: globalCenter, width: w, height: h);
  }

  Offset? _gridToScreenOffset(int gridX, int gridY) {
    final renderBox =
        _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null || !renderBox.attached) return null;
    final canvasOrigin = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    final cx = size.width / 2 + _ctrl.cameraX;
    final cy = size.height * 0.25 + _ctrl.cameraY;
    final center = IsoCoordinates.tileCenter(gridX, gridY);
    return Offset(
      canvasOrigin.dx + cx + center.dx * _ctrl.zoom,
      canvasOrigin.dy + cy + center.dy * _ctrl.zoom,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CityGameController>.value(
      value: _ctrl,
      child: Consumer<CityGameController>(
        builder: (context, ctrl, _) {
          return Scaffold(
            backgroundColor: const Color(0xFF0F1B14),
            appBar: AppBar(
              backgroundColor: AppColors.forestGreen,
              foregroundColor: AppColors.softMint,
              elevation: 0,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ctrl.mission.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.softMint,
                    ),
                  ),
                  if (ctrl.mission.subtitle.isNotEmpty)
                    Text(
                      ctrl.mission.subtitle,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.softMint.withValues(alpha: 0.7),
                      ),
                    ),
                ],
              ),
              actions: [
                // Info Briefing Studi Kasus Dialog
                IconButton(
                  icon: const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.softMint,
                    size: 21,
                  ),
                  tooltip: 'Studi Kasus & Target',
                  onPressed: () => _showCaseStudyDialog(context, ctrl.mission),
                ),
                // Panduan & Tutorial
                IconButton(
                  icon: const Icon(
                    Icons.school_rounded,
                    color: AppColors.softMint,
                    size: 21,
                  ),
                  tooltip: 'Panduan Permainan',
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.tutorial);
                  },
                ),
                // Reset Kamera
                IconButton(
                  icon: const Icon(
                    Icons.center_focus_strong_rounded,
                    color: AppColors.softMint,
                    size: 21,
                  ),
                  tooltip: 'Reset Kamera',
                  onPressed: () {
                    ctrl.resetCamera();
                    setState(() {});
                  },
                ),
                const SizedBox(width: 8),
              ],
            ),
            body: Stack(
              children: [
                // ─── Main Game Layout ───
                Column(
                  children: [
                    // 1. HUD Atas (Informasi Energi, Beban, Baterai, Jaringan)
                    GameHUD(activeTargetId: _tutorialManager?.activeTargetId),

                    // 2. Target Progress Quick-Bar
                    _buildTargetStatusBar(ctrl),

                    // 3. Viewport Peta Isometrik 2D (TERBUNGKUS CLIPRECT AGAR TIDAK MENUTUPI BAR ATAS)
                    Expanded(
                      child: ClipRect(
                        child: LayoutBuilder(
                          builder: (ctx, constraints) {
                            return _buildMapCanvas(ctrl, constraints.biggest);
                          },
                        ),
                      ),
                    ),

                    // 4. Panel Info Bangunan (Jika bangunan diklik)
                    const BuildingInfoPanel(),

                    // 5. Toolbar Bawah (Pilihan Bangunan)
                    BuildingToolbar(
                      activeTargetId: _tutorialManager?.activeTargetId,
                    ),
                  ],
                ),

                // ─── Dialog Kemenangan Misi Realistis (Mode Normal) ───
                if (!widget.isTutorialMode && ctrl.missionComplete)
                  MissionCompleteOverlay(
                    mission: ctrl.mission,
                    cityState: ctrl.cityState,
                    onContinue: () {
                      Navigator.pop(context, true);
                    },
                  ),

                // ─── Visual Spotlight Overlay (Pulsing Circles & Arrow Pointer) ───
                if (widget.isTutorialMode &&
                    _tutorialManager != null &&
                    !_tutorialManager!.isCompleted)
                  TutorialSpotlightOverlay(
                    manager: _tutorialManager!,
                    tileRectGetter: (tile) =>
                        _gridTileGlobalRect(tile.x, tile.y),
                    tileToScreenMapper: (tile) =>
                        _gridToScreenOffset(tile.x, tile.y),
                  ),

                // ─── Tutorial Overlay (Mode Tutorial) ───
                if (widget.isTutorialMode && _tutorialManager != null) ...[
                  if (!_tutorialManager!.isCompleted)
                    TutorialOverlay(
                      manager: _tutorialManager!,
                      onExit: () => _confirmExitTutorial(),
                      onConfirmStep: () {
                        // Step 7: Konfirmasi pemain sudah membaca HUD
                        _tutorialManager!.handleAction(
                          action: TutorialAction.energyDashboardInspected,
                          payload: null,
                          buildings: ctrl.cityState.buildings,
                          batteryCapacity:
                              ctrl.cityState.energyState.batteryMaxKwh,
                          totalProductionKw:
                              ctrl.cityState.energyState.totalProductionKw,
                          totalConsumptionKw:
                              ctrl.cityState.energyState.totalConsumptionKw,
                        );
                      },
                      onCheckFinalChallenge: () {
                        // Step 9: Periksa kondisi tantangan final
                        _tutorialManager!.triggerFinalChallengeCheck(
                          buildings: ctrl.cityState.buildings,
                          batteryCapacity:
                              ctrl.cityState.energyState.batteryMaxKwh,
                          totalProductionKw:
                              ctrl.cityState.energyState.totalProductionKw,
                          totalConsumptionKw:
                              ctrl.cityState.energyState.totalConsumptionKw,
                        );
                      },
                    ),

                  if (_tutorialManager!.isCompleted)
                    TutorialCompletionScreen(
                      onRestart: () {
                        _tutorialManager!.restartTutorial();
                        ctrl.resetCamera();
                      },
                      onExit: () {
                        Navigator.pop(context);
                      },
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTargetStatusBar(CityGameController ctrl) {
    final es = ctrl.cityState.energyState;
    final mission = ctrl.mission;

    final prodPercent = (es.totalProductionKw / mission.energyTarget).clamp(
      0.0,
      1.0,
    );
    final isBatteryOk = es.batteryMaxKwh >= mission.minStorageKwh;
    final isGridOk =
        es.connectedBuildings == es.totalConsumers && es.totalConsumers > 0;

    return Container(
      key: TutorialTargetRegistry.instance.getKey(
        TutorialTargetId.targetStatusBar,
      ),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF14241B),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.flag_rounded,
            size: 14,
            color: AppColors.orangeAccent,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Row(
              children: [
                // Target Produksi
                Text(
                  'Daya: ${(prodPercent * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: prodPercent >= 1.0
                        ? AppColors.emeraldGreen
                        : AppColors.softMint,
                  ),
                ),
                const SizedBox(width: 8),
                // Target Baterai
                if (mission.minStorageKwh > 0) ...[
                  Icon(
                    isBatteryOk
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    size: 11,
                    color: isBatteryOk
                        ? AppColors.emeraldGreen
                        : AppColors.windCyan,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    'Baterai ${mission.minStorageKwh.toInt()}kWh',
                    style: TextStyle(
                      fontSize: 10,
                      color: isBatteryOk
                          ? AppColors.emeraldGreen
                          : AppColors.softMint,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                // Target Elektrifikasi
                Icon(
                  isGridOk
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 11,
                  color: isGridOk
                      ? AppColors.emeraldGreen
                      : AppColors.orangeAccent,
                ),
                const SizedBox(width: 3),
                Text(
                  '100% Nyala',
                  style: TextStyle(
                    fontSize: 10,
                    color: isGridOk
                        ? AppColors.emeraldGreen
                        : AppColors.softMint,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapCanvas(CityGameController ctrl, Size size) {
    return Container(
      key: _canvasKey,
      width: size.width,
      height: size.height,
      color: const Color(0xFF0F1B14),
      child: Stack(
        children: [
          // 1. Kanvas Peta Isometrik Interaktif dengan Multi-Touch Pinch & Drag
          Positioned.fill(
            child: Listener(
              onPointerSignal: (pointerSignal) {
                // Dukungan Scroll Roda Mouse / Trackpad (Desktop & Web)
                if (pointerSignal is PointerScrollEvent) {
                  final factor = pointerSignal.scrollDelta.dy < 0 ? 1.12 : 0.88;
                  ctrl.adjustZoom(factor, pointerSignal.localPosition);
                }
              },
              child: GestureDetector(
                onTapDown: (d) {
                  final grid = _screenToGrid(d.localPosition, size);
                  if (grid != null) {
                    ctrl.onTileTapped(grid.x, grid.y);
                  }
                },
                onScaleStart: (d) {
                  _lastPanPoint = d.localFocalPoint;
                  _lastScale = 1.0;
                },
                onScaleUpdate: (d) {
                  if (d.pointerCount >= 2) {
                    // Pinch Zooming halus responsif untuk mobile
                    final scaleDelta = d.scale / _lastScale;
                    _lastScale = d.scale;
                    ctrl.adjustZoom(scaleDelta, d.localFocalPoint);
                  } else {
                    if (_lastPanPoint != null) {
                      ctrl.panCamera(
                        d.localFocalPoint.dx - _lastPanPoint!.dx,
                        d.localFocalPoint.dy - _lastPanPoint!.dy,
                      );
                    }
                  }
                  _lastPanPoint = d.localFocalPoint;
                },
                onScaleEnd: (_) {
                  _lastPanPoint = null;
                  _lastScale = 1.0;
                },
                child: MouseRegion(
                  onHover: (e) {
                    final grid = _screenToGrid(e.localPosition, size);
                    if (grid != null) {
                      setState(() {
                        _hoverGridX = grid.x;
                        _hoverGridY = grid.y;
                      });
                    }
                  },
                  onExit: (_) {
                    setState(() {
                      _hoverGridX = null;
                      _hoverGridY = null;
                    });
                  },
                  child: AnimatedBuilder(
                    animation: _highlightPulseController,
                    builder: (context, _) {
                      return CustomPaint(
                        size: size,
                        painter: IsometricMapPainter(
                          cityMap: ctrl.cityMap,
                          buildings: ctrl.cityState.buildings,
                          selectedBuilding: ctrl.selectedBuilding,
                          cameraX: ctrl.cameraX,
                          cameraY: ctrl.cameraY,
                          zoom: ctrl.zoom,
                          hoverGridX: _hoverGridX,
                          hoverGridY: _hoverGridY,
                          selectedTool: ctrl.selectedTool,
                          highlightTile: widget.isTutorialMode
                              ? _tutorialManager?.activeSuggestedTile
                              : null,
                          tutorialPulse: _highlightPulseController.value,
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // 2. Kontrol Zoom Mengambang (Floating Mobile Zoom Controls)
          Positioned(
            right: 12,
            bottom: 16,
            child: GameZoomControls(controller: ctrl),
          ),
        ],
      ),
    );
  }

  void _showCaseStudyDialog(BuildContext context, Mission mission) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              const Icon(
                Icons.engineering_rounded,
                color: AppColors.primaryGreen,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  mission.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (mission.location.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.place_rounded,
                        size: 14,
                        color: AppColors.secondaryText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        mission.location,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                const Divider(),
                Text(
                  mission.caseStudy.isNotEmpty
                      ? mission.caseStudy
                      : mission.description,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.45,
                    color: AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Mengerti',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  void _confirmExitTutorial() {
    final stepNum = _tutorialManager?.currentStepNumber ?? 1;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF14241B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Jeda Tutorial?',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Progresmu tersimpan otomatis pada Tahap $stepNum dari 9.\n\nKamu dapat melanjutkan kembali dari tahap ini kapan saja. Mode Permainan Mandiri (Free Play) akan terbuka penuh setelah kamu menyelesaikan seluruh 9 tahap tutorial.',
          style: const TextStyle(
            color: AppColors.softMint,
            fontSize: 13,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Lanjut Praktik',
              style: TextStyle(
                color: AppColors.emeraldGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.darkNavy,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text(
              'Simpan & Keluar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
