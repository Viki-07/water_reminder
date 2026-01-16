import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/notifications/notification_service.dart';
import '../core/storage/prefs_store.dart';
import '../features/onboarding/onboarding_cubit.dart';
import '../features/hydration/hydration_controller.dart';
import '../features/profile/profile_controller.dart';
import '../features/reminders/reminders_controller.dart';
import '../features/insights/insights_controller.dart';

List<SingleChildWidget> buildProviders({
  required PrefsStore store,
  required NotificationService notifications,
}) {
  return [
    Provider<PrefsStore>.value(value: store),
    Provider<NotificationService>.value(value: notifications),
    BlocProvider<OnboardingCubit>(create: (_) => OnboardingCubit(store: store)),
    ChangeNotifierProvider<ProfileController>(
      create: (context) => ProfileController(store: store)..load(),
    ),
    ChangeNotifierProvider<HydrationController>(
      create: (context) => HydrationController(store: store)..loadToday(),
    ),
    ChangeNotifierProvider<InsightsController>(
      create: (context) => InsightsController(store)..load(),
    ),
    ChangeNotifierProxyProvider2<
      NotificationService,
      HydrationController,
      RemindersController
    >(
      create: (context) => RemindersController(
        store: store,
        notifications: notifications,
        onQuickLogMl: (ml) {
          context.read<HydrationController>().addWater(ml);
        },
      )..load(),
      update: (context, notifications, hydration, controller) =>
          controller!..bindHydration(hydration),
    ),
  ];
}
