import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/widgets/app_background.dart';
import '../reminders/reminders_controller.dart';
import '../profile/profile_controller.dart';
import '../profile/profile_models.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

// ─── Reusable light card ─────────────────────────────────────────────────────
class _LightCard extends StatelessWidget {
  const _LightCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: AppColors.cardShadow,
      ),
      child: child,
    );
  }
}

// ─── Scrollable page ─────────────────────────────────────────────────────────
class _ScrollablePage extends StatelessWidget {
  const _ScrollablePage({required this.padding, required this.child});

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(padding: padding, child: child),
          ),
        );
      },
    );
  }
}

// ─── Primary CTA button ──────────────────────────────────────────────────────
class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !isLoading;

    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1.0 : 0.5,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: double.infinity,
          height: 56.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            color: AppColors.primary,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 77),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: isLoading
                ? SizedBox(
                    height: 22.r,
                    width: 22.r,
                    child: const CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                      if (icon != null) ...[
                        SizedBox(width: 8.w),
                        Icon(icon, size: 20.r, color: Colors.white),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

// ─── Step badge ──────────────────────────────────────────────────────────────
class _StepBadge extends StatelessWidget {
  const _StepBadge({required this.step, required this.total});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.surfaceTint,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.primary.withValues(alpha: 60)),
      ),
      child: Text(
        'STEP $step OF $total',
        style: TextStyle(
          fontSize: 11.sp,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// ─── Dots indicator ──────────────────────────────────────────────────────────
class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.activeIndex, required this.count});

  final int activeIndex;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final selected = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          width: selected ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.cardBorder,
            borderRadius: BorderRadius.circular(8.r),
          ),
        );
      }),
    );
  }
}

// ─── Choice tile (activity) ──────────────────────────────────────────────────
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.cardBorder,
            width: selected ? 2 : 1,
          ),
          color: selected ? AppColors.surfaceTint : AppColors.cardBg,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected ? AppColors.primary : AppColors.textMuted,
              size: 24.r,
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Choice pill (frequency) ─────────────────────────────────────────────────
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
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: selected
                ? AppColors.primary.withValues(alpha: enabled ? 255 : 80)
                : AppColors.cardBorder,
          ),
          color: selected
              ? AppColors.surfaceTint.withValues(alpha: enabled ? 255 : 80)
              : AppColors.cardBg,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: enabled
                  ? (selected ? AppColors.primary : AppColors.textPrimary)
                  : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

