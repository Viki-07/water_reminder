import 'package:flutter/foundation.dart';

import '../../core/storage/prefs_store.dart';
import 'profile_models.dart';

class ProfileController extends ChangeNotifier {
  ProfileController({required this.store});

  final PrefsStore store;

  UserProfile _profile = const UserProfile(
    name: 'Alex',
    age: 25,
    gender: Gender.other,
    weightKg: 70,
    activityLevel: ActivityLevel.sedentary,
    weatherFeel: WeatherFeel.mild,
  );

  UserProfile get profile => _profile;

  int get dailyGoalMl => calculateDailyGoalMl(_profile);

  Future<void> load() async {
    final json = store.getProfileJson();
    if (json != null) {
      _profile = UserProfile.fromJson(json);
    } else {
      _profile = const UserProfile(
        name: 'Alex',
        age: 25,
        gender: Gender.other,
        weightKg: 70,
        activityLevel: ActivityLevel.sedentary,
        weatherFeel: WeatherFeel.mild,
      );
    }
    notifyListeners();
  }

  Future<void> save(UserProfile profile) async {
    _profile = profile;
    notifyListeners();
    await store.setProfileJson(profile.toJson());
  }
}
