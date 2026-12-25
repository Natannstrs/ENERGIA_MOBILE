import 'package:flutter/material.dart';

/// Identifikasi target UI individual untuk sistem spotlight & visual guidance tutorial
enum TutorialTargetId {
  none,
  // Building Toolbar targets
  residentialHouseButton,
  solarPanelButton,
  windTurbineButton,
  batteryStorageButton,
  powerLineButton,
  substationButton,
  // Energy HUD targets
  productionIndicator,
  consumptionIndicator,
  batteryIndicator,
  gridConnectionIndicator,
  // Game Map & Panels
  mapGridArea,
  validPlacementTile,
  buildingInfoPanel,
  targetStatusBar,
}

/// Registry terpusat untuk GlobalKey target tutorial UI di seluruh game
class TutorialTargetRegistry {
  TutorialTargetRegistry._();
  static final TutorialTargetRegistry instance = TutorialTargetRegistry._();

  final Map<TutorialTargetId, GlobalKey> _keys = {};

  /// Mendapatkan atau membuat GlobalKey untuk target tertentu
  GlobalKey getKey(TutorialTargetId id) {
    return _keys.putIfAbsent(id, () => GlobalKey(debugLabel: 'tut_target_${id.name}'));
  }

  /// Mengambil bounding box global (Rect) target dari RenderBox aktif di layar
  Rect? getTargetRect(TutorialTargetId id) {
    final key = _keys[id];
    if (key == null) return null;
    final context = key.currentContext;
    if (context == null) return null;

    final renderBox = context.findRenderObject();
    if (renderBox is! RenderBox || !renderBox.attached) return null;

    final translation = renderBox.getTransformTo(null).getTranslation();
    final size = renderBox.size;
    return Rect.fromLTWH(translation.x, translation.y, size.width, size.height);
  }

  /// Otomatis menggulir scroll container (misal Toolbar horizontal) agar target terlihat
  void scrollToTarget(TutorialTargetId id) {
    final key = _keys[id];
    if (key == null) return;
    final context = key.currentContext;
    if (context == null) return;

    Scrollable.ensureVisible(
      context,
      alignment: 0.5,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }
}

