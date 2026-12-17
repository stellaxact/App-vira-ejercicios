class UserProfile {
  const UserProfile({
    this.name = '',
    this.age,
    this.heightCm,
    this.weightKg,
    this.goal = 'General',
    this.level = 'Principiante',
    this.location = 'Casa',
    this.equipment = const ['Peso corporal'],
    this.daysPerWeek = 3,
    this.minutesPerSession = 30,
  });

  final String name;
  final int? age;
  final double? heightCm;
  final double? weightKg;
  final String goal;
  final String level;
  final String location;
  final List<String> equipment;
  final int daysPerWeek;
  final int minutesPerSession;

  double? get bmi {
    if (heightCm == null ||
        weightKg == null ||
        heightCm! <= 0 ||
        weightKg! <= 0) {
      return null;
    }
    final m = heightCm! / 100.0;
    return weightKg! / (m * m);
  }

  UserProfile copyWith({
    String? name,
    int? age,
    double? heightCm,
    double? weightKg,
    String? goal,
    String? level,
    String? location,
    List<String>? equipment,
    int? daysPerWeek,
    int? minutesPerSession,
  }) {
    return UserProfile(
      name: name ?? this.name,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      goal: goal ?? this.goal,
      level: level ?? this.level,
      location: location ?? this.location,
      equipment: equipment ?? this.equipment,
      daysPerWeek: daysPerWeek ?? this.daysPerWeek,
      minutesPerSession: minutesPerSession ?? this.minutesPerSession,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'age': age,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'goal': goal,
    'level': level,
    'location': location,
    'equipment': equipment,
    'daysPerWeek': daysPerWeek,
    'minutesPerSession': minutesPerSession,
  };

  factory UserProfile.fromMap(Map<String, dynamic> map) => UserProfile(
    name: (map['name'] as String?) ?? '',
    age: (map['age'] as num?)?.toInt(),
    heightCm: (map['heightCm'] as num?)?.toDouble(),
    weightKg: (map['weightKg'] as num?)?.toDouble(),
    goal: (map['goal'] as String?) ?? 'General',
    level: (map['level'] as String?) ?? 'Principiante',
    location: (map['location'] as String?) ?? 'Casa',
    equipment:
        (map['equipment'] as List?)?.cast<String>() ?? const ['Peso corporal'],
    daysPerWeek: (map['daysPerWeek'] as num?)?.toInt() ?? 3,
    minutesPerSession: (map['minutesPerSession'] as num?)?.toInt() ?? 30,
  );
}
