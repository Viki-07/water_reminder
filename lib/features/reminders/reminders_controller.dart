import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/notifications/notification_service.dart';
import '../../core/storage/prefs_store.dart';
import 'reminder_models.dart';

typedef QuickLogMl = void Function(int ml);

class RemindersController extends ChangeNotifier {
  RemindersController({
    required this.store,
    required this.notifications,
    required this.onQuickLogMl,
  });

  final PrefsStore store;
  final NotificationService notifications;
  final QuickLogMl onQuickLogMl;

  ReminderSettings _settings = ReminderSettings.defaults;
  ReminderSettings get settings => _settings;

  StreamSubscription<NotificationResponse>? _sub;

  void bindHydration(Object _) {
    // Placeholder hook, keeping signature stable for proxy provider updates.
  }

  Future<void> load() async {
    final json = store.getReminderJson();
    if (json != null) {
      _settings = ReminderSettings.fromJson(json);
    }
    notifyListeners();

    _sub ??= notifications.responses.listen(_handleNotificationResponse);

    // Ensure notifications are scheduled/refreshed on app launch
    if (_settings.enabled) {
      // We don't request permissions on load to avoid jarring prompt,
      // but we try to reschedule (assuming perms granted).
      await reschedule();
    }
  }

  Future<void> update(ReminderSettings next) async {
    final wasEnabled = _settings.enabled;
    _settings = next;
    notifyListeners();
    await store.setReminderJson(_settings.toJson());

    if (_settings.enabled) {
      // If just enabled, or if settings changed while enabled, ensure permissions
      if (!wasEnabled) {
        await notifications.requestPermissions();
      }
      await reschedule();
    } else {
      await notifications.cancelAll();
    }
  }

  Future<void> reschedule() async {
    // 1. Cancel existing to avoid duplicates
    await notifications.cancelAll();
    if (!_settings.enabled) return;

    final now = tz.TZDateTime.now(tz.local);
    final interval = Duration(minutes: _settings.intervalMinutes);

    // 2. Schedule for the next 7 days to cover user inactivity
    int notificationId = 1000;

    for (int day = 0; day < 7; day++) {
      final date = now.add(Duration(days: day));

      // Skip weekends if setting enabled
      if (_settings.weekendRest) {
        if (date.weekday == DateTime.saturday ||
            date.weekday == DateTime.sunday) {
          continue;
        }
      }

      // Calculate start and end for this day
      final start = tz.TZDateTime(
        tz.local,
        date.year,
        date.month,
        date.day,
        _settings.startHour,
        _settings.startMinute,
      );

      var end = tz.TZDateTime(
        tz.local,
        date.year,
        date.month,
        date.day,
        _settings.endHour,
        _settings.endMinute,
      );

      // Handle overnight window (e.g. 10 PM to 7 AM next day)
      // Note: This logic assumes 'end' belongs to the session started on 'start'.
      // If end < start, it means it ends the next calendar day.
      if (end.isBefore(start)) {
        end = end.add(const Duration(days: 1));
      }

      // Generate times within this window
      var cursor = start;

      // If we are generating for "today", bump cursor to future
      if (day == 0) {
        if (now.isAfter(end)) continue; // Window passed for today
        if (now.isAfter(start)) {
          // Find next interval slot
          final offsetMinutes = now.difference(start).inMinutes;
          final intervalsPassed = (offsetMinutes / _settings.intervalMinutes)
              .ceil();
          cursor = start.add(interval * intervalsPassed);
        }
      }

      while (cursor.isBefore(end)) {
        // Double check we are in the future (relevant for today's first slot)
        if (cursor.isAfter(now)) {
          final payload = jsonEncode({NotificationService.payloadKeyMl: 250});

          await notifications.scheduleZoned(
            notificationId++,
            cursor,
            title: 'Time to drink water',
            body: 'Stay hydrated. Tap to log 250ml.',
            payload: payload,
          );
        }
        cursor = cursor.add(interval);
      }
    }
  }

  void _handleNotificationResponse(NotificationResponse response) {
    if (response.actionId == NotificationService.actionDrink250) {
      onQuickLogMl(250);
      return;
    }

    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;

    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map<String, dynamic>) {
        final ml = (decoded[NotificationService.payloadKeyMl] as num?)?.toInt();
        if (ml != null && ml > 0) {
          onQuickLogMl(ml);
        }
      }
    } catch (_) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('Invalid notification payload');
      }
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
