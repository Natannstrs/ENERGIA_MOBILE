/// Tipe bangunan yang tersedia dalam game ENERGIA
enum BuildingType {
  // Pembangkit Energi Terbarukan
  solarPanel,
  windTurbine,
  hydropower,

  // Infrastruktur Energi
  batteryStorage,
  powerLine,
  substation,

  // Bangunan Kota
  residentialHouse,
  factory,
  publicFacility,

  // Infrastruktur Jalan & Alam
  road,
  tree,
}

/// Kategori bangunan untuk UI toolbar
enum BuildingCategory {
  energy,
  infrastructure,
  residential,
  nature,
}

extension BuildingTypeExtension on BuildingType {
  /// Nama tampilan dalam Bahasa Indonesia
  String get displayName {
    switch (this) {
      case BuildingType.solarPanel:
        return 'Panel Surya';
      case BuildingType.windTurbine:
        return 'Turbin Angin';
      case BuildingType.hydropower:
        return 'PLTA Mikro';
      case BuildingType.batteryStorage:
        return 'Baterai';
      case BuildingType.powerLine:
        return 'Kabel Listrik';
      case BuildingType.substation:
        return 'Gardu Induk';
      case BuildingType.residentialHouse:
        return 'Rumah Warga';
      case BuildingType.factory:
        return 'Pabrik';
      case BuildingType.publicFacility:
        return 'Fasilitas Umum';
      case BuildingType.road:
        return 'Jalan';
      case BuildingType.tree:
        return 'Pohon';
    }
  }

  /// Deskripsi singkat bangunan
  String get description {
    switch (this) {
      case BuildingType.solarPanel:
        return 'Menghasilkan listrik dari sinar matahari';
      case BuildingType.windTurbine:
        return 'Menghasilkan listrik dari energi angin';
      case BuildingType.hydropower:
        return 'Pembangkit listrik tenaga air';
      case BuildingType.batteryStorage:
        return 'Menyimpan kelebihan energi listrik';
      case BuildingType.powerLine:
        return 'Menghubungkan jaringan listrik';
      case BuildingType.substation:
        return 'Distribusi listrik ke area luas';
      case BuildingType.residentialHouse:
        return 'Hunian warga yang membutuhkan listrik';
      case BuildingType.factory:
        return 'Industri dengan konsumsi listrik tinggi';
      case BuildingType.publicFacility:
        return 'Sekolah, RS, dan fasilitas publik';
      case BuildingType.road:
        return 'Infrastruktur jalan kota';
      case BuildingType.tree:
        return 'Penghijauan dan paru-paru kota';
    }
  }

  /// Kategori bangunan
  BuildingCategory get category {
    switch (this) {
      case BuildingType.solarPanel:
      case BuildingType.windTurbine:
      case BuildingType.hydropower:
      case BuildingType.batteryStorage:
        return BuildingCategory.energy;
      case BuildingType.powerLine:
      case BuildingType.substation:
        return BuildingCategory.infrastructure;
      case BuildingType.residentialHouse:
      case BuildingType.factory:
      case BuildingType.publicFacility:
        return BuildingCategory.residential;
      case BuildingType.road:
      case BuildingType.tree:
        return BuildingCategory.nature;
    }
  }

  /// Apakah bangunan ini adalah produsen energi
  bool get isProducer {
    return this == BuildingType.solarPanel ||
        this == BuildingType.windTurbine ||
        this == BuildingType.hydropower;
  }

  /// Apakah bangunan ini adalah konsumen energi
  bool get isConsumer {
    return this == BuildingType.residentialHouse ||
        this == BuildingType.factory ||
        this == BuildingType.publicFacility;
  }

  /// Apakah bangunan ini perlu terhubung ke jaringan listrik
  bool get needsPower {
    return isConsumer;
  }
}

