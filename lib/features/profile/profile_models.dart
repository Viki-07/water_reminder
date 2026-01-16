enum Gender { male, female, other }

enum ActivityLevel { sedentary, active }

enum WeatherFeel { cool, mild, hot }

class UserProfile {
  const UserProfile({
    required this.name,
    required this.age,
    required this.gender,
    required this.weightKg,
    required this.activityLevel,
    required this.weatherFeel,
  });

  final String name;
  final int age;
  final Gender gender;
  final double weightKg;
  final ActivityLevel activityLevel;
  final WeatherFeel weatherFeel;

  Map<String, dynamic> toJson() => {
        'name': name,
        'age': age,
        'gender': gender.name,
        'weightKg': weightKg,
        'activityLevel': activityLevel.name,
        'weatherFeel': weatherFeel.name,
      };

  static UserProfile fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: (json['name'] as String?)?.trim().isNotEmpty == true
          ? (json['name'] as String).trim()
          : 'Alex',
      age: (json['age'] as num?)?.toInt() ?? 25,
      gender: Gender.values
          .firstWhere((g) => g.name == (json['gender'] as String?), orElse: () => Gender.other),
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 70,
      activityLevel: ActivityLevel.values.firstWhere(
        (a) => a.name == (json['activityLevel'] as String?),
        orElse: () => ActivityLevel.sedentary,
      ),
      weatherFeel: WeatherFeel.values.firstWhere(
        (w) => w.name == (json['weatherFeel'] as String?),
        orElse: () => WeatherFeel.mild,
      ),
    );
  }
}

int calculateDailyGoalMl(UserProfile profile) {
  var base = (profile.weightKg * 35).round();
  if (profile.activityLevel == ActivityLevel.active) {
    base += 500;
  }

  switch (profile.weatherFeel) {
    case WeatherFeel.cool:
      base -= 250;
    case WeatherFeel.mild:
      break;
    case WeatherFeel.hot:
      base += 500;
  }

  if (base < 1200) base = 1200;
  if (base > 4500) base = 4500;
  return base;
}
