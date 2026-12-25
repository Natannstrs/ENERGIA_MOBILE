import 'dart:math';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../tutorial/tutorial_manager.dart';
import '../tutorial/tutorial_target_registry.dart';

/// Overlay visual animasi: Pulsing Spotlight, Arrow Pointer, dan Spotlight Cutout
class TutorialSpotlightOverlay extends StatefulWidget {
  final TutorialManager manager;
  final Rect? Function(Point<int> tile)? tileRectGetter;
  final Offset? Function(Point<int> tile)? tileToScreenMapper;

  const TutorialSpotlightOverlay({
    super.key,
    required this.manager,
    this.tileRectGetter,
    this.tileToScreenMapper,
  });

  @override
  State<TutorialSpotlightOverlay> createState() => _TutorialSpotlightOverlayState();
}

class _TutorialSpotlightOverlayState extends State<TutorialSpotlightOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([widget.manager, _animController]),
      builder: (context, _) {
        final targetId = widget.manager.activeTargetId;
        if (targetId == TutorialTargetId.none || widget.manager.isCompleted) {
          return const SizedBox.shrink();
        }

        Rect? targetRect;
        bool isIsoTile = false;

        if (targetId == TutorialTargetId.validPlacementTile) {
          final tile = widget.manager.activeSuggestedTile;
          if (tile != null) {
            if (widget.tileRectGetter != null) {
              targetRect = widget.tileRectGetter!(tile);
            } else if (widget.tileToScreenMapper != null) {
              final center = widget.tileToScreenMapper!(tile);
              if (center != null) {
                targetRect = Rect.fromCenter(center: center, width: 68, height: 38);
              }
            }
            if (targetRect != null) {
              isIsoTile = true;
            }
          }
        } else {
          targetRect = TutorialTargetRegistry.instance.getTargetRect(targetId);
        }

        if (targetRect == null) {
          return const SizedBox.shrink();
        }

        // Konversi koordinat global targetRect ke sistem koordinat lokal overlay
        final overlayRenderBox = context.findRenderObject() as RenderBox?;
        if (overlayRenderBox != null && overlayRenderBox.attached) {
          final overlayOrigin = overlayRenderBox.localToGlobal(Offset.zero);
          targetRect = targetRect.shift(-overlayOrigin);
        }

        final t = _animController.value;
        final bounceOffset = sin(t * pi) * 7.0;
        final pulseScale = 1.0 + (t * 0.12);
        final pulseOpacity = (0.35 + (0.45 * (1.0 - t))).clamp(0.0, 1.0);

        return IgnorePointer(
          child: Stack(
            children: [
              // 1. Spotlight Background Dimming dengan Cutout Hole
              CustomPaint(
                size: Size.infinite,
                painter: _SpotlightBackdropPainter(
                  targetRect: targetRect,
                  isIsoTile: isIsoTile,
                  pulseScale: pulseScale,
                  pulseOpacity: pulseOpacity,
                ),
              ),

              // 2. Animated Arrow Pointer & Glowing Target Label Badge
              _buildArrowPointer(targetRect, bounceOffset, isIsoTile: isIsoTile),
            ],
          ),
        );
      },
    );
  }

  Widget _buildArrowPointer(
    Rect targetRect,
    double bounceOffset, {
    bool isIsoTile = false,
  }) {
    final screenSize = MediaQuery.of(context).size;
    final isNearBottom = targetRect.center.dy > screenSize.height * 0.58;
    final isNearTop = targetRect.center.dy < screenSize.height * 0.32;

    final label = widget.manager.activeTargetLabel;
    final isPlacement = widget.manager.isPlacementSubstep;
    final accentColor = isIsoTile
        ? Colors.white
        : (isPlacement ? AppColors.emeraldGreen : AppColors.orangeAccent);

    // Menentukan posisi panah (di atas target jika target di bawah, di bawah target jika di atas)
    double arrowX = targetRect.center.dx.clamp(70.0, screenSize.width - 70.0);
    double arrowY;
    bool pointDown;

    if (isIsoTile) {
      // Petak peta: panah selalu di atas petak, menunjuk lurus ke bawah tepat di puncak petak
      pointDown = true;
      arrowY = targetRect.top - 46 - bounceOffset;
    } else if (isNearBottom) {
      // Target di bagian bawah (Toolbar) → Panah di atas target, menunjuk KE BAWAH
      pointDown = true;
      arrowY = targetRect.top - 58 - bounceOffset;
    } else if (isNearTop) {
      // Target di bagian atas (HUD) → Panah di bawah target, menunjuk KE ATAS
      pointDown = false;
      arrowY = targetRect.bottom + 10 + bounceOffset;
    } else {
      // Target di tengah (Peta) → Panah di atas target, menunjuk KE BAWAH
      pointDown = true;
      arrowY = targetRect.top - 50 - bounceOffset;
    }

    return Positioned(
      left: arrowX - 70,
      top: arrowY,
      width: 140,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!pointDown) ...[
            // Panah menunjuk KE ATAS
            CustomPaint(
              size: const Size(20, 10),
              painter: _TriangleArrowPainter(color: accentColor, pointUp: true),
            ),
            const SizedBox(height: 2),
          ],

          // Label Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF14241B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: accentColor, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.5),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPlacement ? Icons.touch_app_rounded : Icons.flash_on_rounded,
                  size: 13,
                  color: accentColor,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          if (pointDown) ...[
            // Panah menunjuk KE BAWAH
            const SizedBox(height: 2),
            CustomPaint(
              size: const Size(20, 10),
              painter: _TriangleArrowPainter(color: accentColor, pointUp: false),
            ),
          ],
        ],
      ),
    );
  }
}

