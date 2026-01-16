import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../core/widgets/app_background.dart';

import 'profile_controller.dart';
import 'profile_models.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _name;
  late int _age;
  late double _weight;
  Gender? _gender;
  ActivityLevel? _activity;
  WeatherFeel? _weather;

  // Track this locally for dynamic updates
  int _projectedGoal = 0;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProfileController>().profile;
    _name = p.name;
    _age = p.age;
    _weight = p.weightKg;
    _gender = p.gender;
    _activity = p.activityLevel;
    _weather = p.weatherFeel;
    _updateProjectedGoal();
  }

  void _updateProjectedGoal() {
    final tempProfile = UserProfile(
      name: _name,
      age: _age,
      gender: _gender ?? Gender.other,
      weightKg: _weight,
      activityLevel: _activity ?? ActivityLevel.sedentary,
      weatherFeel: _weather ?? WeatherFeel.mild,
    );
    setState(() {
      _projectedGoal = calculateDailyGoalMl(tempProfile);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: Text(
            'My Profile',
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
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(24.w),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Avatar Section
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50.r,
                        backgroundColor: const Color(0xFFE89278),
                        // Mock image logic or random seed based on name
                        backgroundImage: NetworkImage(
                          'https://i.pravatar.cc/300?u=$_name',
                        ),
                        onBackgroundImageError: (_, __) {},
                        child: _name.isEmpty
                            ? Text(
                                '?',
                                style: TextStyle(
                                  fontSize: 40.sp,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: Icon(
                            Icons.edit,
                            color: Colors.white,
                            size: 16.r,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32.h),

                // Goal Card
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2EA1B8), Color(0xFF33B4CD)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24.r),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2EA1B8).withOpacity(0.3),
                        offset: const Offset(0, 10),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Icon(
                          Icons.local_fire_department_rounded,
                          color: Colors.white,
                          size: 32.r,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Daily Goal',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontWeight: FontWeight.w600,
                              fontSize: 14.sp,
                            ),
                          ),
                          Text(
                            '${_projectedGoal}ml',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 28.sp,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32.h),

                _SectionHeader(title: 'PERSONAL DETAILS'),
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: _cardDecoration(),
                  child: Column(
                    children: [
                      _TextInput(
                        label: 'Full Name',
                        initialValue: _name,
                        onSaved: (v) => _name = v!.trim(),
                        onChanged: (v) {
                          _name = v;
                          _updateProjectedGoal(); // Updates avatar seed basically
                        },
                        validator: (v) =>
                            (v?.trim().isEmpty ?? true) ? 'Required' : null,
                      ),
                      Divider(height: 32.h, color: const Color(0xFFEFF5F6)),
                      Row(
                        children: [
                          Expanded(
                            child: _TextInput(
                              label: 'Age',
                              initialValue: _age.toString(),
                              keyboardType: TextInputType.number,
                              onSaved: (v) => _age = int.parse(v!),
                              onChanged: (v) {
                                // Doesn't affect goal yet but good practice
                              },
                              validator: (v) {
                                final n = int.tryParse(v ?? '');
                                return (n == null || n < 1) ? 'Invalid' : null;
                              },
                            ),
                          ),
                          SizedBox(width: 24.w),
                          Expanded(
                            child: _TextInput(
                              label: 'Weight (kg)',
                              initialValue: _weight.toStringAsFixed(0),
                              keyboardType: TextInputType.number,
                              suffixText: 'kg',
                              onSaved: (v) => _weight = double.parse(v!),
                              onChanged: (v) {
                                final w = double.tryParse(v);
                                if (w != null) {
                                  _weight = w;
                                  _updateProjectedGoal();
                                }
                              },
                              validator: (v) {
                                final n = double.tryParse(v ?? '');
                                return (n == null || n < 10) ? 'Invalid' : null;
                              },
                            ),
                          ),
                        ],
                      ),
                      Divider(height: 32.h, color: const Color(0xFFEFF5F6)),
                      _DropdownInput<Gender>(
                        label: 'Gender',
                        value: _gender,
                        items: Gender.values,
                        labelBuilder: (g) => g.name.capitalize(),
                        onChanged: (v) {
                          setState(() => _gender = v);
                          _updateProjectedGoal();
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 32.h),

                _SectionHeader(title: 'LIFESTYLE'),
                SizedBox(height: 16.h),
                Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: _cardDecoration(),
                  child: Column(
                    children: [
                      _DropdownInput<ActivityLevel>(
                        label: 'Activity Level',
                        value: _activity,
                        items: ActivityLevel.values,
                        labelBuilder: (a) => a.name.capitalize(),
                        onChanged: (v) {
                          setState(() => _activity = v);
                          _updateProjectedGoal();
                        },
                      ),
                      Divider(height: 32.h, color: const Color(0xFFEFF5F6)),
                      _DropdownInput<WeatherFeel>(
                        label: 'Weather Condition',
                        value: _weather,
                        items: WeatherFeel.values,
                        labelBuilder: (w) => w.name.capitalize(),
                        onChanged: (v) {
                          setState(() => _weather = v);
                          _updateProjectedGoal();
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 40.h),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 18.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      elevation: 10,
                      shadowColor: theme.colorScheme.primary.withOpacity(0.4),
                    ),
                    child: Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 40.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    _formKey.currentState?.save();

    final profile = UserProfile(
      name: _name,
      age: _age,
      gender: _gender ?? Gender.other,
      weightKg: _weight,
      activityLevel: _activity ?? ActivityLevel.sedentary,
      weatherFeel: _weather ?? WeatherFeel.mild,
    );

    // Simulate loading/delay? No need for now.
    await context.read<ProfileController>().save(profile);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Profile updated successfully'),
          backgroundColor: Theme.of(context).colorScheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),
      );
      Navigator.of(context).pop();
    }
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

class _TextInput extends StatelessWidget {
  const _TextInput({
    required this.label,
    required this.initialValue,
    this.keyboardType = TextInputType.text,
    this.suffixText,
    required this.onSaved,
    required this.validator,
    this.onChanged,
  });

  final String label;
  final String initialValue;
  final TextInputType keyboardType;
  final String? suffixText;
  final FormFieldSetter<String> onSaved;
  final FormFieldValidator<String> validator;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF9DB2CE),
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          initialValue: initialValue,
          keyboardType: keyboardType,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F1A24),
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.zero,
            border: InputBorder.none,
            hintText: 'Enter $label',
            hintStyle: TextStyle(color: Colors.grey.withOpacity(0.5)),
            suffixText: suffixText,
            suffixStyle: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF9DB2CE),
            ),
          ),
          validator: validator,
          onSaved: onSaved,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _DropdownInput<T> extends StatelessWidget {
  const _DropdownInput({
    required this.label,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
  });

  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF9DB2CE),
          ),
        ),
        SizedBox(height: 8.h),
        DropdownButtonFormField<T>(
          value: value,
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(
                labelBuilder(item),
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF0F1A24),
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.zero,
            border: InputBorder.none,
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF2EA1B8),
          ),
        ),
      ],
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