// ─── State ───────────────────────────────────────────────────────────────────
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
  bool _isSaving = false;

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
    FocusScope.of(context).unfocus();
    await _controller.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _goBack() async {
    if (_page <= 0) return;
    FocusScope.of(context).unfocus();
    await _controller.previousPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOutCubic,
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
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      await _saveProfileAndReminderSettings();
      widget.onFinished();
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _page > 0) {
          _goBack();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBg,
        body: AppBackground(
          child: SafeArea(
            child: Column(
              children: [
                SizedBox(height: 12.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _page > 0
                          ? GestureDetector(
                              onTap: _goBack,
                              child: Container(
                                width: 44.r,
                                height: 44.r,
                                decoration: BoxDecoration(
                                  color: AppColors.cardBg,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.cardBorder,
                                  ),
                                  boxShadow: AppColors.cardShadow,
                                ),
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  color: AppColors.textPrimary,
                                  size: 18.r,
                                ),
                              ),
                            )
                          : SizedBox(width: 44.r),
                      AnimatedOpacity(
                        opacity: _page > 0 ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: _DotsIndicator(
                          activeIndex: _page > 0 ? _page - 1 : 0,
                          count: 3,
                        ),
                      ),
                      SizedBox(width: 44.r),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Expanded(
                  child: PageView(
                    controller: _controller,
                    physics: const NeverScrollableScrollPhysics(),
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
                        onWeightUnitChanged: (v) =>
                            setState(() => _weightInKg = v),
                        onGenderChanged: (v) => setState(() => _gender = v),
                        onActivityChanged: (v) => setState(() => _activity = v),
                        onContinue: () async {
                          await _goNext();
                        },
                      ),
                      _WakeSleepPage(
                        wake: _wake,
                        sleep: _sleep,
                        onWakeChanged: (v) => setState(() => _wake = v),
                        onSleepChanged: (v) => setState(() => _sleep = v),
                        onContinue: () async {
                          await _goNext();
                        },
                      ),
                      _ReminderPrefsPage(
                        intervalMinutes: _intervalMinutes,
                        smartReminders: _smartReminders,
                        onIntervalChanged: (v) =>
                            setState(() => _intervalMinutes = v),
                        onSmartChanged: (v) =>
                            setState(() => _smartReminders = v),
                        onContinue: () async {
                          final notifications = context
                              .read<NotificationService>();
                          if (_smartReminders) {
                            await notifications.requestPermissions();
                          }
                          await _finish();
                        },
                        isSaving: _isSaving,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Welcome page ────────────────────────────────────────────────────────────
class _WelcomePage extends StatefulWidget {
  const _WelcomePage({required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  State<_WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<_WelcomePage>
    with TickerProviderStateMixin {
  late final AnimationController _heroCtrl;
  late final AnimationController _textCtrl;
  late final AnimationController _btnCtrl;

  late final Animation<double> _heroScale;
  late final Animation<double> _heroFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _titleFade;
  late final Animation<double> _tagFade;
  late final Animation<Offset> _descSlide;
  late final Animation<double> _descFade;
  late final Animation<Offset> _btnSlide;
  late final Animation<double> _btnFade;

  @override
  void initState() {
    super.initState();
    _heroCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _textCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _btnCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _heroScale = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _heroCtrl, curve: Curves.elasticOut));
    _heroFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _heroCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _textCtrl,
            curve: const Interval(0.0, 0.5, curve: Curves.easeOutCubic),
          ),
        );
    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textCtrl,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );

    _tagFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textCtrl,
        curve: const Interval(0.3, 0.7, curve: Curves.easeOut),
      ),
    );

    _descSlide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _textCtrl,
            curve: const Interval(0.5, 1.0, curve: Curves.easeOutCubic),
          ),
        );
    _descFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textCtrl,
        curve: const Interval(0.5, 0.9, curve: Curves.easeOut),
      ),
    );

    _btnSlide = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _btnCtrl, curve: Curves.easeOutCubic));
    _btnFade = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _btnCtrl, curve: Curves.easeOut));

    _heroCtrl.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _textCtrl.forward();
    });
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _btnCtrl.forward();
    });
  }

  @override
  void dispose() {
    _heroCtrl.dispose();
    _textCtrl.dispose();
    _btnCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _heroCtrl,
                    builder: (context, child) => Opacity(
                      opacity: _heroFade.value,
                      child: Transform.scale(
                        scale: _heroScale.value,
                        child: child,
                      ),
                    ),
                    child: SvgPicture.asset(
                      AppAssets.onboardingHero,
                      height: 260.h,
                      width: 260.w,
                      fit: BoxFit.contain,
                    ),
                  ),
                  SizedBox(height: 32.h),
                  SlideTransition(
                    position: _titleSlide,
                    child: FadeTransition(
                      opacity: _titleFade,
                      child: Text(
                        'Water Reminder',
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  FadeTransition(
                    opacity: _tagFade,
                    child: Text(
                      'Stay hydrated. Stay sharp.',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  SizedBox(height: 10.h),
                  SlideTransition(
                    position: _descSlide,
                    child: FadeTransition(
                      opacity: _descFade,
                      child: Text(
                        'Your smart water reminder,\nbuilt for your daily routine.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.textMuted,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: 24.h),
          SlideTransition(
            position: _btnSlide,
            child: FadeTransition(
              opacity: _btnFade,
              child: _PrimaryButton(
                label: 'Get Started',
                icon: Icons.arrow_forward_rounded,
                onPressed: widget.onGetStarted,
              ),
            ),
          ),
          SizedBox(height: 16.h),
        ],
      ),
    );
  }
}

// ─── Activity choice ─────────────────────────────────────────────────────────
enum ActivityChoice { sedentary, moderate, active }

// ─── Personal info page ──────────────────────────────────────────────────────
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
          const _StepBadge(step: 1, total: 3),
          SizedBox(height: 12.h),
          Text(
            "Let's find your flow",
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            "We'll calculate your ideal daily water intake based on your body and lifestyle.",
            style: TextStyle(
              fontSize: 15.sp,
              color: AppColors.textMuted,
              height: 1.4,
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
          _PrimaryButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: onContinue,
          ),
        ],
      ),
    );
  }
}

