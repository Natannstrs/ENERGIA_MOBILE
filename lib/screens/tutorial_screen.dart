import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/routes/app_routes.dart';
import '../widgets/primary_button.dart';
import 'game_screen.dart';

/// Halaman Panduan & Tutorial Game Simulasi ENERGIA
class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  int _activeStep = 0;

  final List<_TutorialStep> _steps = const [
    _TutorialStep(
      number: 1,
      title: '3 Pilar Sistem Microgrid',
      subtitle: 'Memahami Siklus Aliran Daya',
      icon: Icons.hub_rounded,
      badgeColor: AppColors.primaryGreen,
      headline: 'Pembangkit ➔ Jaringan Transmisi ➔ Konsumen',
      description:
          'Di ENERGIA, kamu berperan sebagai insinyur microgrid. Kota tidak bisa menyala hanya dengan menaruh pembangkit di sembarang tempat. Terdapat 3 elemen wajib yang harus terhubung:',
      bullets: [
        '⚡ Pembangkit (Produsen): Panel Surya (siang hari), Turbin Angin (pesisir berangin), dan PLTA Mikrohidro (aliran sungai).',
        '🔌 Jaringan Transmisi: Tiang & Kabel Listrik serta Gardu Induk (Substation) sebagai jembatan pembawa arus tegangan stabil.',
        '🏡 Konsumen (Beban Listrik): Rumah Warga (3 kW), Puskesmas (6 kW), dan Pabrik Industri (12 kW).',
      ],
      tip: 'Jendela rumah warga akan MENYALA KUNING saat teraliri listrik, dan menjadi GELAP PADAM (tanda silang merah) jika kabel terputus.',
    ),
    _TutorialStep(
      number: 2,
      title: 'Menarik Kabel Listrik (BFS)',
      subtitle: 'Algoritma Konektivitas Graf',
      icon: Icons.electrical_services_rounded,
      badgeColor: AppColors.orangeAccent,
      headline: 'Sambungkan Seluruh Titik Tanpa Terputus',
      description:
          'Game ini menggunakan algoritma penelusuran graf Breadth-First Search (BFS) nyata. Setiap kali kamu menaruh kabel atau gardu:',
      bullets: [
        'Petak Bersebelahan: Kabel listrik harus menyentuh sisi petak pembangkit dan konsumen secara berurutan.',
        'Gardu Induk (Substation): Berfungsi sebagai pusat distribusi untuk menyalurkan tegangan ke area yang luas dan menstabilkan beban berat.',
        'Elektrifikasi 100%: Misi baru dianggap sukses jika seluruh rumah dan fasilitas publik di peta telah tersambung dan menyala.',
      ],
      tip: 'Manfaatkan tombol Gardu Induk di dekat kluster perumahan agar tidak boros menarik kabel panjang.',
    ),
    _TutorialStep(
      number: 3,
      title: 'Cuaca & Waktu Dinamis',
      subtitle: 'Fluktuasi Sinar Matahari & Angin',
      icon: Icons.wb_sunny_rounded,
      badgeColor: AppColors.solarYellow,
      headline: 'Waktu Bergerak & Cuaca Berubah Setiap 6 Jam',
      description:
          'Produksi energi terbarukan bersifat intermiten (fluktuatif) tergantung kondisi atmosfer waktu-nyata:',
      bullets: [
        '☀️ Cuaca Cerah: Panel Surya menghasilkan daya 100% maksimal.',
        '⛅ Mendung: Radiasi surya turun menjadi 40% karena tutupan awan.',
        '🌧️ Hujan Deras: Panel surya anjlok (10%), tetapi PLTA Mikrohidro meningkat optimal karena debit air bertambah.',
        '💨 Berangin: Turbin Angin bekerja 100% optimal siang maupun malam.',
        '⛈️ Badai: Cuaca ekstrem, efisiensi surya dan angin dinonaktifkan demi keselamatan.',
      ],
      tip: 'Kombinasikan Panel Surya dan Turbin Angin (Sistem Hibrida) agar pasokan daya siang dan malam saling melengkapi.',
    ),
    _TutorialStep(
      number: 4,
      title: 'Penyimpanan Baterai ESS',
      subtitle: 'Cadangan Daya Malam & Beban Kritis',
      icon: Icons.battery_charging_full_rounded,
      badgeColor: AppColors.windCyan,
      headline: 'Mencegah Blackout Pada Fasilitas Medis',
      description:
          'Baterai ESS (Energy Storage System) berfungsi seperti tandon penyimpan energi cadangan:',
      bullets: [
        'Kondisi Surplus (Produksi > Beban): Kelebihan listrik otomatis dialirkan ke baterai (efisiensi charging 95%).',
        'Kondisi Defisit (Produksi < Beban / Malam Hari): Baterai otomatis menyuplai kekurangan listrik ke jaringan.',
        'Beban Kritis: Puskesmas menyimpan kulkas vaksin yang butuh daya 24 jam. Misi mewajibkan kapasitas baterai minimal (misal ≥ 20 kWh).',
      ],
      tip: 'Perhatikan indikator LED hijau pada baterai di peta; itu menunjukkan kapasitas baterai yang terisi secara real-time.',
    ),
    _TutorialStep(
      number: 5,
      title: 'Studi Kasus Riil & Kemenangan',
      subtitle: 'Menyelesaikan Misi Rekayasa Nyata',
      icon: Icons.emoji_events_rounded,
      badgeColor: AppColors.emeraldGreen,
      headline: 'Kriteria Menang Berdasarkan Studi Kasus Indonesia',
      description:
          'Setiap level adalah studi kasus rekayasa nyata di Indonesia (Desa 3T Sumba Barat, Pesisir Semau, DAS Citarum, IKN, Natuna). Kamu menang jika:',
      bullets: [
        '1. Target Daya Bersih Tercapai: Total kW produksi melebihi target level.',
        '2. Kapasitas Baterai Terpasang: Memenuhi syarat cadangan daya malam hari.',
        '3. 100% Bangunan Terhubung: Seluruh rumah dan fasilitas publik desa menyala.',
        '4. Tanpa Defisit Daya: Sistem seimbang tanpa kelebihan beban (overload).',
        '5. Disiplin Anggaran: Mengelola modal hibah awal agar tidak bangkrut.',
      ],
      tip: 'Gunakan tombol Hapus / Bulldozer jika kamu salah menaruh kabel untuk mengembalikan sebagian anggaran modal.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final step = _steps[_activeStep];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Panduan & Tutorial Permainan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Step Progress Indicator Bar
            _buildProgressBar(),

            // Content Area
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner Pilihan: Mulai Tutorial Interaktif Langsung di Peta
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.emeraldGreen.withValues(alpha: 0.25),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.sports_esports_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SIMULASI INTERAKTIF',
                                  style: TextStyle(
                                    color: AppColors.softMint,
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Praktik Langsung di Peta',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.emeraldGreen,
                              foregroundColor: AppColors.darkNavy,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              minimumSize: Size.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const GameScreen(isTutorialMode: true),
                                ),
                              );
                            },
                            child: const Text(
                              'Mulai Simulasi',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Card Step Header
                    _buildStepHeader(step),

                    const SizedBox(height: 16),

                    // Headline Box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: step.badgeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: step.badgeColor.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.lightbulb_rounded, size: 20, color: step.badgeColor),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              step.headline,
                              style: TextStyle(
                                color: AppColors.forestGreen,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Description text
                    Text(
                      step.description,
                      style: const TextStyle(
                        color: AppColors.primaryText,
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Bullets list
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.cardBorder),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: step.bullets.map((b) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '• ',
                                  style: TextStyle(
                                    color: AppColors.primaryGreen,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    b,
                                    style: const TextStyle(
                                      color: AppColors.primaryText,
                                      fontSize: 12.5,
                                      height: 1.45,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Tip Pro Alert Box
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.softMint,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.emeraldGreen.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.star_rounded, color: AppColors.emeraldGreen, size: 22),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'TIPS INSINYUR',
                                  style: TextStyle(
                                    color: AppColors.forestGreen,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  step.tip,
                                  style: const TextStyle(
                                    color: AppColors.primaryText,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Bottom Navigation Controls
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      color: AppColors.surface,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Langkah ${_activeStep + 1} dari ${_steps.length}',
                style: const TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${((_activeStep + 1) / _steps.length * 100).toInt()}% Selesai',
                style: const TextStyle(
                  color: AppColors.primaryGreen,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: (_activeStep + 1) / _steps.length,
              minHeight: 6,
              backgroundColor: AppColors.cardBorder,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepHeader(_TutorialStep step) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: step.badgeColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Icon(step.icon, color: step.badgeColor, size: 26),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.subtitle.toUpperCase(),
                  style: TextStyle(
                    color: step.badgeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  step.title,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    final isLast = _activeStep == _steps.length - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Row(
        children: [
          if (_activeStep > 0) ...[
            Expanded(
              flex: 1,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  side: const BorderSide(color: AppColors.cardBorder),
                ),
                onPressed: () {
                  setState(() {
                    _activeStep--;
                  });
                },
                child: const Text(
                  'Sebelumnya',
                  style: TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: 2,
            child: PrimaryButton(
              label: isLast ? 'Mulai Simulasi Sekarang!' : 'Lanjut Panduan',
              icon: isLast ? Icons.play_arrow_rounded : Icons.arrow_forward_rounded,
              onPressed: () {
                if (isLast) {
                  Navigator.pushReplacementNamed(context, AppRoutes.levels);
                } else {
                  setState(() {
                    _activeStep++;
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TutorialStep {
  final int number;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color badgeColor;
  final String headline;
  final String description;
  final List<String> bullets;
  final String tip;

  const _TutorialStep({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.badgeColor,
    required this.headline,
    required this.description,
    required this.bullets,
    required this.tip,
  });
}

