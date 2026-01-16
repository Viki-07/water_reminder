import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/providers.dart';
import 'core/notifications/notification_service.dart';
import 'core/storage/prefs_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final store = PrefsStore(prefs);

  final notifications = NotificationService();
  await notifications.init();

  runApp(
    MultiProvider(
      providers: buildProviders(store: store, notifications: notifications),
      child: const WaterReminderApp(),
    ),
  );
}
