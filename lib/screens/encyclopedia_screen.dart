import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Model item data ensiklopedia energi terbarukan
class EncyclopediaItem {
  final String id;
  final String name;
  final String category;
  final IconData icon;
  final Color accentColor;
  final String shortDescription;
  final String detailedOverview;
  final List<String> advantages;
  final String efficiency;
  final String environmentalImpact;

  const EncyclopediaItem({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.accentColor,
    required this.shortDescription,
    required this.detailedOverview,
    required this.advantages,
    required this.efficiency,
    required this.environmentalImpact,
  });
}

/// Halaman Ensiklopedia Energi (Energy Encyclopedia Screen)
class EncyclopediaScreen extends StatelessWidget {
  const EncyclopediaScreen({super.key});

  static const List<EncyclopediaItem> _items = [
    EncyclopediaItem(
      id: 'solar',
      name: 'Solar Energy (Energi Surya)',
      category: 'Fotovoltaik & Panas Surya',
      icon: Icons.wb_sunny_rounded,
      accentColor: AppColors.solarYellow,
      shortDescription:
          'Pemanfaatan radiasi sinar matahari menggunakan sel silikon fotovoltaik untuk menghasilkan arus listrik searah (DC).',
      detailedOverview:
          'Energi surya adalah sumber energi terbarukan paling melimpah di bumi. Panel fotovoltaik (PV) mengubah foton cahaya matahari langsung menjadi elektron listrik. Sangat fleksibel untuk atap rumah perkotaan maupun pembangkit skala besar di ladang surya.',
      advantages: [
        'Tidak menghasilkan emisi karbon atau gas rumah kaca saat beroperasi.',
        'Dapat dipasang secara modular pada atap bangunan perkotaan.',
        'Biaya pemeliharaan yang relatif rendah dan usia pakai lebih dari 25 tahun.',
      ],
      efficiency: '18% — 24%',
      environmentalImpact: 'Nol emisi langsung, jejak karbon sangat rendah.',
    ),
    EncyclopediaItem(
      id: 'wind',
      name: 'Wind Energy (Energi Angin)',
      category: 'Turbin Kinetik Angin',
      icon: Icons.air_rounded,
      accentColor: AppColors.windCyan,
      shortDescription:
          'Konversi energi kinetik hembusan angin menjadi energi mekanik putaran rotor yang menggerakkan generator listrik.',
      detailedOverview:
          'Turbin angin modern dirancang aerodinamis untuk menangkap kekuatan angin di darat (onshore) maupun di lepas pantai (offshore). Menjadi pilar utama pembangkitan listrik hijau dengan kapasitas produksi per unit yang sangat besar.',
      advantages: [
        'Sumber energi mandiri tanpa membutuhkan bahan bakar fosil.',
        'Dapat beroperasi siang dan malam selama terdapat aliran angin memadai.',
        'Penggunaan lahan sekitar turbin masih dapat digunakan untuk pertanian.',
      ],
      efficiency: '35% — 50%',
      environmentalImpact: 'Nol polusi udara, ramah iklim jangka panjang.',
    ),
    EncyclopediaItem(
      id: 'hydro',
      name: 'Hydropower (Energi Air)',
      category: 'Pembangkit Hidroelektrik',
      icon: Icons.water_drop_rounded,
      accentColor: AppColors.hydroBlue,
      shortDescription:
          'Pemanfaatan debit dan aliran air untuk memutar turbin air yang terhubung ke generator berkapasitas stabil.',
      detailedOverview:
          'Hydropower adalah salah satu teknologi energi terbarukan tertua dan paling andal di dunia. Aliran air dari bendungan atau sungai dialirkan melalui pipa tekan untuk memutar turbin hidroelektrik dengan stabilitas output yang sangat tinggi.',
      advantages: [
        'Tingkat keandalan dan kestabilan daya tertinggi (base-load power).',
        'Kemampuan respons cepat untuk menyeimbangkan beban puncak grid.',
        'Waduk penampung dapat dimanfaatkan untuk irigasi dan pengendalian banjir.',
      ],
      efficiency: '85% — 90%',
      environmentalImpact: 'Sumber energi bersih berjangka panjang.',
    ),
    EncyclopediaItem(
      id: 'battery',
      name: 'Battery Storage (Penyimpanan Baterai)',
      category: 'Sistem Penyimpanan Energi (BESS)',
      icon: Icons.battery_charging_full_rounded,
      accentColor: AppColors.emeraldGreen,
      shortDescription:
          'Sistem penyimpanan elektrokimia untuk menampung surplus energi terbarukan dan menyalurkannya saat beban puncak.',
      detailedOverview:
          'Battery Energy Storage System (BESS) menggunakan sel baterai Lithium Iron Phosphate (LFP) atau Solid-State untuk menstabilkan jaringan listrik. Baterai menjamin stabilitas pasokan ketika produksi surya atau angin mengalami fluktuasi cuaca.',
      advantages: [
        'Menghilangkan masalah intermitensi pada pembangkit tenaga surya dan angin.',
        'Waktu respons sub-detik untuk menjaga frekuensi jaringan listrik stabil.',
        'Mencegah pemborosan energi listrik berlebih (curtailment).',
      ],
      efficiency: '90% — 95%',
      environmentalImpact: 'Mendukung transisi energi 100% terbarukan.',
    ),
  ];

  void _showItemDetail(BuildContext context, EncyclopediaItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.cardBorder,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Header with icon
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: item.accentColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(item.icon, color: item.accentColor, size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.category.toUpperCase(),
                            style: TextStyle(
                              color: item.accentColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                            ),
                          ),
                          Text(
                            item.name,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 12),

                // Detailed overview
                const Text(
                  'Ikhtisar Teknologi',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  item.detailedOverview,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 18),

                // Key Advantages
                const Text(
                  'Keunggulan Utama',
                  style: TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ...item.advantages.map(
                  (adv) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          size: 16,
                          color: AppColors.emeraldGreen,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            adv,
                            style: const TextStyle(
                              color: AppColors.primaryText,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Efficiency & Impact Box
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Efisiensi Rata-rata',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.efficiency,
                              style: const TextStyle(
                                color: AppColors.primaryGreen,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(width: 1, height: 36, color: AppColors.cardBorder),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Dampak Lingkungan',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.environmentalImpact,
                              style: const TextStyle(
                                color: AppColors.primaryText,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Ensiklopedia Energi'),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          itemCount: _items.length,
          separatorBuilder: (ctx, index) => const SizedBox(height: 14),
          itemBuilder: (ctx, index) {
            final item = _items[index];
            return _buildItemCard(context, item);
          },
        ),
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, EncyclopediaItem item) {
    return InkWell(
      onTap: () => _showItemDetail(context, item),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.cardBorder, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: item.accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(item.icon, color: item.accentColor, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.category,
                        style: TextStyle(
                          color: item.accentColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.name,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 14,
                  color: AppColors.secondaryText,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              item.shortDescription,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
