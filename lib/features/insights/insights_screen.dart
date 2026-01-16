import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/app_background.dart';
import 'insights_controller.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  @override
  void initState() {
    super.initState();
    // Load fresh data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InsightsController>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<InsightsController>();

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Insights',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 20.sp,
              color: const Color(0xFF0F1A24),
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            children: [
              // Score Section
              _HydrationScoreCard(score: controller.hydrationScore),
              SizedBox(height: 24.h),

              // Key Stats
              Row(
                children: [
                  Expanded(
                    child: _MiniStat(
                      label: 'Streak',
                      value: '${controller.currentStreak}',
                      unit: 'days',
                      icon: Icons.local_fire_department_rounded,
                      color: const Color(0xFFF2A365),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _MiniStat(
                      label: 'Average',
                      value: '${controller.avgIntake}',
                      unit: 'ml',
                      icon: Icons.water_drop_rounded,
                      color: const Color(0xFF2EA1B8),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: _MiniStat(
                      label: 'Success',
                      value: '${controller.completionRate}',
                      unit: '%',
                      icon: Icons.check_circle_rounded,
                      color: const Color(0xFF5CD85A), // Green
                    ),
                  ),
                ],
              ),
              SizedBox(height: 32.h),

              // Trend Chart
              _SectionHeader(title: 'LAST 7 DAYS'),
              SizedBox(height: 16.h),
              Container(
                height: 200.h,
                padding: EdgeInsets.all(20.w),
                decoration: _cardDecoration(),
                child: _TrendChart(data: controller.trendData),
              ),
              SizedBox(height: 32.h),

              // Calendar
              _SectionHeader(title: 'MONTHLY CONSISTENCY'),
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.all(20.w),
                decoration: _cardDecoration(),
                child: _MonthlyCalendar(history: controller.history),
              ),
              SizedBox(height: 40.h),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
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
    );
  }
}

class _HydrationScoreCard extends StatelessWidget {
  const _HydrationScoreCard({required this.score});
  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1A24),
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hydration Score',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  _getMsg(score),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 80.w,
                height: 80.w,
                child: CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 8.w,
                  backgroundColor: Colors.white.withOpacity(0.1),
                  color: const Color(0xFF2EA1B8),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Text(
                '$score',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24.sp,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getMsg(int s) {
    if (s >= 90) return 'Excellent!\nYou are a hydration master.';
    if (s >= 70) return 'Great job!\nKeep up the consistency.';
    if (s >= 50) return 'Good start.\nAim for longer streaks.';
    return 'Room to grow.\nFocus on your daily goal.';
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFEFF5F6)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24.r),
          SizedBox(height: 12.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F1A24),
            ),
          ),
          Text(
            unit,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF9DB2CE),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF9DB2CE),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: const Color(0xFF6A8699),
        ),
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.data});
  final List<int> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty || data.every((v) => v == 0)) {
      return Center(
        child: Text('No data yet', style: TextStyle(color: Colors.grey[400])),
      );
    }
    return CustomPaint(
      painter: _ChartPainter(
        data: data,
        lineColor: const Color(0xFF2EA1B8),
        fillColor: const Color(0xFF2EA1B8).withOpacity(0.1),
      ),
      child: Container(),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.data,
    required this.lineColor,
    required this.fillColor,
  });

  final List<int> data;
  final Color lineColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final count = data.length;
    final maxVal = (data.reduce((a, b) => a > b ? a : b) * 1.2).clamp(
      2000,
      10000,
    );

    final path = Path();
    final stepX = w / (count - 1);

    for (int i = 0; i < count; i++) {
      final val = data[i];
      final x = i * stepX;
      // Invert Y (0 at bottom)
      final y = h - ((val / maxVal) * h);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        // Curve it slightly?
        // simple line for now
        path.lineTo(x, y);
      }

      // Draw dot
      canvas.drawCircle(Offset(x, y), 3, Paint()..color = lineColor);
    }

    // Draw Line
    canvas.drawPath(
      path,
      Paint()
        ..color = lineColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );

    // Fill
    path.lineTo(w, h);
    path.lineTo(0, h);
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color = fillColor
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _MonthlyCalendar extends StatelessWidget {
  const _MonthlyCalendar({required this.history});
  final Map<String, int> history;

  @override
  Widget build(BuildContext context) {
    // Generate simple grid for last 30 days
    // Or just current month days.
    // Let's do last 28 days for a clean 4-week grid.
    final now = DateTime.now();
    final days = <DateTime>[];
    for (int i = 27; i >= 0; i--) {
      days.add(now.subtract(Duration(days: i)));
    }

    return LayoutBuilder(
      builder: (ctx, constraints) {
        final w = (constraints.maxWidth - (6 * 8)) / 7; // 7 cols, 8 px gap
        return Wrap(
          spacing: 8,
          runSpacing: 12,
          children: days.map((d) {
            final k =
                "${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
            final val = history[k] ?? 0;
            // Determine color strength based on val (assuming 2000 is goal)
            final opacity = (val / 3000).clamp(0.1, 1.0);
            final highlight = val >= 100; // at least some water

            return Column(
              children: [
                Container(
                  width: w,
                  height: w * 0.8,
                  decoration: BoxDecoration(
                    color: highlight
                        ? const Color(0xFF2EA1B8).withOpacity(opacity)
                        : const Color(0xFFF0F4F6),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${d.day}',
                  style: TextStyle(fontSize: 10.sp, color: Colors.grey),
                ),
              ],
            );
          }).toList(),
        );
      },
    );
  }
}
