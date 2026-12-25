import 'dart:math';
import 'tutorial_action.dart';
import 'tutorial_target_registry.dart';

/// Model data untuk satu langkah tutorial interaktif di dalam peta game
class TutorialStepData {
  final int number;
  final String title;
  final String subtitle;
  final String instruction;
  final String hint;
  final TutorialAction requiredAction;
  final TutorialHighlightTarget highlightTarget;
  final String targetUiName;
  final String successMessage;

  // Visual Spotlight & Dynamic Target Properties
  final TutorialTargetId targetId;
  final TutorialTargetId? placementTargetId;
  final String? placementInstruction;
  final String targetLabel;
  final Point<int>? suggestedTile;

  const TutorialStepData({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.instruction,
    required this.hint,
    required this.requiredAction,
    required this.highlightTarget,
    required this.targetUiName,
    required this.successMessage,
    this.targetId = TutorialTargetId.none,
    this.placementTargetId,
    this.placementInstruction,
    this.targetLabel = 'TEKAN DI SINI',
    this.suggestedTile,
  });
}
