import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/onboarding/onboarding_cubit.dart';
import '../features/onboarding/onboarding_flow.dart';
import 'app_shell.dart';

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

GoRouter createRouter(BuildContext context) {
  final onboarding = context.read<OnboardingCubit>();

  return GoRouter(
    initialLocation: '/app',
    refreshListenable: _GoRouterRefreshStream(onboarding.stream),
    redirect: (context, state) {
      final done = onboarding.state;
      final loc = state.matchedLocation;

      final inOnboarding = loc == '/onboarding';

      if (!done && !inOnboarding) return '/onboarding';
      if (done && inOnboarding) return '/app';

      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) {
          return OnboardingFlow(
            onFinished: () async {
              await context.read<OnboardingCubit>().complete();
              if (!context.mounted) return;
              context.go('/app');
            },
          );
        },
      ),
      GoRoute(
        path: '/app',
        builder: (context, state) => const AppShell(),
      ),
    ],
  );
}
