import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/routes/app_routes.dart';
import '../services/storage_service.dart';
import '../widgets/energia_logo.dart';
import '../widgets/primary_button.dart';

/// Halaman Onboarding ENERGIA
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  Future<void> _handleStartAdventure(BuildContext context) async {
    await StorageService.setOnboardingCompleted(true);
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom - 32,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Top Bar with Logo
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: EnergiaLogo(size: 42),
                ),

                const SizedBox(height: 24),

                // Isometric Futuristic Eco-City Hero Illustration Card
                _buildIsometricIllustrationCard(),

                const SizedBox(height: 32),

                // Text Content
                Column(
                  children: [
                    // Badge Kategori
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.softMint,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.emeraldGreen.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.eco_rounded, size: 16, color: AppColors.primaryGreen),
                          SizedBox(width: 6),
                          Text(
                            'RENEWABLE SIMULATION',
                            style: TextStyle(
                              color: AppColors.primaryGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Judul Utama
                    const Text(
                      'Build Your Green City',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Deskripsi
                    const Text(
                      'Bangun kota masa depan dengan energi terbarukan. Susun pembangkit listrik, kelola energi, dan selesaikan berbagai tantangan melalui permainan interaktif.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 36),

                // Button Mulai Petualangan
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: PrimaryButton(
                    label: 'Mulai Petualangan',
                    icon: Icons.rocket_launch_rounded,
                    onPressed: () => _handleStartAdventure(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Visual Isometrik 2D Futuristik Eco-City
  Widget _buildIsometricIllustrationCard() {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: BoxDecoration(
        color: AppColors.forestGreen,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.forestGreen.withValues(alpha: 0.2),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Glow
          Positioned(
            top: 20,
            right: 30,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.emeraldGreen.withValues(alpha: 0.18),
              ),
            ),
          ),

          // Eco Elements Showcase
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Grid of Energy Modules
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildEcoModuleBadge(
                    icon: Icons.wb_sunny_rounded,
                    label: 'Solar Power',
                    color: AppColors.solarYellow,
                  ),
                  const SizedBox(width: 16),
                  _buildEcoModuleBadge(
                    icon: Icons.air_rounded,
                    label: 'Wind Turbine',
                    color: AppColors.windCyan,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildEcoModuleBadge(
                    icon: Icons.battery_charging_full_rounded,
                    label: 'Smart Storage',
                    color: AppColors.emeraldGreen,
                  ),
                  const SizedBox(width: 16),
                  _buildEcoModuleBadge(
                    icon: Icons.location_city_rounded,
                    label: 'Smart Grid',
                    color: AppColors.orangeAccent,
                  ),
                ],
              ),
            ],
          ),

          // Floating isometric tag
          Positioned(
            bottom: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'ISOMETRIC SIMULATION ENGINE',
                style: TextStyle(
                  color: AppColors.softMint,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEcoModuleBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      width: 130,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1B4E38),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: color.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
