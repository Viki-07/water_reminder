import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_assets.dart';
import '../../core/notifications/notification_service.dart';
import '../reminders/reminders_controller.dart';
import '../profile/profile_controller.dart';
import '../profile/profile_models.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _ScrollablePage extends StatelessWidget {
  const _ScrollablePage({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(padding: padding, child: child),
          ),
        );
      },
    );
  }
}

class _NameCard extends StatelessWidget {
  const _NameCard({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        color: theme.colorScheme.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your name',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 10.h),
          TextField(
            controller: controller,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'e.g. Alex',
              prefixIcon: const Icon(Icons.person_outline),
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 128,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 14.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18.r),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18.r),
                borderSide: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 128,
                  ),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18.r),
                borderSide: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({required this.selected, required this.onChanged});

  final Gender? selected;
  final ValueChanged<Gender?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        color: theme.colorScheme.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gender (optional)',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 10.h),
          DropdownButtonFormField<Gender?>(
            value: selected,
            isExpanded: true,
            items: const [null, ...Gender.values]
                .map(
                  (g) => DropdownMenuItem<Gender?>(
                    value: g,
                    child: Text(g?.name ?? 'Prefer not to say'),
                  ),
                )
                .toList(),
            onChanged: onChanged,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            decoration: InputDecoration(
              hintText: 'Prefer not to say',
              prefixIcon: const Icon(Icons.wc_outlined),
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 128,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 14.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18.r),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18.r),
                borderSide: BorderSide(
                  color: theme.colorScheme.outlineVariant.withValues(
                    alpha: 128,
                  ),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18.r),
                borderSide: BorderSide(
                  color: theme.colorScheme.primary,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityLevelCard extends StatelessWidget {
  const _ActivityLevelCard({required this.selected, required this.onChanged});

  final ActivityChoice selected;
  final ValueChanged<ActivityChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        color: theme.colorScheme.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Activity',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 12.h),
          GridView.count(
            crossAxisCount: 3,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            childAspectRatio: 1.15,
            children: [
              _ChoiceTile(
                icon: Icons.self_improvement,
                label: 'Sedentary',
                selected: selected == ActivityChoice.sedentary,
                onTap: () => onChanged(ActivityChoice.sedentary),
              ),
              _ChoiceTile(
                icon: Icons.directions_walk,
                label: 'Moderate',
                selected: selected == ActivityChoice.moderate,
                onTap: () => onChanged(ActivityChoice.moderate),
              ),
              _ChoiceTile(
                icon: Icons.fitness_center,
                label: 'Active',
                selected: selected == ActivityChoice.active,
                onTap: () => onChanged(ActivityChoice.active),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReminderToggleCard extends StatelessWidget {
  const _ReminderToggleCard({required this.enabled, required this.onChanged});

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        color: theme.colorScheme.surface,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart reminders',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'Recommended',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: enabled, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _FrequencyCard extends StatelessWidget {
  const _FrequencyCard({
    required this.intervalMinutes,
    required this.enabled,
    required this.onChanged,
  });

  final int intervalMinutes;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        color: theme.colorScheme.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reminder frequency',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _ChoicePill(
                  label: 'Every 30 min',
                  selected: intervalMinutes == 30,
                  enabled: enabled,
                  onTap: () => onChanged(30),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _ChoicePill(
                  label: 'Every 60 min',
                  selected: intervalMinutes == 60,
                  enabled: enabled,
                  onTap: () => onChanged(60),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(
            color: selected
                ? theme.colorScheme.primary.withValues(
                    alpha: enabled ? 153 : 64,
                  )
                : theme.colorScheme.outlineVariant,
          ),
          color: selected
              ? theme.colorScheme.primaryContainer.withValues(
                  alpha: enabled ? 89 : 40,
                )
              : theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: enabled ? 64 : 28,
                ),
        ),
        child: Center(
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: enabled
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final borderColor = selected
        ? theme.colorScheme.primary.withValues(alpha: 153)
        : theme.colorScheme.outlineVariant;

    final bg = selected
        ? theme.colorScheme.primaryContainer.withValues(alpha: 89)
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 64);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: borderColor),
          color: bg,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: theme.colorScheme.onSurfaceVariant),
            SizedBox(height: 8.h),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _controller = PageController();

  late final TextEditingController _nameController;

  int _page = 0;

  int _weightWhole = 70;
  bool _weightInKg = true;
  Gender? _gender;
  ActivityChoice _activity = ActivityChoice.sedentary;

  TimeOfDay _wake = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _sleep = const TimeOfDay(hour: 22, minute: 0);

  int _intervalMinutes = 60;
  bool _smartReminders = true;

  @override
  void initState() {
    super.initState();
    final currentName = context.read<ProfileController>().profile.name;
    _nameController = TextEditingController(text: currentName);
  }

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _goNext() async {
    if (_page >= 3) return;
    await _controller.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
    );
  }

  Future<void> _saveProfileAndReminderSettings() async {
    final profileController = context.read<ProfileController>();
    final remindersController = context.read<RemindersController>();

    final current = profileController.profile;
    final name = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : current.name;
    final weightKg = _weightInKg
        ? _weightWhole.toDouble()
        : (_weightWhole * 0.45359237);

    final activityLevel = _activity == ActivityChoice.sedentary
        ? ActivityLevel.sedentary
        : ActivityLevel.active;

    final updatedProfile = UserProfile(
      name: name,
      age: current.age,
      gender: _gender ?? current.gender,
      weightKg: weightKg,
      activityLevel: activityLevel,
      weatherFeel: current.weatherFeel,
    );

    await profileController.save(updatedProfile);

    final currentSettings = remindersController.settings;
    final nextSettings = currentSettings.copyWith(
      enabled: _smartReminders,
      intervalMinutes: _intervalMinutes,
      startHour: _wake.hour,
      startMinute: _wake.minute,
      endHour: _sleep.hour,
      endMinute: _sleep.minute,
    );

    await remindersController.update(nextSettings);
  }

  Future<void> _finish() async {
    await _saveProfileAndReminderSettings();
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 8.h),
            _DotsIndicator(activeIndex: _page, count: 4),
            SizedBox(height: 8.h),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (p) => setState(() => _page = p),
                children: [
                  _WelcomePage(onGetStarted: _goNext),
                  _PersonalInfoPage(
                    nameController: _nameController,
                    weightWhole: _weightWhole,
                    weightInKg: _weightInKg,
                    gender: _gender,
                    activity: _activity,
                    onWeightWholeChanged: (v) =>
                        setState(() => _weightWhole = v),
                    onWeightUnitChanged: (v) => setState(() => _weightInKg = v),
                    onGenderChanged: (v) => setState(() => _gender = v),
                    onActivityChanged: (v) => setState(() => _activity = v),
                    onContinue: () async {
                      await _saveProfileAndReminderSettings();
                      await _goNext();
                    },
                  ),
                  _WakeSleepPage(
                    wake: _wake,
                    sleep: _sleep,
                    onWakeChanged: (v) => setState(() => _wake = v),
                    onSleepChanged: (v) => setState(() => _sleep = v),
                    onContinue: () async {
                      await _saveProfileAndReminderSettings();
                      await _goNext();
                    },
                  ),
                  _ReminderPrefsPage(
                    intervalMinutes: _intervalMinutes,
                    smartReminders: _smartReminders,
                    onIntervalChanged: (v) =>
                        setState(() => _intervalMinutes = v),
                    onSmartChanged: (v) => setState(() => _smartReminders = v),
                    onContinue: () async {
                      final notifications = context.read<NotificationService>();
                      await _saveProfileAndReminderSettings();
                      if (_smartReminders) {
                        await notifications.requestPermissions();
                      }
                      await _finish();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16.h),
                  Center(
                    child: SvgPicture.asset(
                      AppAssets.onboardingHero,
                      height: 300.h,
                      width: 300.w,
                      fit: BoxFit.contain,
                    ),
                  ),

                  SizedBox(height: 18.h),
                  Text(
                    'Water Reminder',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    'Stay hydrated. Stay sharp.',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'Your smart water reminder, built for your daily routine.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 8.h),
                ],
              ),
            ),
          ),

          SizedBox(height: 24.h),

          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: FilledButton(
              onPressed: onGetStarted,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: Text(
                'Get Started',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum ActivityChoice { sedentary, moderate, active }

class _PersonalInfoPage extends StatelessWidget {
  const _PersonalInfoPage({
    required this.nameController,
    required this.weightWhole,
    required this.weightInKg,
    required this.gender,
    required this.activity,
    required this.onWeightWholeChanged,
    required this.onWeightUnitChanged,
    required this.onGenderChanged,
    required this.onActivityChanged,
    required this.onContinue,
  });

  final TextEditingController nameController;
  final int weightWhole;
  final bool weightInKg;
  final Gender? gender;
  final ActivityChoice activity;
  final ValueChanged<int> onWeightWholeChanged;
  final ValueChanged<bool> onWeightUnitChanged;
  final ValueChanged<Gender?> onGenderChanged;
  final ValueChanged<ActivityChoice> onActivityChanged;
  final Future<void> Function() onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<ProfileController>();

    final weightKg = weightInKg
        ? weightWhole.toDouble()
        : weightWhole * 0.45359237;
    final mappedActivity = activity == ActivityChoice.sedentary
        ? ActivityLevel.sedentary
        : ActivityLevel.active;

    final goal = calculateDailyGoalMl(
      UserProfile(
        name: nameController.text.trim().isNotEmpty
            ? nameController.text.trim()
            : controller.profile.name,
        age: controller.profile.age,
        gender: gender ?? controller.profile.gender,
        weightKg: weightKg,
        activityLevel: mappedActivity,
        weatherFeel: controller.profile.weatherFeel,
      ),
    );

    return _ScrollablePage(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Let's find your flow",
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            "We'll calculate your ideal daily water intake based on your body and lifestyle.",
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 18.h),
          _NameCard(controller: nameController),
          SizedBox(height: 14.h),
          _GoalCard(goalMl: goal),
          SizedBox(height: 14.h),
          _WeightCard(
            weightWhole: weightWhole,
            weightInKg: weightInKg,
            onWeightWholeChanged: onWeightWholeChanged,
            onWeightUnitChanged: onWeightUnitChanged,
          ),
          SizedBox(height: 14.h),
          _GenderCard(selected: gender, onChanged: onGenderChanged),
          SizedBox(height: 14.h),
          _ActivityLevelCard(selected: activity, onChanged: onActivityChanged),
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: FilledButton(
              onPressed: onContinue,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Calculate & Continue',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.onPrimary,
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Icon(Icons.arrow_forward, size: 18.r),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WakeSleepPage extends StatelessWidget {
  const _WakeSleepPage({
    required this.wake,
    required this.sleep,
    required this.onWakeChanged,
    required this.onSleepChanged,
    required this.onContinue,
  });

  final TimeOfDay wake;
  final TimeOfDay sleep;
  final ValueChanged<TimeOfDay> onWakeChanged;
  final ValueChanged<TimeOfDay> onSleepChanged;
  final Future<void> Function() onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _ScrollablePage(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Define your day.',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10.h),
          Text(
            "We'll use your sleep schedule to time your\n"
            "hydration reminders perfectly.",
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 22.h),
          _DayTimeCard(
            icon: Icons.wb_sunny_outlined,
            iconBackground: theme.colorScheme.primaryContainer.withValues(
              alpha: 120,
            ),
            title: 'I wake up at',
            time: wake,
            onChanged: onWakeChanged,
          ),
          SizedBox(height: 18.h),
          _DayTimeCard(
            icon: Icons.nights_stay_outlined,
            iconBackground: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 140),
            title: 'I go to bed at',
            time: sleep,
            onChanged: onSleepChanged,
          ),
          SizedBox(height: 60.h),
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: FilledButton(
              onPressed: onContinue,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: Text(
                'Set Schedule',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            'You can change these settings later.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: onContinue,
            child: Text(
              'SKIP FOR NOW',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DayTimeCard extends StatefulWidget {
  const _DayTimeCard({
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.time,
    required this.onChanged,
  });

  final IconData icon;
  final Color iconBackground;
  final String title;
  final TimeOfDay time;
  final ValueChanged<TimeOfDay> onChanged;
  static const int minuteStep = 15;

  @override
  State<_DayTimeCard> createState() => _DayTimeCardState();
}

class _DayTimeCardState extends State<_DayTimeCard> {
  late FixedExtentScrollController _hourController;
  late FixedExtentScrollController _minuteController;
  late FixedExtentScrollController _periodController;

  int get _minuteCount => (60 / _DayTimeCard.minuteStep).round();

  @override
  void initState() {
    super.initState();
    _initControllers(widget.time);
  }

  @override
  void didUpdateWidget(covariant _DayTimeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.time != widget.time) {
      _hourController.dispose();
      _minuteController.dispose();
      _periodController.dispose();
      _initControllers(widget.time);
      setState(() {});
    }
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    _periodController.dispose();
    super.dispose();
  }

  void _initControllers(TimeOfDay time) {
    final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final hourIndex = hour12 - 1;
    final minuteIndex = (time.minute / _DayTimeCard.minuteStep).round().clamp(
      0,
      _minuteCount - 1,
    );
    final periodIndex = time.period == DayPeriod.am ? 0 : 1;

    _hourController = FixedExtentScrollController(initialItem: hourIndex);
    _minuteController = FixedExtentScrollController(initialItem: minuteIndex);
    _periodController = FixedExtentScrollController(initialItem: periodIndex);
  }

  TimeOfDay _compose(int hourIndex, int minuteIndex, int periodIndex) {
    final hour12 = hourIndex + 1;
    final minute = (minuteIndex * _DayTimeCard.minuteStep).clamp(0, 59);
    final isPm = periodIndex == 1;
    final hour24 = (hour12 % 12) + (isPm ? 12 : 0);
    return TimeOfDay(hour: hour24, minute: minute);
  }

  void _emitChanged() {
    final next = _compose(
      _hourController.selectedItem,
      _minuteController.selectedItem,
      _periodController.selectedItem,
    );
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final hour = widget.time.hourOfPeriod == 0 ? 12 : widget.time.hourOfPeriod;
    final hh = hour.toString().padLeft(2, '0');
    final mm = widget.time.minute.toString().padLeft(2, '0');
    final ap = widget.time.period == DayPeriod.am ? 'AM' : 'PM';

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        border: Border.all(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 128,
          ),
        ),
        borderRadius: BorderRadius.circular(24.r),
        color: theme.colorScheme.surface,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44.r,
                height: 44.r,
                decoration: BoxDecoration(
                  color: widget.iconBackground,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Icon(widget.icon, color: theme.colorScheme.primary),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  widget.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '$hh:$mm $ap',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),
          _InlineTimeWheelPicker(
            hourController: _hourController,
            minuteController: _minuteController,
            periodController: _periodController,
            minuteStep: _DayTimeCard.minuteStep,
            onChanged: _emitChanged,
          ),
        ],
      ),
    );
  }
}

class _InlineTimeWheelPicker extends StatelessWidget {
  const _InlineTimeWheelPicker({
    required this.hourController,
    required this.minuteController,
    required this.periodController,
    required this.minuteStep,
    required this.onChanged,
  });

  final FixedExtentScrollController hourController;
  final FixedExtentScrollController minuteController;
  final FixedExtentScrollController periodController;
  final int minuteStep;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget chip(String text) {
      return Container(
        width: 76.w,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 110,
          ),
          borderRadius: BorderRadius.circular(14.r),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: theme.colorScheme.onSurface,
          ),
        ),
      );
    }

    Widget wheel({
      required FixedExtentScrollController controller,
      required int itemCount,
      required String Function(int i) label,
    }) {
      return SizedBox(
        width: 76.w,
        height: 104.h,
        child: CupertinoPicker(
          scrollController: controller,
          itemExtent: 40.h,
          onSelectedItemChanged: (_) => onChanged(),
          selectionOverlay: const SizedBox.shrink(),
          squeeze: 1.1,
          children: List.generate(itemCount, (i) => chip(label(i))),
        ),
      );
    }

    final colon = Text(
      ':',
      style: theme.textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w900,
        color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 140),
      ),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        wheel(
          controller: hourController,
          itemCount: 12,
          label: (i) => (i + 1).toString().padLeft(2, '0'),
        ),
        SizedBox(width: 10.w),
        colon,
        SizedBox(width: 10.w),
        wheel(
          controller: minuteController,
          itemCount: (60 / minuteStep).round(),
          label: (i) => (i * minuteStep).toString().padLeft(2, '0'),
        ),
        SizedBox(width: 10.w),
        wheel(
          controller: periodController,
          itemCount: 2,
          label: (i) => i == 0 ? 'AM' : 'PM',
        ),
      ],
    );
  }
}

