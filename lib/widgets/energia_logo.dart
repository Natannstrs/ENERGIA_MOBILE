import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Widget Logo resmi ENERGIA
/// Menampilkan emblem petir hijau futuristik dan nama aplikasi opsional
class EnergiaLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool isLightText;
  final double? fontSize;

  const EnergiaLogo({
    super.key,
    this.size = 56.0,
    this.showText = true,
    this.isLightText = false,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final iconBoxSize = size;
    final calculatedFontSize = fontSize ?? (size * 0.42);

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Emblem Icon Box dengan Logo Resmi TEAM PATIMA - ENERGIA
        Container(
          width: iconBoxSize,
          height: iconBoxSize,
          decoration: BoxDecoration(
            color: AppColors.forestGreen,
            borderRadius: BorderRadius.circular(iconBoxSize * 0.28),
            boxShadow: [
              BoxShadow(
                color: AppColors.emeraldGreen.withValues(alpha: 0.25),
                blurRadius: iconBoxSize * 0.25,
                offset: Offset(0, iconBoxSize * 0.08),
              ),
            ],
            border: Border.all(
              color: AppColors.emeraldGreen.withValues(alpha: 0.6),
              width: 1.5,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.bolt_rounded,
                size: iconBoxSize * 0.65,
                color: AppColors.emeraldGreen,
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(iconBoxSize * 0.26),
                child: Image.asset(
                  'assets/images/app_logo.png',
                  width: iconBoxSize,
                  height: iconBoxSize,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),

        // Text Nama Aplikasi & Tim Pengembang
        if (showText) ...[
          SizedBox(width: size * 0.22),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TEAM PATIMA',
                style: TextStyle(
                  color: AppColors.emeraldGreen,
                  fontSize: (calculatedFontSize * 0.32).clamp(8.0, 14.0),
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'ENERGIA',
                style: TextStyle(
                  color: isLightText ? Colors.white : AppColors.primaryText,
                  fontSize: calculatedFontSize,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.0,
                  height: 1.05,
                ),
              ),
              Text(
                'ECO SIMULATION',
                style: TextStyle(
                  color: isLightText
                      ? AppColors.softMint.withValues(alpha: 0.8)
                      : AppColors.secondaryText,
                  fontSize: (calculatedFontSize * 0.36).clamp(7.0, 12.0),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
