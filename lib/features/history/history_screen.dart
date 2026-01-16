import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../core/storage/prefs_store.dart';
import '../../core/utils/date_utils.dart';
import '../../core/widgets/app_background.dart';
import '../hydration/hydration_controller.dart';
import '../hydration/hydration_models.dart';
import '../profile/profile_controller.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hydration = context.watch<HydrationController>();
    final profile = context.watch<ProfileController>();
    final store = context.watch<PrefsStore>();

    final dailyGoal = profile.dailyGoalMl;
    final entries = hydration.state.entries.reversed.toList();
    final remaining = (dailyGoal - hydration.state.consumedMl).clamp(
      0,
      dailyGoal,
    );

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: Color(0xFF0F1A24),
            ),
            onPressed: () {
              // If pushed from somewhere, enable pop.
              // If in IndexedStack (main tabs), this might not be needed, but good to have.
            },
          ),
          title: Text(
            'Hydration History',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F1A24),
              fontSize: 20.sp,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 100.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _WeeklyProgressCard(
                history: store.getHistory(),
                todayAmount: hydration.state.consumedMl,
                dailyGoal: dailyGoal,
              ),
              SizedBox(height: 24.h),
              _StatsRow(history: store.getHistory(), dailyGoal: dailyGoal),
              SizedBox(height: 32.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Entries',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F1A24),
                      fontSize: 20.sp,
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text(
                      'View All',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.sp,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              _RecentEntriesList(entries: entries),
              SizedBox(height: 24.h),
              _StayHydratedCTA(remaining: remaining),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeklyProgressCard extends StatelessWidget {
  const _WeeklyProgressCard({
    required this.history,
    required this.todayAmount,
    required this.dailyGoal,
  });

  final Map<String, int> history;
  final int todayAmount;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Calculate last 7 days
    final now = DateTime.now();
    final weekDays = List.generate(7, (index) {
      final date = now.subtract(Duration(days: 6 - index));
      final dateStr = ymd(date);
      final isToday = index == 6;
      final amount = isToday ? todayAmount : (history[dateStr] ?? 0);
      return _ChartData(
        label: _weekdayLetter(date.weekday),
        amount: amount,
        isToday: isToday,
      );
    });

    final avg = weekDays.map((e) => e.amount).reduce((a, b) => a + b) ~/ 7;
    final avgL = (avg / 1000).toStringAsFixed(1);

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: const Color(0xFFEFF5F6)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2EA1B8).withOpacity(0.05),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Progress',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF7B96A8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  RichText(
                    text: TextSpan(
                      text: '${avgL}L ',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F1A24),
                        fontSize: 28.sp,
                      ),
                      children: [
                        TextSpan(
                          text: 'avg',
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: const Color(0xFF7B96A8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F4F6),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.trending_up,
                      size: 16.r,
                      color: theme.colorScheme.primary,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      '+12%',
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 32.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: weekDays.map((d) {
              final pct = dailyGoal > 0
                  ? (d.amount / dailyGoal).clamp(0.0, 1.0)
                  : 0.0;
              return _Bar(
                label: d.label,
                percent: pct,
                isActive: d.isToday,
                isGoalMet: d.amount >= dailyGoal,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  String _weekdayLetter(int weekday) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return letters[weekday - 1];
  }
}

class _ChartData {
  _ChartData({
    required this.label,
    required this.amount,
    required this.isToday,
  });
  final String label;
  final int amount;
  final bool isToday;
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.percent,
    required this.isActive,
    required this.isGoalMet,
  });

  final String label;
  final double percent;
  final bool isActive;
  final bool isGoalMet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final height = 100.h;

    // Colors
    final activeColor = theme.colorScheme.primary; // Blue/Teal
    final inactiveColor = const Color(
      0xFFA1D2DB,
    ).withOpacity(0.5); // Lighter blue

    return Column(
      children: [
        SizedBox(
          height: height,
          width: 32.w,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // Track
              Container(
                height: height,
                width: 32.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F9FA),
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
              // Bar
              FractionallySizedBox(
                heightFactor: percent == 0
                    ? 0.05
                    : percent, // Min height mainly
                child: Container(
                  width: 32.w,
                  decoration: BoxDecoration(
                    color: isActive ? activeColor : inactiveColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: isGoalMet && isActive
                      ? Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: Icon(
                              Icons.star_rounded,
                              color: Colors.white,
                              size: 12.r,
                            ),
                          ),
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: isActive
                ? theme.colorScheme.primary
                : const Color(0xFF9DB2CE),
            fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.history, required this.dailyGoal});

  final Map<String, int> history;
  final int dailyGoal;

  @override
  Widget build(BuildContext context) {
    // Mock calculations or simplistic ones
    final metCount = history.values.where((v) => v >= dailyGoal).length;
    final totalDays = history.isNotEmpty ? history.length : 1;
    final rate = (metCount / totalDays * 100).round();

    final goalL = (dailyGoal / 1000).toStringAsFixed(1);

    return Row(
      children: [
        Expanded(
          child: _SmallStatCard(
            title: 'Success Rate',
            value: '$rate%',
            subValue: '+5.2%',
            subColor: const Color(0xFF22C55E), // Green
            isPositive: true,
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: _SmallStatCard(
            title: 'Daily Goal',
            value: '${goalL}L',
            subValue: 'Optimal',
            subColor: const Color(0xFF2EA1B8), // Blue
            isPositive: false, // Use specific styling
          ),
        ),
      ],
    );
  }
}

class _SmallStatCard extends StatelessWidget {
  const _SmallStatCard({
    required this.title,
    required this.value,
    required this.subValue,
    required this.subColor,
    required this.isPositive,
  });

  final String title;
  final String value;
  final String subValue;
  final Color subColor;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(color: const Color(0xFFEFF5F6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: const Color(0xFF7B96A8),
              fontWeight: FontWeight.w600,
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              color: const Color(0xFF0F1A24),
              fontWeight: FontWeight.w800,
              fontSize: 26.sp,
            ),
          ),
          SizedBox(height: 4.h),
          Row(
            children: [
              Container(
                width: 8.r,
                height: 8.r,
                decoration: BoxDecoration(
                  color: subColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 6.w),
              Text(
                subValue,
                style: TextStyle(
                  color: subColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.sp,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentEntriesList extends StatelessWidget {
  const _RecentEntriesList({required this.entries});

  final List<HydrationEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Container(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        alignment: Alignment.center,
        child: const Text('No entries today yet.'),
      );
    }

    return Column(children: entries.map((e) => _EntryTile(entry: e)).toList());
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final HydrationEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeStr = _formatTime(entry.timestamp);

    // Styling based on amount/type logic if needed
    // Icons based on type? For now simpler logic
    IconData icon = Icons.water_drop;
    if (entry.title.toLowerCase().contains('coffee')) icon = Icons.coffee;
    if (entry.title.toLowerCase().contains('tea'))
      icon = Icons.emoji_food_beverage;

    return InkWell(
      onLongPress: () {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Entry?'),
            content: Text(
              'Remove ${entry.amountMl}ml ${entry.title.toLowerCase()} from your log?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () {
                  context.read<HydrationController>().removeEntry(entry);
                  Navigator.pop(ctx);
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: const Color(0xFFEFF5F6)),
        ),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FA),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Icon(icon, color: theme.colorScheme.primary, size: 22.r),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${entry.amountMl}ml',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0F1A24),
                    ),
                  ),
                  Text(
                    '${entry.title} • ${entry.subtitle}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF7B96A8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  timeStr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF9DB2CE),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (entry.subtitle.contains('Morning')) ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEAD1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      'Morning Boost',
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFE89235),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final m = dt.minute.toString().padLeft(2, '0');
    final ap = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ap';
  }
}

class _StayHydratedCTA extends StatelessWidget {
  const _StayHydratedCTA({required this.remaining});

  final int remaining;

  @override
  Widget build(BuildContext context) {
    if (remaining <= 0) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const LinearGradient(
          colors: [Color(0xFF2EA1B8), Color(0xFF33B4CD)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2EA1B8).withOpacity(0.3),
            offset: const Offset(0, 10),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stay Hydrated!',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            "You're only ${remaining}ml away from\nreaching today's goal.",
            style: const TextStyle(color: Colors.white, height: 1.4),
          ),
          SizedBox(height: 20.h),
          ElevatedButton(
            onPressed: () {
              context.read<HydrationController>().addWater(
                250,
                title: 'Glass',
                subtitle: 'Quick Add',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFF2EA1B8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            ),
            child: const Text(
              'Add Water +',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
