import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/storage/prefs_store.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_background.dart';
import '../profile/profile_controller.dart';
import 'hydration_controller.dart';
import '../../core/navigation/app_transitions.dart';
import '../reminders/reminders_screen.dart';
import '../reminders/reminders_controller.dart';

class HydrationScreen extends StatelessWidget {
  const HydrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final hydration = context.watch<HydrationController>();
    final profile = context.watch<ProfileController>();
    final reminders = context.watch<RemindersController>();
    final store = context.watch<PrefsStore>();

    final theme = Theme.of(context);

    final goal = profile.dailyGoalMl;
    final consumed = hydration.state.consumedMl;
    final progress = goal == 0 ? 0.0 : (consumed / goal).clamp(0.0, 1.0);
    final percent = (progress * 100).round();

    final today = ymd(DateTime.now());
    final todayMet = goal > 0 && consumed >= goal;
    final metDays = store.getGoalMetDays();

    if (todayMet && !metDays.contains(today)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<PrefsStore>().addGoalMetDay(today);
      });
    }

    final streak = _computeStreak(metDays, today, todayMet);

    final now = DateTime.now();
    final weekday = _weekdayName(now.weekday);
    final month = _monthName(now.month);
    final dateLine = '$weekday, $month ${now.day}';

    final name = profile.profile.name;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 100.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Header(
                  dateLine: dateLine,
                  greeting: 'Stay hydrated, $name',
                  onBell: () => Navigator.of(
                    context,
                  ).push(AppPageRoute(child: const RemindersScreen())),
                ),
                SizedBox(height: 32.h),
                Center(
                  child: _ProgressRing(
                    consumedMl: consumed,
                    goalMl: goal,
                    percent: percent,
                    progress: progress,
                  ),
                ),
                SizedBox(height: 40.h),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'STREAK',
                        value: '$streak Days',
                        subtitle: 'Keep it up!',
                        icon: Icons.bolt,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: _StatCard(
                        label: 'REMINDER',
                        value: reminders.settings.enabled
                            ? '${reminders.settings.intervalMinutes} min'
                            : 'Off',
                        subtitle: 'Until next sip',
                        icon: Icons.schedule,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20.h),
                _TipCard(
                  title: 'Daily Health Tip',
                  body: 'Water boosts focus by 14%.',
                ),
                SizedBox(height: 32.h),
                Text(
                  'Quick Add',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1F24),
                  ),
                ),
                SizedBox(height: 16.h),
                Row(
                  children: [
                    Expanded(
                      child: _QuickAddTile(
                        title: '250ml',
                        subtitle: 'Small Cup',
                        icon: Icons.local_cafe_outlined, // More outlined style
                        filled: false,
                        onTap: () {
                          context.read<HydrationController>().addWater(
                            250,
                            title: 'Glass',
                            subtitle: _getTimeSuffix(),
                          );
                          _showUndoSnackBar(context, 250);
                        },
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: _QuickAddTile(
                        title: '500ml',
                        subtitle: 'Standard',
                        icon: Icons.water_drop_outlined,
                        filled: false,
                        onTap: () {
                          context.read<HydrationController>().addWater(
                            500,
                            title: 'Standard Bottle',
                            subtitle: _getTimeSuffix(),
                          );
                          _showUndoSnackBar(context, 500);
                        },
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: _QuickAddTile(
                        title: 'Custom',
                        subtitle: 'Any Amount',
                        icon: Icons.add,
                        filled: true,
                        onTap: () async {
                          final ml = await _showCustomDialog(context);
                          if (ml != null && context.mounted) {
                            await context.read<HydrationController>().addWater(
                              ml,
                              title: 'Custom Amount',
                              subtitle: _getTimeSuffix(),
                            );
                            if (context.mounted) _showUndoSnackBar(context, ml);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.dateLine,
    required this.greeting,
    required this.onBell,
  });

  final String dateLine;
  final String greeting;
  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        CircleAvatar(
          radius: 24.r,
          backgroundColor: const Color(0xFFE89278),
          backgroundImage: const NetworkImage(
            'https://i.pravatar.cc/150?img=68',
          ),
          onBackgroundImageError: (_, __) {},
          child: null,
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateLine,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Color(0xFF6A8699),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                greeting,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 20.sp,
                  color: Color(0xFF0F1A24),
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 48.w,
          height: 48.w,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onBell,
              customBorder: CircleBorder(),
              child: Icon(
                Icons.notifications_none_rounded,
                color: theme.colorScheme.primary,
                size: 24.r,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({
    required this.consumedMl,
    required this.goalMl,
    required this.percent,
    required this.progress,
  });

  final int consumedMl;
  final int goalMl;
  final int percent;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ringSize = 280.w;

    return Container(
      width: ringSize,
      height: ringSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.12),
            blurRadius: 30,
            offset: Offset(0, 15),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Ring
          SizedBox(
            width: ringSize * 0.85,
            height: ringSize * 0.85,
            child: CircularProgressIndicator(
              value: 1.0,
              strokeWidth: 20.w,
              color: Color(0xFFE8F6F8), // Very light teal track
            ),
          ),

          // Progress Ring
          SizedBox(
            width: ringSize * 0.85,
            height: ringSize * 0.85,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 20.w,
              strokeCap: StrokeCap.round,
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.colorScheme.primary,
              ),
            ),
          ),

          // Content
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.water_drop_rounded,
                color: theme.colorScheme.primary,
                size: 32.r,
              ),
              SizedBox(height: 8.h),
              Text(
                _fmtNumber(consumedMl),
                style: theme.textTheme.displayMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F1A24),
                  fontSize: 42.sp,
                  height: 1.0,
                ),
              ),
              Text(
                'of ${_fmtNumber(goalMl)} ml',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Color(0xFF8FAABB),
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Color(0xFFE3F4F6),
                  borderRadius: BorderRadius.circular(24.r),
                ),
                child: Text(
                  '$percent% Done',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: Color(0xFFEFF5F6)),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF2EA1B8).withOpacity(0.05),
            offset: Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18.r, color: theme.colorScheme.primary),
              SizedBox(width: 8.w),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 1.0,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF7B96A8),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 24.sp,
              color: Color(0xFF0F1A24),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Color(0xFF7B96A8),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Color(0xFFEFF7F8), // Very light teal tint
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: Color(0xFFA1D2DB).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 48.w,
            height: 48.w,
            decoration: BoxDecoration(
              color: Color(0xFFB9E2E9), // Light blue circle
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.lightbulb, color: Color(0xFF0F7F95), size: 24.r),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 16.sp,
                    color: Color(0xFF0F1A24),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Color(0xFF5A7B8C),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Color(0xFFA1D2DB)),
        ],
      ),
    );
  }
}

