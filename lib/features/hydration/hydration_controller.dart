import 'package:flutter/foundation.dart';

import '../../core/storage/prefs_store.dart';
import '../../core/utils/date_utils.dart';
import 'hydration_models.dart';

class HydrationController extends ChangeNotifier {
  HydrationController({required this.store});

  final PrefsStore store;

  HydrationState _state = HydrationState(dateYmd: '', consumedMl: 0);

  HydrationState get state => _state;

  Future<void> loadToday() async {
    final today = ymd(DateTime.now());
    final json = store.getHydrationJson();
    if (json != null) {
      final loaded = HydrationState.fromJson(json);
      if (loaded.dateYmd == today) {
        _state = loaded;
      } else {
        // Save old date's data to history
        if (loaded.dateYmd.isNotEmpty && loaded.consumedMl > 0) {
          final history = store.getHistory();
          history[loaded.dateYmd] = loaded.consumedMl;
          await store.setHistory(history);
        }
        _state = HydrationState(dateYmd: today, consumedMl: 0);
      }
    } else {
      _state = HydrationState(dateYmd: today, consumedMl: 0);
    }
    notifyListeners();
    await store.setHydrationJson(_state.toJson());
  }

  Future<void> addWater(
    int ml, {
    String type = 'Water',
    String title = 'Water',
    String subtitle = 'Hydration',
  }) async {
    if (ml <= 0) return;
    final today = ymd(DateTime.now());
    if (_state.dateYmd != today) {
      await loadToday();
    }

    final entry = HydrationEntry(
      amountMl: ml,
      timestamp: DateTime.now(),
      type: type,
      title: title,
      subtitle: subtitle,
    );

    final newEntries = List<HydrationEntry>.from(_state.entries)..add(entry);

    _state = _state.copyWith(
      consumedMl: _state.consumedMl + ml,
      entries: newEntries,
    );
    notifyListeners();
    await store.setHydrationJson(_state.toJson());
  }

  Future<void> resetToday() async {
    final today = ymd(DateTime.now());
    _state = HydrationState(dateYmd: today, consumedMl: 0);
    notifyListeners();
    await store.setHydrationJson(_state.toJson());
  }

  Future<void> removeEntry(HydrationEntry entry) async {
    final newEntries = List<HydrationEntry>.from(_state.entries);
    bool removed = newEntries.remove(entry);

    if (!removed) {
      // Fallback: match by properties
      final index = newEntries.indexWhere(
        (e) =>
            e.timestamp.isAtSameMomentAs(entry.timestamp) &&
            e.amountMl == entry.amountMl &&
            e.title == entry.title,
      );
      if (index != -1) {
        newEntries.removeAt(index);
        removed = true;
      }
    }

    if (!removed) return;

    final total = newEntries.fold(0, (sum, e) => sum + e.amountMl);

    _state = _state.copyWith(consumedMl: total, entries: newEntries);
    notifyListeners();
    await store.setHydrationJson(_state.toJson());
  }

  Future<void> removeLatest() async {
    final today = ymd(DateTime.now());
    if (_state.dateYmd != today || _state.entries.isEmpty) return;

    final newEntries = List<HydrationEntry>.from(_state.entries)..removeLast();
    final total = newEntries.fold(0, (sum, e) => sum + e.amountMl);

    _state = _state.copyWith(consumedMl: total, entries: newEntries);
    notifyListeners();
    await store.setHydrationJson(_state.toJson());
  }
}
