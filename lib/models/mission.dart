/// Model misi atau level pada ENERGIA berbasis studi kasus dunia nyata
class Mission {
  final int id;
  final String title;
  final String subtitle;
  final String location;
  final String description;
  final String caseStudy;
  final String category;
  final double energyTarget;
  final double minStorageKwh;
  final bool requireAllPowered;
  final int startingBudget;
  final bool unlocked;
  final bool isCompleted;

  const Mission({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.location = '',
    required this.description,
    this.caseStudy = '',
    required this.category,
    required this.energyTarget,
    this.minStorageKwh = 0.0,
    this.requireAllPowered = true,
    this.startingBudget = 3000,
    this.unlocked = false,
    this.isCompleted = false,
  });

  Mission copyWith({
    int? id,
    String? title,
    String? subtitle,
    String? location,
    String? description,
    String? caseStudy,
    String? category,
    double? energyTarget,
    double? minStorageKwh,
    bool? requireAllPowered,
    int? startingBudget,
    bool? unlocked,
    bool? isCompleted,
  }) {
    return Mission(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      location: location ?? this.location,
      description: description ?? this.description,
      caseStudy: caseStudy ?? this.caseStudy,
      category: category ?? this.category,
      energyTarget: energyTarget ?? this.energyTarget,
      minStorageKwh: minStorageKwh ?? this.minStorageKwh,
      requireAllPowered: requireAllPowered ?? this.requireAllPowered,
      startingBudget: startingBudget ?? this.startingBudget,
      unlocked: unlocked ?? this.unlocked,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'location': location,
      'description': description,
      'caseStudy': caseStudy,
      'category': category,
      'energyTarget': energyTarget,
      'minStorageKwh': minStorageKwh,
      'requireAllPowered': requireAllPowered,
      'startingBudget': startingBudget,
      'unlocked': unlocked,
      'isCompleted': isCompleted,
    };
  }

  factory Mission.fromMap(Map<String, dynamic> map) {
    return Mission(
      id: map['id'] as int? ?? 1,
      title: map['title'] as String? ?? '',
      subtitle: map['subtitle'] as String? ?? '',
      location: map['location'] as String? ?? '',
      description: map['description'] as String? ?? '',
      caseStudy: map['caseStudy'] as String? ?? '',
      category: map['category'] as String? ?? '',
      energyTarget: (map['energyTarget'] as num?)?.toDouble() ?? 0.0,
      minStorageKwh: (map['minStorageKwh'] as num?)?.toDouble() ?? 0.0,
      requireAllPowered: map['requireAllPowered'] as bool? ?? true,
      startingBudget: map['startingBudget'] as int? ?? 3000,
      unlocked: map['unlocked'] as bool? ?? false,
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }
}
