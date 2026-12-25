import 'dart:math';
import 'tutorial_action.dart';
import 'tutorial_step.dart';
import 'tutorial_target_registry.dart';

/// Data master 9 langkah tutorial interaktif ENERGIA dengan dukungan Visual Spotlight & Dynamic Target
class TutorialData {
  TutorialData._();

  static const List<TutorialStepData> steps = [
    // STEP 1 — WELCOME TO ENERGIA
    TutorialStepData(
      number: 1,
      title: 'Selamat Datang di ENERGIA!',
      subtitle: 'Navigasi Kamera Isometrik',
      instruction:
          'Selamat datang di ENERGIA! Geser peta (drag/pan) atau gunakan tombol Zoom (+ / -) / cubit layar (pinch zoom) untuk mengatur jarak pandang kotamu.',
      hint: 'Gunakan tombol zoom (+ / -) di kanan bawah, cubit 2 jari di layar, atau geser peta.',
      requiredAction: TutorialAction.cameraMoved,
      highlightTarget: TutorialHighlightTarget.map,
      targetId: TutorialTargetId.mapGridArea,
      targetLabel: 'ZOOM & GESER PETA',
      targetUiName: 'Kontrol Navigasi & Zoom',
      successMessage: 'Bagus! Kamu sudah menguasai navigasi kamera dan zoom 2D.',
    ),

    // STEP 2 — EXPLORE THE CITY
    TutorialStepData(
      number: 2,
      title: 'Kenali Lingkungan Kotamu',
      subtitle: 'Memilih Petak (Grid Tile)',
      instruction:
          'Kenali area yang tersedia untuk membangun kota. Ketuk petak hijau (tile) yang ditunjuk kotak putih bercahaya untuk memeriksa koordinatnya.',
      hint: 'Ketuk petak rumput hijau yang ditandai highlight putih di peta.',
      requiredAction: TutorialAction.tileSelected,
      highlightTarget: TutorialHighlightTarget.map,
      targetId: TutorialTargetId.validPlacementTile,
      suggestedTile: Point(8, 8),
      targetLabel: 'KETUK PETAK',
      targetUiName: 'Petak Grid Peta',
      successMessage: 'Hebat! Kamu telah memilih petak yang siap dibangun.',
    ),

    // STEP 3 — BUILD YOUR FIRST HOUSE
    TutorialStepData(
      number: 3,
      title: 'Bangun Rumah Pertama',
      subtitle: 'Mendirikan Hunian Warga',
      instruction: 'Setiap kota membutuhkan penduduk! Pilih tombol "Rumah Warga" pada toolbar di bawah.',
      placementInstruction: 'Bagus! Sekarang ketuk petak hijau yang ditandai kotak putih bercahaya untuk membangun rumah.',
      hint: 'Ketuk ikon Rumah Warga pada toolbar di bawah, lalu ketuk petak yang ditandai kotak putih presisi di peta.',
      requiredAction: TutorialAction.buildingPlaced,
      highlightTarget: TutorialHighlightTarget.toolbar,
      targetId: TutorialTargetId.residentialHouseButton,
      placementTargetId: TutorialTargetId.validPlacementTile,
      suggestedTile: Point(8, 8),
      targetLabel: 'RUMAH WARGA',
      targetUiName: 'Toolbar: Rumah Warga',
      successMessage: 'Rumah warga berhasil didirikan! Perhatikan ikon tanda silang merah: rumah ini belum teraliri listrik.',
    ),

    // STEP 4 — GENERATE RENEWABLE ENERGY
    TutorialStepData(
      number: 4,
      title: 'Hasilkan Energi Bersih',
      subtitle: 'Membangun Panel Surya (PLTS)',
      instruction: 'Warga membutuhkan listrik! Pilih tombol "Panel Surya" pada toolbar di bawah.',
      placementInstruction: 'Bagus! Tempatkan Panel Surya pada petak hijau kosong di samping perumahan.',
      hint: 'Pilih "Panel Surya" di toolbar bawah, lalu ketuk petak rumput yang ditunjuk panah.',
      requiredAction: TutorialAction.buildingPlaced,
      highlightTarget: TutorialHighlightTarget.toolbar,
      targetId: TutorialTargetId.solarPanelButton,
      placementTargetId: TutorialTargetId.validPlacementTile,
      suggestedTile: Point(7, 8),
      targetLabel: 'PANEL SURYA',
      targetUiName: 'Toolbar: Panel Surya',
      successMessage: 'Panel Surya fotovoltaik aktif menghasilkan daya listrik bersih!',
    ),

    // STEP 5 — UNDERSTAND ENERGY PRODUCTION
    TutorialStepData(
      number: 5,
      title: 'Pahami Produksi Energi',
      subtitle: 'Panel Informasi Bangunan',
      instruction:
          'Setiap pembangkit memiliki output daya. Ketuk Panel Surya yang baru kamu bangun untuk membuka Panel Informasi dan memeriksa spesifikasinya.',
      hint: 'Ketuk bangunan Panel Surya di peta untuk melihat kapasitas produksi kW dan statusnya.',
      requiredAction: TutorialAction.buildingInfoOpened,
      highlightTarget: TutorialHighlightTarget.infoPanel,
      targetId: TutorialTargetId.validPlacementTile,
      suggestedTile: Point(7, 8),
      targetLabel: 'PERIKSA PANEL SURYA',
      targetUiName: 'Panel Informasi Bangunan',
      successMessage: 'Panel Info terbuka! Kamu bisa melihat produksi kW dan kondisi operasional pembangkit.',
    ),

    // STEP 6 — CONNECT THE POWER GRID
    TutorialStepData(
      number: 6,
      title: 'Hubungkan Jaringan Listrik',
      subtitle: 'Transmisi Daya (BFS Connectivity)',
      instruction: 'Listrik tidak bisa mengalir tanpa jaringan! Pilih "Gardu Induk" pada toolbar di bawah.',
      placementInstruction: 'Tempatkan Gardu Induk di petak antara Panel Surya dan Rumah hingga rumah terhubung (jendela menyala kuning).',
      hint: 'Tempatkan Gardu Induk di petak bersebelahan antara Panel Surya dan Rumah.',
      requiredAction: TutorialAction.powerGridConnected,
      highlightTarget: TutorialHighlightTarget.toolbar,
      targetId: TutorialTargetId.substationButton,
      placementTargetId: TutorialTargetId.validPlacementTile,
      suggestedTile: Point(7, 7),
      targetLabel: 'GARDU INDUK',
      targetUiName: 'Toolbar: Gardu Induk',
      successMessage: 'Luar biasa! Algoritma transmisi BFS berhasil menghubungkan rumah warga ke pembangkit!',
    ),

    // STEP 7 — MANAGE ENERGY CONSUMPTION
    TutorialStepData(
      number: 7,
      title: 'Seimbangkan Pasokan Energi',
      subtitle: 'Memantau HUD Energi Kota',
      instruction:
          'Perhatikan indikator Produksi & Beban pada HUD di atas: amati angka Daya (kW) dan Beban Kota. Pastikan produksi melebihi kebutuhan kota!',
      hint: 'Periksa bar status HUD di bagian atas layar untuk memantau neraca daya listrik.',
      requiredAction: TutorialAction.energyDashboardInspected,
      highlightTarget: TutorialHighlightTarget.hud,
      targetId: TutorialTargetId.productionIndicator,
      targetLabel: 'PRODUKSI ENERGI',
      targetUiName: 'HUD: Produksi Listrik',
      successMessage: 'Sempurna! Kamu memahami cara menjaga keseimbangan neraca daya kota.',
    ),

    // STEP 8 — BATTERY STORAGE
    TutorialStepData(
      number: 8,
      title: 'Simpan Energi Cadangan',
      subtitle: 'Bank Baterai ESS (Zero Blackout)',
      instruction: 'Matahari tidak bersinar 24 jam. Pilih tombol "Baterai" (ESS) pada toolbar di bawah.',
      placementInstruction: 'Tempatkan Baterai ESS pada petak kosong kotamu untuk menyimpan surplus energi.',
      hint: 'Pilih "Baterai" di toolbar bawah dan tempatkan pada petak peta.',
      requiredAction: TutorialAction.batteryPlaced,
      highlightTarget: TutorialHighlightTarget.toolbar,
      targetId: TutorialTargetId.batteryStorageButton,
      placementTargetId: TutorialTargetId.validPlacementTile,
      suggestedTile: Point(9, 7),
      targetLabel: 'BATERAI ESS',
      targetUiName: 'Toolbar: Baterai',
      successMessage: 'Baterai ESS terpasang! Kelebihan daya kini otomatis tersimpan untuk malam hari.',
    ),

    // STEP 9 — FINAL CHALLENGE
    TutorialStepData(
      number: 9,
      title: 'Rancang Kota Berkelanjutan Mandiri',
      subtitle: 'Tantangan Akhir Insinyur ENERGIA',
      instruction:
          'Tantangan kelulusan: Pastikan kotamu memiliki minimal 1 Rumah bertenaga listrik, 1 Pembangkit aktif, jaringan 100% terhubung, dan baterai cadangan terpasang!',
      hint: 'Pastikan seluruh bangunan konsumen menyala hijau/kuning tanpa tanda peringatan terputus, lalu tekan "Periksa Kondisi".',
      requiredAction: TutorialAction.finalChallengeMet,
      highlightTarget: TutorialHighlightTarget.targetBar,
      targetId: TutorialTargetId.targetStatusBar,
      targetLabel: 'STATUS TARGET',
      targetUiName: 'Target Status Bar',
      successMessage: 'SELAMAT! Kotamu mandiri energi dan ramah lingkungan!',
    ),
  ];
}