/// CustomPainter untuk meredupkan background dengan lubang spotlight + concentric pulsing rings
class _SpotlightBackdropPainter extends CustomPainter {
  final Rect targetRect;
  final bool isIsoTile;
  final double pulseScale;
  final double pulseOpacity;

  _SpotlightBackdropPainter({
    required this.targetRect,
    required this.isIsoTile,
    required this.pulseScale,
    required this.pulseOpacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final screenPath = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    // Area lubang spotlight (cutout hole)
    final inflated = isIsoTile ? targetRect.inflate(2.0) : targetRect.inflate(6.0);
    final holePath = Path();

    if (isIsoTile) {
      // Bentuk belah ketupat isometrik presisi untuk petak peta
      holePath.moveTo(inflated.center.dx, inflated.top);
      holePath.lineTo(inflated.right, inflated.center.dy);
      holePath.lineTo(inflated.center.dx, inflated.bottom);
      holePath.lineTo(inflated.left, inflated.center.dy);
      holePath.close();
    } else {
      // Bentuk rounded rect untuk tombol UI & HUD chips
      holePath.addRRect(RRect.fromRectAndRadius(inflated, const Radius.circular(14)));
    }

    // Path kombinasi: Background gelap dikurangi lubang target
    final backgroundPath = Path.combine(PathOperation.difference, screenPath, holePath);

    // 1. Gambar backdrop gelap lembut
    final bgPaint = Paint()..color = Colors.black.withValues(alpha: 0.38);
    canvas.drawPath(backgroundPath, bgPaint);

    // 2. Gambar Concentric Pulsing Glow Rings di sekeliling target
    final ringCenter = targetRect.center;

    if (isIsoTile) {
      // Ring putih neon berdenyut presisi mengikuti rasio 2:1 piksel isometrik
      final whiteRing1 = Paint()
        ..color = Colors.white.withValues(alpha: (pulseOpacity * 0.85).clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

      final whiteRing2 = Paint()
        ..color = Colors.white.withValues(alpha: (pulseOpacity * 0.40).clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6.0);

      final rx1 = (targetRect.width * 0.5) * pulseScale;
      final ry1 = (targetRect.height * 0.5) * pulseScale;
      _drawIsoDiamond(canvas, ringCenter, rx1, ry1, whiteRing1);

      final rx2 = (targetRect.width * 0.5 + 8) * pulseScale;
      final ry2 = (targetRect.height * 0.5 + 4) * pulseScale;
      _drawIsoDiamond(canvas, ringCenter, rx2, ry2, whiteRing2);
    } else {
      final baseRadius = max(targetRect.width, targetRect.height) * 0.58;

      final ring1Paint = Paint()
        ..color = AppColors.emeraldGreen.withValues(alpha: pulseOpacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

      final ring2Paint = Paint()
        ..color = AppColors.orangeAccent.withValues(alpha: (pulseOpacity * 0.6).clamp(0.0, 1.0))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);

      canvas.drawCircle(ringCenter, baseRadius * pulseScale, ring1Paint);
      canvas.drawCircle(ringCenter, baseRadius * (pulseScale + 0.12), ring2Paint);
    }
  }

  void _drawIsoDiamond(Canvas canvas, Offset center, double rx, double ry, Paint paint) {
    final p = Path();
    p.moveTo(center.dx, center.dy - ry);
    p.lineTo(center.dx + rx, center.dy);
    p.lineTo(center.dx, center.dy + ry);
    p.lineTo(center.dx - rx, center.dy);
    p.close();
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(covariant _SpotlightBackdropPainter oldDelegate) {
    return oldDelegate.targetRect != targetRect ||
        oldDelegate.pulseScale != pulseScale ||
        oldDelegate.pulseOpacity != pulseOpacity;
  }
}

/// Painter segitiga panah bergradien
class _TriangleArrowPainter extends CustomPainter {
  final Color color;
  final bool pointUp;

  _TriangleArrowPainter({required this.color, required this.pointUp});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    if (pointUp) {
      path.moveTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
    } else {
      path.moveTo(0, 0);
      path.lineTo(size.width, 0);
      path.lineTo(size.width / 2, size.height);
    }
    path.close();

    // Shadow
    canvas.drawShadow(path, color, 4, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TriangleArrowPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.pointUp != pointUp;
  }
}

