import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/theme/app_text_styles.dart';
import 'package:quiet_hours/core/widgets/pill_selector.dart';
import 'package:quiet_hours/main.dart';
import 'package:quiet_hours/router/routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedDuration = 50;
  int currentStreak = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadStreak());
  }

  Future<void> _loadStreak() async {
    final sessions = await database.sessionsDao.watchAllSessionsDesc().first;

    final completedDays =
        sessions
            .where((s) => s.status == 'complete' && s.endedAt != null)
            .map((s) {
              final date = DateTime.fromMillisecondsSinceEpoch(s.endedAt!);
              return DateTime(date.year, date.month, date.day);
            })
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));

    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    var streak = 0;
    var cursor = today;

    if (!completedDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    while (completedDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    if (mounted) {
      setState(() {
        currentStreak = streak;
      });
    }
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.local_fire_department,
                        color: Colors.orange,
                        size: 20,
                      ),

                      const SizedBox(width: 4),
                      Text(
                        '$currentStreak',
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  IconButton(
                    onPressed: () {
                      context.push(Routes.settings);
                    },

                    icon: const Icon(
                      Icons.settings_outlined,
                      size: 24,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _getGreeting(),
                  style: AppTextStyles.h2,
                ),
              ),

              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  currentStreak > 0
                      ? "You're on a $currentStreak-day streak."
                      : "Let's start a break.",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textTeritary,
                  ),
                ),
              ),

              const Spacer(),

              GestureDetector(
                onTap: () {
                  context.push(
                    Routes.activeSession,
                    extra: selectedDuration,
                  );
                },
                
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: const BoxDecoration(
                    color: AppColors.bgDark,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),

                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Start',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                          fontSize: 22,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text(
                        '$selectedDuration',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 64,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const Text(
                        'min',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              PillSelector(
                options: const [25, 50, 90],
                selected: selectedDuration,
                onSelected: (value) {
                  setState(() {
                    selectedDuration = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {},
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Custom duration',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF888888),
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(
                      Icons.lock_outline,
                      size: 14,
                      color: Color(0xFF888888),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: Color(0xFF888888),
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _BottomNavItem(
                    icon: Icons.home_filled,
                    label: 'Focus',
                    isActive: false,
                    onTap: () {},
                  ),
                  _BottomNavItem(
                    icon: Icons.bar_chart,
                    label: 'Stats',
                    isActive: false,
                    onTap: () {
                      context.push(Routes.stats);
                    },
                  ),
                  _BottomNavItem(
                    icon: Icons.settings,
                    label: 'Settings',
                    isActive: false,
                    onTap: () {
                      context.push(Routes.settings);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 12,
        ),

        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? AppColors.textPrimary : const Color(0xFFAAAAAA),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                color: isActive
                    ? AppColors.textPrimary
                    : const Color(0xFFAAAAAA),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
