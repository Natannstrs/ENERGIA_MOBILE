/// Model profil pemain aplikasi ENERGIA
class PlayerProfile {
  final String name;
  final int totalScore;
  final List<int> completedLevels;
  final double energySaved;

  const PlayerProfile({
    this.name = 'Energy Engineer',
    this.totalScore = 0,
    this.completedLevels = const [],
    this.energySaved = 0.0,
  });

  PlayerProfile copyWith({
    String? name,
    int? totalScore,
    List<int>? completedLevels,
    double? energySaved,
  }) {
    return PlayerProfile(
      name: name ?? this.name,
      totalScore: totalScore ?? this.totalScore,
      completedLevels: completedLevels ?? this.completedLevels,
      energySaved: energySaved ?? this.energySaved,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'totalScore': totalScore,
      'completedLevels': completedLevels,
      'energySaved': energySaved,
    };
  }

  factory PlayerProfile.fromMap(Map<String, dynamic> map) {
    return PlayerProfile(
      name: map['name'] as String? ?? 'Energy Engineer',
      totalScore: map['totalScore'] as int? ?? 0,
      completedLevels: (map['completedLevels'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          const [],
      energySaved: (map['energySaved'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

