import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/app_background.dart';
import 'reminders_controller.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final controller = context.watch<RemindersController>();
    final s = controller.settings;

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Reminders',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: 20.sp,
              color: const Color(0xFF0F1A24),
            ),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          leading: const BackButton(color: Color(0xFF0F1A24)),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: 16.w),
              child: TextButton(
                onPressed: s.enabled ? () => controller.reschedule() : null,
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFF2A365), // Orange tint
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 8.h,
                  ),
                ),
                child: Text(
                  'Test',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gentle Nudges Card
              Container(
                padding: EdgeInsets.all(20.w),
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
                child: Row(
                  children: [
                    Container(
                      width: 48.w,
                      height: 48.w,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE3F4F6),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.notifications_active,
                        color: theme.colorScheme.primary,
                        size: 24.r,
                      ),
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gentle Nudges',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0F1A24),
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Stay flowingly hydrated',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: const Color(0xFF7B96A8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: s.enabled,
                      onChanged: (v) =>
                          controller.update(s.copyWith(enabled: v)),
                      activeColor: theme.colorScheme.primary,
                      activeTrackColor: theme.colorScheme.primary.withOpacity(
                        0.2,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 32.h),

              _SectionHeader(title: 'FREQUENCY'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  _FreqOption(
                    label: '30m',
                    value: 30,
                    groupValue: s.intervalMinutes,
                    onChanged: (v) =>
                        controller.update(s.copyWith(intervalMinutes: v)),
                    enabled: s.enabled,
                  ),
                  SizedBox(width: 12.w),
                  _FreqOption(
                    label: '1h',
                    value: 60,
                    groupValue: s.intervalMinutes,
                    onChanged: (v) =>
                        controller.update(s.copyWith(intervalMinutes: v)),
                    enabled: s.enabled,
                  ),
                  SizedBox(width: 12.w),
                  _FreqOption(
                    label: '2h',
                    value: 120,
                    groupValue: s.intervalMinutes,
                    onChanged: (v) =>
                        controller.update(s.copyWith(intervalMinutes: v)),
                    enabled: s.enabled,
                  ),
                  SizedBox(width: 12.w),
                  _FreqOption(
                    label: '3h',
                    value: 180,
                    groupValue: s.intervalMinutes,
                    onChanged: (v) =>
                        controller.update(s.copyWith(intervalMinutes: v)),
                    enabled: s.enabled,
                  ),
                ],
              ),
              SizedBox(height: 32.h),

              _SectionHeader(title: 'DAILY WINDOW'),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Expanded(
                    child: _TimeCard(
                      label: 'WAKE UP',
                      icon: Icons.wb_sunny_rounded,
                      hour: s.startHour,
                      minute: s.startMinute,
                      enabled: s.enabled,
                      onTap: () async {
                        if (!s.enabled) return;
                        final t = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: s.startHour,
                            minute: s.startMinute,
                          ),
                        );
                        if (t != null) {
                          controller.update(
                            s.copyWith(
                              startHour: t.hour,
                              startMinute: t.minute,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: _TimeCard(
                      label: 'SLEEP',
                      icon: Icons.nightlight_round,
                      hour: s.endHour,
                      minute: s.endMinute,
                      enabled: s.enabled,
                      isDark: true, // Use simpler indicator or style?
                      onTap: () async {
                        if (!s.enabled) return;
                        final t = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(
                            hour: s.endHour,
                            minute: s.endMinute,
                          ),
                        );
                        if (t != null) {
                          controller.update(
                            s.copyWith(endHour: t.hour, endMinute: t.minute),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 32.h),

              _SectionHeader(title: 'SOUNDSCAPE'),
              SizedBox(height: 16.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(color: const Color(0xFFEFF5F6)),
                ),
                child: Column(
                  children: [
                    _SoundTile(
                      title: 'Forest Rain',
                      icon: Icons.water_drop,
                      selected: s.soundscape == 'Forest Rain',
                      enabled: s.enabled,
                      onTap: () {
                        controller.update(
                          s.copyWith(soundscape: 'Forest Rain'),
                        );
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                              'Soundscape set to Forest Rain',
                            ),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 64, endIndent: 24),
                    _SoundTile(
                      title: 'Ocean Ripple',
                      icon: Icons.waves,
                      selected: s.soundscape == 'Ocean Ripple',
                      enabled: s.enabled,
                      onTap: () {
                        controller.update(
                          s.copyWith(soundscape: 'Ocean Ripple'),
                        );
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                              'Soundscape set to Ocean Ripple',
                            ),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 64, endIndent: 24),
                    _SoundTile(
                      title: 'Zen Garden',
                      icon: Icons.spa,
                      selected: s.soundscape == 'Zen Garden',
                      enabled: s.enabled,
                      onTap: () {
                        controller.update(s.copyWith(soundscape: 'Zen Garden'));
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Soundscape set to Zen Garden'),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, indent: 64, endIndent: 24),
                    _SoundTile(
                      title: 'Morning Mist',
                      icon: Icons.cloud,
                      selected: s.soundscape == 'Morning Mist',
                      enabled: s.enabled,
                      onTap: () {
                        controller.update(
                          s.copyWith(soundscape: 'Morning Mist'),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text(
                              'Soundscape set to Morning Mist (Preview unavailable)',
                            ),
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 32.h),

              Container(
                padding: EdgeInsets.all(20.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24.r),
                  border: Border.all(color: const Color(0xFFEFF5F6)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Weekend Rest',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0F1A24),
                        ),
                      ),
                    ),
                    Switch(
                      value: s.weekendRest,
                      onChanged: s.enabled
                          ? (v) => controller.update(s.copyWith(weekendRest: v))
                          : null,
                      activeColor: theme.colorScheme.primary,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 50.h),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 12.sp,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: const Color(0xFF6A8699),
      ),
    );
  }
}

class _FreqOption extends StatelessWidget {
  const _FreqOption({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.enabled,
  });

  final String label;
  final int value;
  final int groupValue;
  final ValueChanged<int> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    final theme = Theme.of(context);

    return Expanded(
      child: GestureDetector(
        onTap: enabled ? () => onChanged(value) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 48.h,
          decoration: BoxDecoration(
            color: selected ? theme.colorScheme.primary : Colors.white,
            borderRadius: BorderRadius.circular(24.r),
            border: Border.all(
              color: selected ? Colors.transparent : const Color(0xFFEFF5F6),
            ),
            boxShadow: [
              if (selected && enabled)
                BoxShadow(
                  color: theme.colorScheme.primary.withOpacity(0.3),
                  offset: const Offset(0, 4),
                  blurRadius: 10,
                ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : const Color(0xFF0F1A24),
            ),
          ),
        ),
      ),
    );
  }
}

class _TimeCard extends StatelessWidget {
  const _TimeCard({
    required this.label,
    required this.icon,
    required this.hour,
    required this.minute,
    required this.enabled,
    required this.onTap,
    this.isDark = false,
  });

  final String label;
  final IconData icon;
  final int hour;
  final int minute;
  final bool enabled;
  final VoidCallback onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeStr = _fmtTime(hour, minute);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24.r),
      child: Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
          border: Border.all(color: const Color(0xFFEFF5F6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 16.r,
                  color: isDark
                      ? const Color(0xFF6A8699)
                      : theme.colorScheme.primary,
                ),
                SizedBox(width: 8.w),
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF6A8699),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Text(
              timeStr,
              style: theme.textTheme.headlineLarge?.copyWith(
                fontWeight: FontWeight.w800,
                fontSize: 28.sp,
                color: enabled
                    ? const Color(0xFF0F1A24)
                    : Colors.grey.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmtTime(int h, int m) {
    final hh = h.toString().padLeft(2, '0');
    final mm = m.toString().padLeft(2, '0');
    return '$hh:$mm';
  }
}

class _SoundTile extends StatelessWidget {
  const _SoundTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      onTap: enabled ? onTap : null,
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 4.h),
      leading: Icon(
        icon,
        color: selected ? theme.colorScheme.primary : const Color(0xFF9DB2CE),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: const Color(0xFF0F1A24),
          fontSize: 16.sp,
        ),
      ),
      trailing: selected
          ? Container(
              width: 24.w,
              height: 24.w,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.check, color: Colors.white, size: 16.r),
            )
          : Icon(
              Icons.play_circle_fill,
              color: const Color(0xFFCCD6DF),
              size: 24.r,
            ),
    );
  }
}