class _QuickAddTile extends StatelessWidget {
  const _QuickAddTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bg = filled ? theme.colorScheme.primary : Colors.white;
    final fg = filled ? Colors.white : theme.colorScheme.onSurface;
    final muted = filled ? Colors.white.withOpacity(0.8) : Color(0xFF7B96A8);

    final borderColor = filled ? Colors.transparent : Color(0xFFEFF5F6);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        constraints: BoxConstraints(minHeight: 140.h),
        padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 12.w),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: borderColor, width: 2),
          boxShadow: [
            if (!filled)
              BoxShadow(
                color: Color(0xFF2EA1B8).withOpacity(0.05),
                offset: Offset(0, 4),
                blurRadius: 12,
              )
            else
              BoxShadow(
                color: theme.colorScheme.primary.withOpacity(0.3),
                offset: Offset(0, 8),
                blurRadius: 16,
              ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56.w,
              height: 56.w,
              decoration: BoxDecoration(
                color: filled
                    ? Colors.white.withOpacity(0.2)
                    : Color(0xFFE3F4F6),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: fg, size: 28.r),
            ),
            SizedBox(height: 16.h),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: fg,
                fontSize: 18.sp,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: muted,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

String _fmtNumber(int n) {
  final raw = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < raw.length; i++) {
    final revIndex = raw.length - i;
    buf.write(raw[i]);
    if (revIndex > 1 && revIndex % 3 == 1) {
      buf.write(',');
    }
  }
  return buf.toString();
}

String _weekdayName(int weekday) {
  switch (weekday) {
    case DateTime.monday:
      return 'Monday';
    case DateTime.tuesday:
      return 'Tuesday';
    case DateTime.wednesday:
      return 'Wednesday';
    case DateTime.thursday:
      return 'Thursday';
    case DateTime.friday:
      return 'Friday';
    case DateTime.saturday:
      return 'Saturday';
    case DateTime.sunday:
      return 'Sunday';
    default:
      return '';
  }
}

String _monthName(int month) {
  switch (month) {
    case 1:
      return 'Jan';
    case 2:
      return 'Feb';
    case 3:
      return 'Mar';
    case 4:
      return 'Apr';
    case 5:
      return 'May';
    case 6:
      return 'Jun';
    case 7:
      return 'Jul';
    case 8:
      return 'Aug';
    case 9:
      return 'Sep';
    case 10:
      return 'Oct';
    case 11:
      return 'Nov';
    case 12:
      return 'Dec';
    default:
      return '';
  }
}

int _computeStreak(List<String> metDays, String todayYmd, bool todayMet) {
  final set = metDays.toSet();
  var streak = 0;

  DateTime cursor = DateTime.parse(todayYmd);

  while (true) {
    final key = ymd(cursor);
    final met = (key == todayYmd && todayMet) || set.contains(key);
    if (!met) break;

    streak += 1;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  return streak;
}

Future<int?> _showCustomDialog(BuildContext context) async {
  final controller = TextEditingController();

  final result = await showDialog<int>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text('Custom amount (ml)'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'e.g. 300'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final ml = int.tryParse(controller.text.trim());
              if (ml == null || ml <= 0) return;
              Navigator.of(context).pop(ml);
            },
            child: const Text('Add'),
          ),
        ],
      );
    },
  );

  controller.dispose();
  return result;
}

String _getTimeSuffix() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Morning Hydration';
  if (h < 17) return 'Afternoon Break';
  return 'Evening Hydration';
}

void _showUndoSnackBar(BuildContext context, int amount) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Added $amount ml'),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      action: SnackBarAction(
        label: 'UNDO',
        textColor: Theme.of(context).colorScheme.primary,
        onPressed: () {
          // Removes the *last* entry added.
          // Since we don't have the exact entry object here easily without return,
          // we can rely on removing the *latest* matching entry from controller or
          // just remove the latest entry generally if we trust the seq.
          // For safety, let's ask controller to remove latest.
          context.read<HydrationController>().removeLatest();
        },
      ),
    ),
  );
}
