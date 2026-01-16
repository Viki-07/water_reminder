import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/constants/app_fonts.dart';
import 'router.dart';

class WaterReminderApp extends StatelessWidget {
  const WaterReminderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2EA1B8),
        background: const Color(0xFFF2F7F8), // Light bluish-white background
        surface: Colors.white,
      ),
      fontFamily: AppFonts.plusJakartaSans,
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF2F7F8),
    );

    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      builder: (context, child) {
        final router = createRouter(context);

        return MaterialApp.router(
          title: 'Water Reminder',
          theme: theme,
          routerConfig: router,
        );
      },
    );
  }
}
