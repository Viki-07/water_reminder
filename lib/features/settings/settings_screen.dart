import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/widgets/app_background.dart';
import '../../core/navigation/app_transitions.dart';
import '../../core/constants/app_colors.dart';
import '../profile/profile_screen.dart';
import '../profile/profile_controller.dart';
import '../hydration/hydration_controller.dart';
import '../reminders/reminders_screen.dart';
import '../onboarding/onboarding_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'Settings',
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
              _SettingsTile(
                title: 'My Profile',
                subtitle: 'Manage your personal goals',
                icon: Icons.person_outline_rounded,
                iconColor: const Color(0xFFE89278), // Peach/Orange
                onTap: () {
                  Navigator.of(
                    context,
                  ).push(AppPageRoute(child: const ProfileScreen()));
                },
              ),
              SizedBox(height: 16.h),
              _SettingsTile(
                title: 'Reminders',
                subtitle: 'Schedule your hydration alerts',
                icon: Icons.notifications_outlined,
                iconColor: const Color(0xFF2EA1B8), // Teal
                onTap: () {
                  Navigator.of(
                    context,
                  ).push(AppPageRoute(child: const RemindersScreen()));
                },
              ),
              SizedBox(height: 16.h),
              _SettingsTile(
                title: 'About',
                subtitle: 'Version 1.0.0',
                icon: Icons.info_outline_rounded,
                iconColor: const Color(0xFF9DB2CE),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: 'Water Reminder',
                    applicationVersion: '1.0.0',
                    children: [const Text('Stay hydrated and healthy!')],
                  );
                },
              ),
              SizedBox(height: 16.h),
              _SettingsTile(
                title: 'Logout',
                subtitle: 'Sign out and reset your data',
                icon: Icons.logout_rounded,
                iconColor: AppColors.error,
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (dContext) => AlertDialog(
                      title: Text(
                        'Logout',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      content: Text(
                        'Are you sure you want to completely log out and reset all your data?',
                        style: TextStyle(fontSize: 16.sp),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(dContext).pop(),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            context.read<OnboardingCubit>().logout();
                            context.read<ProfileController>().load();
                            context.read<HydrationController>().loadToday();
                            Navigator.of(dContext).pop();
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                          ),
                          child: const Text('Logout'),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24.r),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F1A24),
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF7B96A8),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: const Color(0xFFCCD6DF),
              size: 24.r,
            ),
          ],
        ),
      ),
    );
  }
}
