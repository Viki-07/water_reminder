import 'package:flutter/foundation.dart';
import '../../core/storage/prefs_store.dart';
import '../profile/profile_models.dart';

class InsightsController extends ChangeNotifier {
  InsightsController(this._store);

  final PrefsStore _store;

  Map<String, int> _history = {};
  Map<String, int> get history => _history;

  int _currentStreak = 0;
  int get currentStreak => _currentStreak;

  int _avgIntake = 0;
  int get avgIntake => _avgIntake;

  int _completionRate = 0;
  int get completionRate => _completionRate;

  int _hydrationScore = 0;
  int get hydrationScore => _hydrationScore;

  List<int> _trendData = [];
  List<int> get trendData => _trendData;

  Future<void> load() async {
    _history = _store.getHistory(); // Key: "yyyy-MM-dd", Value: ml

    // If history is empty, try to populate with at least today's current progress if available
    // But typically history is past days. We can merge "today" if we want live updates.
    // For now, let's stick to stored history for consistency + today from hydration state?
    // Simply using stored history is safer for "Insights" which usually means "Past".

    // 1. Calculate Streak
    _currentStreak = _calculateStreak();

    // 2. Calculate Average (Last 30 days)
    _avgIntake = _calculateAverage();

    // 3. Calculate Completion Rate
    _completionRate = await _calculateCompletionRate();

    // 4. Trend Data (Last 7 days for the chart)
    _trendData = _getTrendData();

    // 5. Score
    _hydrationScore = _calculateScore();

    notifyListeners();
  }

  int _calculateStreak() {
    if (_history.isEmpty) return 0;

    int streak = 0;
    // Check back from yesterday.
    // If today has data and meets goal, maybe we count it?
    // Usually streaks are calculated up to "yesterday" or include "today" if goal met.
    // For simplicity, let's count backwards from YESTERDAY.
    // If today is met, we add 1.

    // Better: Sort dates. Find consecutive chain ending at yesterday or today.
    final sortedKeys = _history.keys.toList()..sort();
    if (sortedKeys.isEmpty) return 0;

    final now = DateTime.now();
    final today = _ymd(now);
    final yesterday = _ymd(now.subtract(const Duration(days: 1)));

    // We need to know the goal to know if it counts.
    // Limitation: We only store "consumedMl". We don't store "goal" per day.
    // We'll estimate goal based on CURRENT profile (imperfect but standard MVP).
    final profileJson = _store.getProfileJson();
    int goal = 2000;
    if (profileJson != null) {
      final p = UserProfile.fromJson(profileJson);
      goal = calculateDailyGoalMl(p);
    }

    // Check if valid streak end
    final lastDate = sortedKeys.last;
    if (lastDate != today && lastDate != yesterday) {
      return 0; // Streak broken
    }

    // Walk backwards logic replaced by robust set check below

    // Simplest robust logic:
    // 1. Get Set of "Success Days"
    final successDays = <String>{};
    _history.forEach((date, ml) {
      if (ml >= goal) successDays.add(date);
    });

    streak = 0;
    // Start checking from Today
    var d = now;
    if (!successDays.contains(_ymd(d))) {
      // If Today not done, check Yesterday
      d = d.subtract(const Duration(days: 1));
      if (!successDays.contains(_ymd(d))) {
        return 0; // Neither today nor yesterday met goal
      }
    }

    // Now count backwards
    while (true) {
      if (successDays.contains(_ymd(d))) {
        streak++;
        d = d.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  int _calculateAverage() {
    if (_history.isEmpty) return 0;
    // Last 30 entries
    final values = _history.values.toList();
    final count = values.length;
    final total = values.fold(0, (a, b) => a + b);
    return count == 0 ? 0 : (total / count).round();
  }

  Future<int> _calculateCompletionRate() async {
    // Percentage of days in history where goal was met.
    if (_history.isEmpty) return 0;

    final profileJson = _store.getProfileJson();
    int goal = 2000;
    if (profileJson != null) {
      final p = UserProfile.fromJson(profileJson);
      goal = calculateDailyGoalMl(p);
    }

    int met = 0;
    _history.forEach((_, ml) {
      if (ml >= goal) met++;
    });

    return ((met / _history.length) * 100).round();
  }

  List<int> _getTrendData() {
    // Return last 7 days volume (including 0s for missing days)
    final now = DateTime.now();
    final data = <int>[];
    for (int i = 6; i >= 0; i--) {
      final d = now.subtract(Duration(days: i));
      final k = _ymd(d);
      data.add(_history[k] ?? 0);
    }
    return data;
  }

  int _calculateScore() {
    // 0-100 logic
    // Weighted: 40% consistency, 40% volume vs goal, 20% streak bonus
    // Mocking a "feel good" score for now based on completion rate
    if (_completionRate == 0 && _avgIntake == 0) return 0;

    double score = _completionRate * 0.7 + (_currentStreak * 2).clamp(0, 30);
    return score.clamp(0, 100).round();
  }

  String _ymd(DateTime d) {
    return "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }
}
