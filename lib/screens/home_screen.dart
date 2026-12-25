import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/routes/app_routes.dart';
import '../services/storage_service.dart';
import '../widgets/energia_logo.dart';
import '../widgets/primary_button.dart';
import '../widgets/mini_isometric_preview.dart';

/// Halaman Utama (Home Screen) aplikasi ENERGIA
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _playerName = 'Energy Engineer';
  int _totalScore = 0;
  double _energySaved = 0.0;
  int _completedCount = 0;
  bool _isTutorialDone = false;

  @override
  void initState() {
    super.initState();
    _loadPlayerData();
  }

  void _loadPlayerData() {
    setState(() {
      _playerName = StorageService.getPlayerName();
      _totalScore = StorageService.getTotalScore();
      _energySaved = StorageService.getEnergySaved();
      _completedCount = StorageService.getCompletedLevels().length;
      _isTutorialDone = StorageService.isTutorialCompleted();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Aplikasi & Settings Button
              _buildHeader(context),

              const SizedBox(height: 20),

              // 2. Greeting & Deskripsi
              _buildGreeting(),

              const SizedBox(height: 18),

              // 3. Mini Isometric City Preview (Spoiler Tampilan Game 2D)
              const MiniIsometricPreview(height: 145),

              const SizedBox(height: 16),

              // 4. Hero Section: "Build Your Green City" & Quick Stats
              _buildHeroCard(context),

              const SizedBox(height: 28),

              // 5. Section Spoiler Mekanisme Permainan
              _buildGameMechanicsSection(context),

              const SizedBox(height: 24),

              // 5b. Section Preview Simulasi Microgrid
              _buildSimulationPreviewPanel(),

              const SizedBox(height: 16),

              // 5c. Section Tujuan Permainan (Game Objective)
              _buildGameObjectiveCard(),

              const SizedBox(height: 28),

              // 6. Section Title Menu Utama
              const Text(
                'Menu Utama',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),

              const SizedBox(height: 14),

              // 7. Menu Feature Cards
              _buildFeatureCard(
                context: context,
                title: 'Misi & Level Tantangan',
                subtitle: _isTutorialDone
                    ? '5 Studi kasus rekayasa energi riil Indonesia'
                    : '🔒 Selesaikan 9 tahap tutorial wajib untuk membuka',
                icon: _isTutorialDone ? Icons.map_rounded : Icons.lock_outline_rounded,
                badge: _isTutorialDone ? '$_completedCount/5 Selesai' : 'Terkunci',
                accentColor: _isTutorialDone ? AppColors.primaryGreen : Colors.orangeAccent,
                route: AppRoutes.levels,
                onLockedTap: _isTutorialDone ? null : () => _showLockedTutorialDialog(context),
              ),

              const SizedBox(height: 12),

              _buildFeatureCard(
                context: context,
                title: 'Panduan & Tutorial Insinyur',
                subtitle: 'Pelajari mekanisme transmisi, cuaca & baterai',
                icon: Icons.school_rounded,
                badge: 'Panduan Cepat',
                accentColor: AppColors.emeraldGreen,
                route: AppRoutes.tutorial,
              ),

              const SizedBox(height: 12),

              _buildFeatureCard(
                context: context,
                title: 'Ensiklopedia Energi',
                subtitle: 'Pelajari teknologi surya, angin, air & baterai',
                icon: Icons.menu_book_rounded,
                badge: '4 Modul Edukasi',
                accentColor: AppColors.solarYellow,
                route: AppRoutes.encyclopedia,
              ),

              const SizedBox(height: 12),

              _buildFeatureCard(
                context: context,
                title: 'Pengaturan & Profil',
                subtitle: 'Atur suara, nama engineer, dan data game',
                icon: Icons.settings_rounded,
                badge: 'Sistem',
                accentColor: AppColors.darkNavy,
                route: AppRoutes.settings,
              ),

              const SizedBox(height: 32),

              // 8. Footer ENERGIA
              _buildFooter(),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  /// Header dengan Logo ENERGIA & Shortcut Tombol Settings
  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const EnergiaLogo(size: 40),
        Row(
          children: [
            // Quick Tutorial Button in header
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: IconButton(
                icon: const Icon(Icons.help_outline_rounded, color: AppColors.primaryGreen, size: 22),
                tooltip: 'Panduan Tutorial',
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.tutorial);
                },
              ),
            ),
            const SizedBox(width: 8),
            // Settings Button
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: IconButton(
                icon: const Icon(Icons.settings_outlined, color: AppColors.primaryText, size: 22),
                tooltip: 'Pengaturan',
                onPressed: () async {
                  await Navigator.pushNamed(context, AppRoutes.settings);
                  _loadPlayerData();
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Greeting Section
  Widget _buildGreeting() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.waving_hand_rounded, size: 18, color: AppColors.orangeAccent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Selamat Datang, $_playerName!',
                style: const TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Kelola sistem energi bersih untuk kota yang hijau dan berkelanjutan.',
          style: TextStyle(
            color: AppColors.secondaryText,
            fontSize: 14,
            fontWeight: FontWeight.w400,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  /// Hero Card dengan Quick Stats & Tombol "Play Now"
  Widget _buildHeroCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.forestGreen.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldGreen.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.emeraldGreen.withValues(alpha: 0.4),
                          width: 1,
                        ),
                      ),
                      child: const Text(
                        'SIMULASI ISOMETRIK 2D',
                        style: TextStyle(
                          color: AppColors.softMint,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Build Your Green City',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Rancang jaringan microgrid, pasang gardu, dan penuhi kebutuhan energi warga.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.88),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.emeraldGreen.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.emeraldGreen.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                child: const Center(
                  child: Icon(
                    Icons.bolt_rounded,
                    color: AppColors.emeraldGreen,
                    size: 34,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Quick Stats Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _buildStatItem('Total Skor', '$_totalScore pts', Icons.stars_rounded, AppColors.orangeAccent),
                Container(width: 1, height: 28, color: Colors.white.withValues(alpha: 0.15)),
                _buildStatItem(
                  'Energi Bersih',
                  '${_energySaved.toStringAsFixed(1)} kWh',
                  Icons.bolt_rounded,
                  AppColors.emeraldGreen,
                ),
                Container(width: 1, height: 28, color: Colors.white.withValues(alpha: 0.15)),
                _buildStatItem('Level Terbuka', '$_completedCount/5', Icons.lock_open_rounded, AppColors.windCyan),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Action Buttons: Play Now & Panduan
          Row(
            children: [
              Expanded(
                flex: 3,
                child: PrimaryButton(
                  label: 'Play Now',
                  icon: _isTutorialDone ? Icons.play_arrow_rounded : Icons.school_rounded,
                  backgroundColor: AppColors.emeraldGreen,
                  textColor: AppColors.darkNavy,
                  onPressed: () async {
                    if (!_isTutorialDone) {
                      await Navigator.pushNamed(context, AppRoutes.interactiveTutorial);
                    } else {
                      await Navigator.pushNamed(context, AppRoutes.levels);
                    }
                    _loadPlayerData();
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(color: AppColors.softMint.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.menu_book_rounded, color: AppColors.softMint, size: 18),
                  label: const Text(
                    'Tutorial',
                    style: TextStyle(color: AppColors.softMint, fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.tutorial);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Section Spoiler Mekanisme Permainan
  Widget _buildGameMechanicsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: Text(
                'Mekanisme Permainan',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              icon: const Icon(Icons.arrow_forward_rounded, size: 14, color: AppColors.primaryGreen),
              label: const Text(
                'Lihat Panduan',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primaryGreen),
              ),
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.tutorial);
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        // 5 Kategori Mekanisme Game Lengkap
        Row(
          children: [
            Expanded(
              child: _buildMechanicCard(
                title: 'Tata Kota Isometrik',
                desc: 'Membangun rumah warga, jalan, fasilitas publik, dan tata kota hijau.',
                icon: Icons.location_city_rounded,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMechanicCard(
                title: 'Energi Terbarukan',
                desc: 'Memanfaatkan panel surya, turbin angin, dan PLTA mikrohidro.',
                icon: Icons.solar_power_rounded,
                color: AppColors.solarYellow,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMechanicCard(
                title: 'Jaringan Transmisi',
                desc: 'Konektivitas kabel & gardu induk berbasis algoritma penelusuran graf (BFS).',
                icon: Icons.electrical_services_rounded,
                color: AppColors.orangeAccent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMechanicCard(
                title: 'Penyimpanan Baterai',
                desc: 'Simpan daya surplus di bank baterai ESS untuk malam hari & anti-blackout.',
                icon: Icons.battery_charging_full_rounded,
                color: AppColors.windCyan,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildMechanicCard(
          title: 'Simulasi Energi & Cuaca Dinamis',
          desc: 'Kalkulasi real-time produksi kW, konsumsi beban, dan dampak atmosfer cerah/mendung/hujan/badai.',
          icon: Icons.insights_rounded,
          color: AppColors.emeraldGreen,
        ),
      ],
    );
  }

  /// Panel Cuplikan Dashboard Simulasi Microgrid (Data Ilustratif Nyata)
  Widget _buildSimulationPreviewPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF14241B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.emeraldGreen.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.emeraldGreen.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.analytics_rounded, size: 18, color: AppColors.emeraldGreen),
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Preview Dashboard Simulasi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Tampilan data telemetri microgrid saat simulasi berjalan',
                      style: TextStyle(
                        color: AppColors.softMint,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
                ),
                child: const Text(
                  'PREVIEW',
                  style: TextStyle(
                    color: Colors.amber,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Baris 1: Produksi vs Konsumsi vs Neraca
          Row(
            children: [
              _buildTelemetryItem(
                label: 'Total Produksi',
                value: '35.0 kW',
                sub: 'Surya + Angin',
                icon: Icons.bolt_rounded,
                color: AppColors.emeraldGreen,
              ),
              const SizedBox(width: 8),
              _buildTelemetryItem(
                label: 'Beban Konsumsi',
                value: '21.0 kW',
                sub: '3 Rumah + 1 RS',
                icon: Icons.power_rounded,
                color: AppColors.orangeAccent,
              ),
              const SizedBox(width: 8),
              _buildTelemetryItem(
                label: 'Neraca Daya',
                value: '+14.0 kW',
                sub: 'Surplus Aman',
                icon: Icons.trending_up_rounded,
                color: AppColors.windCyan,
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Baris 2: Baterai, Jaringan, Cuaca
          Row(
            children: [
              _buildTelemetryItem(
                label: 'Kapasitas Baterai',
                value: '40 kWh (85%)',
                sub: 'Charging aktif',
                icon: Icons.battery_charging_full_rounded,
                color: AppColors.emeraldGreen,
              ),
              const SizedBox(width: 8),
              _buildTelemetryItem(
                label: 'Transmisi BFS',
                value: '4/4 Tersambung',
                sub: '100% Elektrifikasi',
                icon: Icons.electrical_services_rounded,
                color: AppColors.softMint,
              ),
              const SizedBox(width: 8),
              _buildTelemetryItem(
                label: 'Kondisi Cuaca',
                value: 'Cerah ☀️ 28°C',
                sub: 'Efisiensi 100%',
                icon: Icons.wb_sunny_rounded,
                color: AppColors.solarYellow,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded, size: 13, color: AppColors.secondaryText),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Representasi contoh analitik in-game. Nilai riil dihitung dinamis sesuai tata letak kotamu.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 9.5,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryItem({
    required String label,
    required String value,
    required String sub,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 12, color: color),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(color: AppColors.secondaryText, fontSize: 9, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w800),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              sub,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 8.5),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// Card Tujuan Permainan (Game Objective)
  Widget _buildGameObjectiveCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.emeraldGreen.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.flag_rounded,
              color: AppColors.emeraldGreen,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tujuan Permainan',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Bangun kotamu sendiri yang mandiri dan berkelanjutan. Hasilkan energi terbarukan dari surya, angin, dan air, kelola distribusi jaringan listrik, dan ciptakan ekosistem kota yang berkembang tanpa krisis energi.',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMechanicCard({
    required String title,
    required String desc,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.primaryText,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 11,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  /// Feature Menu Card
  Widget _buildFeatureCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required String badge,
    required Color accentColor,
    required String route,
    VoidCallback? onLockedTap,
  }) {
    return InkWell(
      onTap: () async {
        if (onLockedTap != null) {
          onLockedTap();
          return;
        }
        await Navigator.pushNamed(context, route);
        _loadPlayerData();
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder, width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: accentColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.primaryText,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Text(
                          badge,
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.secondaryText,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  /// Footer ENERGIA
  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: AppColors.emeraldGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Flexible(
                child: Text(
                  'TEAM PATIMA • ENERGIA • Build Energy, Shape the Future.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Educational Renewable Energy Puzzle & Simulation',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  void _showLockedTutorialDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF14241B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.lock_rounded, color: Colors.orangeAccent, size: 24),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Free Play Terkunci',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: const Text(
          'Pemain diwajibkan menyelesaikan seluruh 9 tahap Tutorial Interaktif di dalam simulasi terlebih dahulu sebelum membuka Misi & Permainan Mandiri (Free Play).\n\nBuktikan pemahamanmu terhadap tata letak kota, transmisi daya, dan penyimpanan energi secara langsung!',
          style: TextStyle(color: AppColors.softMint, fontSize: 13, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Nanti', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.emeraldGreen,
              foregroundColor: AppColors.darkNavy,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.school_rounded, size: 16),
            label: const Text('Mulai Tutorial Wajib', style: TextStyle(fontWeight: FontWeight.w800)),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, AppRoutes.interactiveTutorial).then((_) => _loadPlayerData());
            },
          ),
        ],
      ),
    );
  }
}