// ─── Name card ───────────────────────────────────────────────────────────────
class _NameCard extends StatelessWidget {
  const _NameCard({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return _LightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your name',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 10.h),
          TextField(
            controller: controller,
            textInputAction: TextInputAction.next,
            textCapitalization: TextCapitalization.words,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15.sp),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              hintText: 'e.g. Alex',
              hintStyle: TextStyle(color: AppColors.textHint),
              prefixIcon: Icon(
                Icons.person_outline,
                color: AppColors.primary,
                size: 20.r,
              ),
              filled: true,
              fillColor: AppColors.surfaceLight,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 14.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Goal card ───────────────────────────────────────────────────────────────
class _GoalCard extends StatefulWidget {
  const _GoalCard({required this.goalMl});

  final int goalMl;

  @override
  State<_GoalCard> createState() => _GoalCardState();
}

class _GoalCardState extends State<_GoalCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: 0.92,
      end: 1.08,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _LightCard(
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: AppColors.surfaceTint,
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              'HEALTHY CHOICE',
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
                letterSpacing: 0.8,
              ),
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            'Daily Goal',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                widget.goalMl.toString(),
                style: TextStyle(
                  fontSize: 42.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(width: 6.w),
              Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: Text(
                  'ml',
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: AppColors.primaryLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Text(
            'Based on your metrics',
            style: TextStyle(fontSize: 13.sp, color: AppColors.textMuted),
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            height: 50.h,
            decoration: BoxDecoration(
              color: AppColors.surfaceTint,
              borderRadius: BorderRadius.circular(18.r),
            ),
            child: ScaleTransition(
              scale: _pulse,
              child: Icon(
                Icons.water_drop_outlined,
                color: AppColors.primary,
                size: 28.r,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Weight card ─────────────────────────────────────────────────────────────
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
    return _LightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Your Weight',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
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
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(18.r),
              border: Border.all(color: AppColors.cardBorder),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () =>
                      onWeightWholeChanged((weightWhole - 1).clamp(20, 250)),
                  icon: Icon(Icons.remove, color: AppColors.primary),
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      weightWhole.toString(),
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Text(
                        weightInKg ? 'kg' : 'lbs',
                        style: TextStyle(
                          fontSize: 15.sp,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                IconButton(
                  onPressed: () =>
                      onWeightWholeChanged((weightWhole + 1).clamp(20, 250)),
                  icon: Icon(Icons.add, color: AppColors.primary),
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
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.cardBorder),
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceTint : Colors.transparent,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.primary : AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}

// ─── Gender card ─────────────────────────────────────────────────────────────
class _GenderCard extends StatelessWidget {
  const _GenderCard({required this.selected, required this.onChanged});

  final Gender? selected;
  final ValueChanged<Gender?> onChanged;

  @override
  Widget build(BuildContext context) {
    return _LightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gender (optional)',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 10.h),
          DropdownButtonFormField<Gender?>(
            initialValue: selected,
            isExpanded: true,
            dropdownColor: AppColors.cardBg,
            style: TextStyle(color: AppColors.textPrimary, fontSize: 15.sp),
            items: const [null, ...Gender.values]
                .map(
                  (g) => DropdownMenuItem<Gender?>(
                    value: g,
                    child: Text(g?.name ?? 'Prefer not to say'),
                  ),
                )
                .toList(),
            onChanged: onChanged,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.primary,
            ),
            decoration: InputDecoration(
              hintText: 'Prefer not to say',
              hintStyle: TextStyle(color: AppColors.textHint),
              prefixIcon: Icon(
                Icons.wc_outlined,
                color: AppColors.primary,
                size: 20.r,
              ),
              filled: true,
              fillColor: AppColors.surfaceLight,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 14.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(color: AppColors.cardBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16.r),
                borderSide: BorderSide(color: AppColors.primary, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Activity level card ─────────────────────────────────────────────────────
class _ActivityLevelCard extends StatelessWidget {
  const _ActivityLevelCard({required this.selected, required this.onChanged});

  final ActivityChoice selected;
  final ValueChanged<ActivityChoice> onChanged;

  @override
  Widget build(BuildContext context) {
    return _LightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Activity',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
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

// ─── Wake / Sleep page ───────────────────────────────────────────────────────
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
    return _ScrollablePage(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const _StepBadge(step: 2, total: 3),
          SizedBox(height: 12.h),
          Text(
            'Define your day.',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 10.h),
          Text(
            "We'll use your sleep schedule to time your\nhydration reminders perfectly.",
            style: TextStyle(
              fontSize: 15.sp,
              color: AppColors.textMuted,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 22.h),
          _DayTimeCard(
            icon: Icons.wb_sunny_outlined,
            iconBackground: AppColors.surfaceTint,
            title: 'I wake up at',
            time: wake,
            onChanged: onWakeChanged,
          ),
          SizedBox(height: 18.h),
          _DayTimeCard(
            icon: Icons.nights_stay_outlined,
            iconBackground: AppColors.surfaceLight,
            title: 'I go to bed at',
            time: sleep,
            onChanged: onSleepChanged,
          ),
          SizedBox(height: 48.h),
          _PrimaryButton(label: 'Set Schedule', onPressed: onContinue),
          SizedBox(height: 14.h),
          Text(
            'You can change these settings later.',
            style: TextStyle(fontSize: 13.sp, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: onContinue,
            child: Text(
              'SKIP FOR NOW',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Day time card ───────────────────────────────────────────────────────────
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
    final hour = widget.time.hourOfPeriod == 0 ? 12 : widget.time.hourOfPeriod;
    final hh = hour.toString().padLeft(2, '0');
    final mm = widget.time.minute.toString().padLeft(2, '0');
    final ap = widget.time.period == DayPeriod.am ? 'AM' : 'PM';

    return _LightCard(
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
                child: Icon(widget.icon, color: AppColors.primary),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                '$hh:$mm $ap',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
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
    Widget chip(String text) {
      return Container(
        width: 76.w,
        padding: EdgeInsets.symmetric(vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.cardBorder),
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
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
      style: TextStyle(
        fontSize: 22.sp,
        fontWeight: FontWeight.w900,
        color: AppColors.textMuted,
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

// ─── Reminder prefs page ─────────────────────────────────────────────────────
class _ReminderPrefsPage extends StatelessWidget {
  const _ReminderPrefsPage({
    required this.intervalMinutes,
    required this.smartReminders,
    required this.onIntervalChanged,
    required this.onSmartChanged,
    required this.onContinue,
    this.isSaving = false,
  });

  final int intervalMinutes;
  final bool smartReminders;
  final ValueChanged<int> onIntervalChanged;
  final ValueChanged<bool> onSmartChanged;
  final Future<void> Function() onContinue;
  final bool isSaving;

  @override
  Widget build(BuildContext context) {
    return _ScrollablePage(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 20.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _StepBadge(step: 3, total: 3),
          SizedBox(height: 12.h),
          Text(
            'Reminders your way',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            'Gentle nudges, not spam.',
            style: TextStyle(fontSize: 15.sp, color: AppColors.textMuted),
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
          _LightCard(
            padding: EdgeInsets.all(16.w),
            child: Row(
              children: [
                Container(
                  width: 36.r,
                  height: 36.r,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceTint,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: AppColors.primary,
                    size: 20.r,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'We\u2019ll send gentle reminders during your wake hours.',
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: AppColors.textMuted,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 24.h),
          _PrimaryButton(
            label: smartReminders ? 'Enable Reminders' : 'Finish',
            isLoading: isSaving,
            onPressed: isSaving ? null : onContinue,
          ),
        ],
      ),
    );
  }
}

// ─── Reminder toggle card ────────────────────────────────────────────────────
class _ReminderToggleCard extends StatelessWidget {
  const _ReminderToggleCard({required this.enabled, required this.onChanged});

  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return _LightCard(
      child: Row(
        children: [
          Container(
            width: 42.r,
            height: 42.r,
            decoration: BoxDecoration(
              color: AppColors.surfaceTint,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Icon(
              Icons.notifications_active_outlined,
              color: AppColors.primary,
              size: 22.r,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart reminders',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Recommended',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: enabled,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
            activeTrackColor: AppColors.surfaceTint,
            inactiveThumbColor: AppColors.textMuted,
            inactiveTrackColor: AppColors.cardBorder,
          ),
        ],
      ),
    );
  }
}

// ─── Frequency card ──────────────────────────────────────────────────────────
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
    return _LightCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Reminder frequency',
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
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
