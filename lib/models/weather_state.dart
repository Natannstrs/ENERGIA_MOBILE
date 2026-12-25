/// Tipe cuaca yang mempengaruhi produksi energi
enum WeatherType {
  sunny,   // Cerah – surya max, angin sedang
  cloudy,  // Mendung – surya rendah, angin sedang
  rainy,   // Hujan  – surya min, angin sedang
  windy,   // Berangin – surya sedang, angin max
  stormy,  // Badai – surya off, angin berbahaya (0)
}

/// State cuaca saat ini beserta faktor pengaruh produksi
class WeatherState {
  final WeatherType type;
  final double solarFactor;   // 0.0 – 1.0
  final double windFactor;    // 0.0 – 1.0
  final double hydroFactor;   // 0.0 – 1.0 (hujan meningkatkan debit air)
  final String displayName;
  final String description;

  const WeatherState({
    required this.type,
    required this.solarFactor,
    required this.windFactor,
    required this.hydroFactor,
    required this.displayName,
    required this.description,
  });

  // Preset cuaca berdasarkan tipe
  static WeatherState fromType(WeatherType type) {
    switch (type) {
      case WeatherType.sunny:
        return const WeatherState(
          type: WeatherType.sunny,
          solarFactor: 1.0,
          windFactor: 0.5,
          hydroFactor: 0.7,
          displayName: 'Cerah',
          description: 'Sinar matahari penuh, produksi surya maksimal.',
        );
      case WeatherType.cloudy:
        return const WeatherState(
          type: WeatherType.cloudy,
          solarFactor: 0.4,
          windFactor: 0.6,
          hydroFactor: 0.8,
          displayName: 'Mendung',
          description: 'Awan tebal, produksi surya berkurang.',
        );
      case WeatherType.rainy:
        return const WeatherState(
          type: WeatherType.rainy,
          solarFactor: 0.1,
          windFactor: 0.7,
          hydroFactor: 1.0,
          displayName: 'Hujan',
          description: 'Hujan deras, PLTA bekerja optimal.',
        );
      case WeatherType.windy:
        return const WeatherState(
          type: WeatherType.windy,
          solarFactor: 0.6,
          windFactor: 1.0,
          hydroFactor: 0.7,
          displayName: 'Berangin',
          description: 'Angin kencang, turbin angin bekerja maksimal.',
        );
      case WeatherType.stormy:
        return const WeatherState(
          type: WeatherType.stormy,
          solarFactor: 0.0,
          windFactor: 0.0,
          hydroFactor: 0.9,
          displayName: 'Badai',
          description: 'Cuaca ekstrem, panel surya dan turbin dinonaktifkan.',
        );
    }
  }

  /// Emoji cuaca untuk HUD
  String get emoji {
    switch (type) {
      case WeatherType.sunny:
        return '☀️';
      case WeatherType.cloudy:
        return '⛅';
      case WeatherType.rainy:
        return '🌧️';
      case WeatherType.windy:
        return '💨';
      case WeatherType.stormy:
        return '⛈️';
    }
  }
}

