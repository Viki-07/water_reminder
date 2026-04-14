import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/storage/prefs_store.dart';

class OnboardingCubit extends Cubit<bool> {
  OnboardingCubit({required this.store}) : super(store.getOnboardingComplete());

  final PrefsStore store;

  Future<void> complete() async {
    await store.setOnboardingComplete(true);
    emit(true);
  }

  Future<void> reset() async {
    await store.setOnboardingComplete(false);
    emit(false);
  }

  Future<void> logout() async {
    await store.clearAll();
    emit(false);
  }
}