class _ReminderPrefsPage extends StatelessWidget {
  const _ReminderPrefsPage({
    required this.intervalMinutes,
    required this.smartReminders,
    required this.onIntervalChanged,
    required this.onSmartChanged,
    required this.onContinue,
  });

  final int intervalMinutes;
  final bool smartReminders;
  final ValueChanged<int> onIntervalChanged;
  final ValueChanged<bool> onSmartChanged;
  final Future<void> Function() onContinue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return _ScrollablePage(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reminders your way',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            'Gentle nudges, not spam.',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 18.h),
          _ReminderToggleCard(
            enabled: smartReminders,
            onChanged: onSmartChanged,
          ),
          SizedBox(height: 14.h),
          _FrequencyCard(
            intervalMinutes: intervalMinutes,
            enabled: smartReminders,
            onChanged: onIntervalChanged,
          ),
          SizedBox(height: 14.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(18.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24.r),
              border: Border.all(color: theme.colorScheme.outlineVariant),
              color: theme.colorScheme.surface,
            ),
            child: Row(
              children: [
                Icon(Icons.notifications, color: theme.colorScheme.primary),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'We’ll send gentle reminders during your wake hours.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            height: 52.h,
            child: FilledButton(
              onPressed: onContinue,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              child: Text(
                'Enable Reminders',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goalMl});

  final int goalMl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        color: theme.colorScheme.surface,
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 140),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              'HEALTHY CHOICE',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            'Daily Goal',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                goalMl.toString(),
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.primary,
                ),
              ),
              SizedBox(width: 6.w),
              Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: Text(
                  'ml',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            'Based on your metrics',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            height: 50.h,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer.withValues(alpha: 89),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Icon(
              Icons.water_drop_outlined,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeightCard extends StatelessWidget {
  const _WeightCard({
    required this.weightWhole,
    required this.weightInKg,
    required this.onWeightWholeChanged,
    required this.onWeightUnitChanged,
  });

  final int weightWhole;
  final bool weightInKg;
  final ValueChanged<int> onWeightWholeChanged;
  final ValueChanged<bool> onWeightUnitChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.outlineVariant),
        color: theme.colorScheme.surface,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Your Weight',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              _UnitToggle(isKg: weightInKg, onChanged: onWeightUnitChanged),
            ],
          ),
          SizedBox(height: 14.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 128,
              ),
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    final next = (weightWhole - 1).clamp(20, 250);
                    onWeightWholeChanged(next);
                  },
                  icon: const Icon(Icons.remove),
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      weightWhole.toString(),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Text(
                        weightInKg ? 'kg' : 'lbs',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    final next = (weightWhole + 1).clamp(20, 250);
                    onWeightWholeChanged(next);
                  },
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UnitToggle extends StatelessWidget {
  const _UnitToggle({required this.isKg, required this.onChanged});

  final bool isKg;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 153),
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          _UnitPill(label: 'kg', selected: isKg, onTap: () => onChanged(true)),
          _UnitPill(
            label: 'lbs',
            selected: !isKg,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }
}

class _UnitPill extends StatelessWidget {
  const _UnitPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.activeIndex, required this.count});

  final int activeIndex;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final selected = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          width: selected ? 20 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.primary.withValues(alpha: 51),
            borderRadius: BorderRadius.circular(8.r),
          ),
        );
      }),
    );
  }
}
