import '../models/mission.dart';
import '../services/storage_service.dart';

/// Data master misi awal aplikasi ENERGIA berbasis studi kasus rekayasa energi riil di Indonesia
class MissionData {
  MissionData._();

  /// Skenario khusus untuk tutorial interaktif simulasi langsung di peta
  static const Mission tutorialMission = Mission(
    id: 0,
    title: 'TUTORIAL — DASAR SIMULASI ENERGIA',
    subtitle: 'Panduan Interaktif Lapangan',
    location: 'Pusat Pelatihan Rekayasa Energi',
    description:
        'Pelajari dasar-dasar tata kota isometrik, penempatan pembangkit terbarukan, penarikan kabel transmisi, dan cadangan baterai ESS secara langsung.',
    caseStudy:
        'Sesi Pelatihan Insinyur Baru:\nSelamat datang di simulator kota ENERGIA! Melalui panduan interaktif ini, kamu akan mempraktikkan langsung interaksi peta, mendirikan rumah warga, memasang panel surya, menyambungkan jaringan transmisi listrik (BFS), dan menyiapkan penyimpanan baterai.',
    category: 'Tutorial',
    energyTarget: 10.0,
    minStorageKwh: 20.0,
    requireAllPowered: true,
    startingBudget: 5000,
    unlocked: true,
    isCompleted: false,
  );

