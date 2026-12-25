/// Aksi dan event yang dipicu selama gameplay untuk memvalidasi tutorial interaktif
enum TutorialAction {
  cameraMoved,
  cameraZoomed,
  tileSelected,
  toolSelected,
  buildingPlaced,
  buildingInfoOpened,
  powerGridConnected,
  energyDashboardInspected,
  batteryPlaced,
  finalChallengeMet,
}

/// Area UI yang di-highlight atau ditunjuk oleh tutorial overlay
enum TutorialHighlightTarget {
  none,
  map,
  toolbar,
  hud,
  infoPanel,
  targetBar,
}