  /// Daftar 5 level tantangan studi kasus rekayasa energi riil
  static final List<Mission> initialMissions = [
    const Mission(
      id: 1,
      title: 'LEVEL 1 — ELEKTRIFIKASI DESA 3T',
      subtitle: 'Microgrid Mandiri Desa Sukamaju',
      location: 'Sumba Barat Daya, NTT',
      description:
          'Bangun sistem microgrid surya fotovoltaik (PLTS) dan cadangan baterai ESS untuk desa terpencil yang belum terjangkau grid PLN. Pastikan Puskesmas dan seluruh rumah warga teraliri listrik stabil tanpa blackout.',
      caseStudy:
          'Studi Kasus Riil:\nDesa Sukamaju memiliki 3 rumah warga dan 1 Puskesmas Pembantu (Pustu) yang menyimpan vaksin polio & obat-obatan di lemari pendingin (beban total desa 15 kW). Belum ada jaringan transmisi PLN.\n\nTantangan Rekayasa:\n1. Bangun pembangkit PLTS di lahan terbuka.\n2. Pasang sistem penyimpanan energi baterai (ESS) minimal 20 kWh untuk menjamin lemari pendingin vaksin tetap menyala saat malam hari.\n3. Tarik kabel transmisi ke seluruh rumah dan Puskesmas (100% bangunan harus terhubung & bertenaga).\n4. Kelola anggaran hibah desa yang terbatas (\$2,800).',
      category: 'Solar Energy',
      energyTarget: 15.0,
      minStorageKwh: 20.0,
      requireAllPowered: true,
      startingBudget: 2800,
      unlocked: true,
      isCompleted: false,
    ),
    const Mission(
      id: 2,
      title: 'LEVEL 2 — PESISIR & COLD STORAGE IKAN',
      subtitle: 'Sistem Hibrida Angin-Surya Pesisir',
      location: 'Pulau Semau, Kupang, NTT',
      description:
          'Selamatkan hasil tangkapan nelayan dengan mengalirkan daya andal ke fasilitas cold storage pendingin ikan berkapasitas besar menggunakan kombinasi turbin angin (PLTB) dan surya.',
      caseStudy:
          'Studi Kasus Riil:\nKomunitas nelayan Pulau Semau merugi karena ikan tangkapan membusuk akibat fasilitas cold storage (beban 12 kW) kekurangan daya. Wilayah pesisir memiliki potensi angin pantai tinggi (8-11 m/s) terutama sore-malam, serta terik matahari siang hari.\n\nTantangan Rekayasa:\n1. Integrasikan PLTB (Turbin Angin) dan PLTS agar pasokan daya siang-malam saling melengkapi (hibrida).\n2. Bangun Gardu Induk (Substation) untuk menstabilkan lonjakan arus start motor kompresor pendingin.\n3. Salurkan listrik ke 4 rumah nelayan dan fasilitas pabrik pendingin es.\n4. Capai total produksi minimal 25 kW dengan anggaran \$4,200.',
      category: 'Wind Energy',
      energyTarget: 25.0,
      minStorageKwh: 20.0,
      requireAllPowered: true,
      startingBudget: 4200,
      unlocked: false,
      isCompleted: false,
    ),
    const Mission(
      id: 3,
      title: 'LEVEL 3 — TRANSISI KAWASAN INDUSTRI HIJAU',
      subtitle: 'PLTA Mikrohidro & Dekarbonisasi Industri',
      location: 'DAS Sungai Citarum, Jawa Barat',
      description:
          'Transisikan kawasan manufaktur padat energi menuju Net-Zero Emission dengan memanfaatkan aliran sungai deras untuk PLTA mikrohidro sebagai beban dasar (baseload) 24 jam.',
      caseStudy:
          'Studi Kasus Riil:\nKawasan industri manufaktur dan pengolahan limbah dituntut menurunkan emisi karbon 100%. Beban industri sangat sensitif terhadap kedip tegangan (voltage dip) yang bisa merusak mesin cetak dan reaktor.\n\nTantangan Rekayasa:\n1. Tempatkan PLTA Mikrohidro di bantaran sungai untuk menghasilkan pasokan daya konstan 24 jam.\n2. Tambahkan PLTS dan ESS untuk memitigasi lonjakan beban siang hari.\n3. Bangun gardu distribusi dan jaringan kabel ke 2 pabrik dan fasilitas publik pengawas lingkungan.\n4. Penuhi target daya 35 kW tanpa defisit daya dengan anggaran \$5,500.',
      category: 'Hybrid Energy',
      energyTarget: 35.0,
      minStorageKwh: 40.0,
      requireAllPowered: true,
      startingBudget: 5500,
      unlocked: false,
      isCompleted: false,
    ),
    const Mission(
      id: 4,
      title: 'LEVEL 4 — SMART CAMPUS & MULTI-GRID',
      subtitle: 'Microgrid Cerdas Kampus Nusantara',
      location: 'Sepaku, Ibu Kota Nusantara (IKN)',
      description:
          'Rancang arsitektur microgrid cerdas multi-pembangkit untuk kompleks kampus riset terpadu dengan standar keandalan tinggi dan proteksi redundansi ganda.',
      caseStudy:
          'Studi Kasus Riil:\nKampus Riset Terpadu Nusantara terdiri dari gedung rektorat, laboratorium rekayasa energi, dan kompleks asrama mahasiswa. Membutuhkan kontinuitas daya tingkat tinggi (99.99% uptime) dengan pemanfaatan 100% energi terbarukan lokal.\n\nTantangan Rekayasa:\n1. Kombinasikan PLTS atap, Turbin Angin, dan Bank Baterai ESS skala utilitas.\n2. Pasang minimal 2 Gardu Induk (Substation) untuk membagi beban zona perumahan dan zona fasilitas publik/riset.\n3. Hubungkan seluruh cluster bangunan ke jaringan tanpa overload.\n4. Capai target produksi 50 kW dan simpanan baterai minimal 40 kWh dengan anggaran \$7,500.',
      category: 'Smart City',
      energyTarget: 50.0,
      minStorageKwh: 40.0,
      requireAllPowered: true,
      startingBudget: 7500,
      unlocked: false,
      isCompleted: false,
    ),
    const Mission(
      id: 5,
      title: 'LEVEL 5 — KETAHANAN EKSTREM METROPOLITAN',
      subtitle: 'Ketahanan Cuaca & Grid Islanding',
      location: 'Kota Mandiri Eco-Metropolis, Natuna',
      description:
          'Pertahankan integritas sistem kelistrikan kota metropolitan di tengah kondisi cuaca ekstrem badai tropis, anjloknya radiasi matahari, dan tuntutan zero-blackout untuk rumah sakit darurat.',
      caseStudy:
          'Studi Kasus Riil:\nKota metropolitan pulau terluar menghadapi musim siklon tropis basah. Radiasi matahari anjlok drastis (tutupan awan tebal & hujan), sementara angin kencang berisiko merusak sistem konvensional. Rumah sakit rujukan dan klaster hunian padat tidak boleh mengalami pemadaman sedetik pun.\n\nTantangan Rekayasa:\n1. Optimalkan PLTA aliran deras sungai sebagai penopang utama saat surya anjlok.\n2. Bangun bank baterai ESS berkapasitas sangat tinggi (minimal 60 kWh) dan gardu ganda berproteksi.\n3. Salurkan listrik bertegangan stabil ke seluruh penjuru kota.\n4. Capai target ketahanan 65 kW dan 100% gedung teraliri listrik dalam anggaran \$9,500.',
      category: 'Smart City',
      energyTarget: 65.0,
      minStorageKwh: 60.0,
      requireAllPowered: true,
      startingBudget: 9500,
      unlocked: false,
      isCompleted: false,
    ),
  ];

  /// Mengambil daftar misi dengan sinkronisasi status progres lokal
  static List<Mission> getMissions() {
    final completed = StorageService.getCompletedLevels();

    return initialMissions.map((m) {
      final isDone = completed.contains(m.id);
      final isUnlocked = m.id == 1 || completed.contains(m.id - 1);
      return m.copyWith(
        unlocked: isUnlocked,
        isCompleted: isDone,
      );
    }).toList();
  }
}
