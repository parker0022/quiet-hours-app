import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/main.dart';
import 'package:quiet_hours/router/routes.dart';

class SessionCompleteScreen extends StatefulWidget {
  const SessionCompleteScreen({super.key});

  @override
  State<SessionCompleteScreen> createState() =>
      _SessionCompleteScreenState();
}

class _SessionCompleteScreenState
    extends State<SessionCompleteScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _confettiController;
  late List<_ConfettiParticle> _confettiParticles;
  int _streak = 0;
  String? _selectedMood;

  @override
  void initState() {
    super.initState();

    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _confettiParticles = _buildConfettiParticles();

    _loadStreak();

    // fire after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _playConfetti();
    });
  }

  void _playConfetti() {
    Future<void>.delayed(const Duration(milliseconds: 250), () {
      if (!mounted) return;

      _confettiController
        ..reset()
        ..forward();
    });
  }

  List<_ConfettiParticle> _buildConfettiParticles() {
    final random = Random();
    const colors = [
      Color(0xFF2E5BBA),
      Color(0xFF1A1A1A),
      Color(0xFF3A8A5C),
      Colors.orange,
      Colors.pink,
      Colors.yellow,
    ];

    return List.generate(120, (index) {
      return _ConfettiParticle(
        color: colors[index % colors.length],
        startX: 0.18 + random.nextDouble() * 0.64,
        startY: -0.08 - random.nextDouble() * 0.24,
        drift: -0.35 + random.nextDouble() * 0.7,
        fallSpeed: 0.85 + random.nextDouble() * 0.65,
        rotation: random.nextDouble() * pi * 2,
        spin: (-3 + random.nextDouble() * 6) * pi,
        width: 6 + random.nextDouble() * 8,
        height: 8 + random.nextDouble() * 12,
        delay: random.nextDouble() * 0.22,
      );
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _loadStreak() async {
    final sessions = await database.sessionsDao
        .watchAllSessionsDesc()
        .first;

    final completedDays = sessions
        .where((s) => s.status == 'complete')
        .map((s) {
          final date = DateTime.fromMillisecondsSinceEpoch(
            s.endedAt,
          );
          return DateTime(date.year, date.month, date.day);
        })
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    int streak = 0;
    DateTime cursor = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    if (!completedDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    while (completedDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    if (mounted) {
      setState(() {
        _streak = streak;
      });
    }
  }

  String _getStreakMessage() {
    switch (_streak) {
      case 1:
        return "You've started a streak.";
      case 7:
        return 'One whole week. Nice.';
      case 14:
        return 'Two weeks straight.';
      case 30:
        return 'A whole month. Real habit territory.';
      case 60:
        return "Sixty days. You're a different person now.";
      case 100:
        return '100 days. Take a screenshot.';
      default:
        return 'Streak: $_streak days.';
    }
  }

  Future<void> _onMoodSelected(String mood) async {
    setState(() {
      _selectedMood = mood;
    });

    final sessions = await database.sessionsDao
        .watchAllSessionsDesc()
        .first;

    if (sessions.isNotEmpty) {
      await database.sessionsDao.updateMood(
        sessions.first.id,
        mood,
      );
    }

    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) context.go(Routes.home);
  }

  void _onSkip() {
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) context.go(Routes.home);
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: Stack(
          children: [

            // main content
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                child: Column(
                  children: [

                    const Spacer(),

                    const Text(
                      'Done.',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      _getStreakMessage(),
                      style: const TextStyle(
                        fontSize: 17,
                        color: Color(0xFF555555),
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 32),

                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.local_fire_department,
                          color: Colors.orange,
                          size: 48,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$_streak',
                          style: const TextStyle(
                            fontSize: 80,
                            fontWeight: FontWeight.w200,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    const Text(
                      'How was that session?',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    // Three mood buttons
                    Row(
                      children: [

                        Expanded(
                          child: _MoodButton(
                            emoji: '😩',
                            label: 'Tough',
                            isSelected:
                                _selectedMood == 'tough',
                            onTap: () =>
                                _onMoodSelected('tough'),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _MoodButton(
                            emoji: '🙂',
                            label: 'Okay',
                            isSelected:
                                _selectedMood == 'okay',
                            onTap: () =>
                                _onMoodSelected('okay'),
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: _MoodButton(
                            emoji: '🔥',
                            label: 'Great',
                            isSelected:
                                _selectedMood == 'great',
                            onTap: () =>
                                _onMoodSelected('great'),
                          ),
                        ),

                      ],
                    ),

                    const SizedBox(height: 16),

                    TextButton(
                      onPressed: _onSkip,
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF888888),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                  ],
                ),
              ),
            ),

            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: _confettiController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _ConfettiPainter(
                        particles: _confettiParticles,
                        progress: _confettiController.value,
                      ),
                      child: const SizedBox.expand(),
                    );
                  },
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}

class _ConfettiParticle {
  final Color color;
  final double startX;
  final double startY;
  final double drift;
  final double fallSpeed;
  final double rotation;
  final double spin;
  final double width;
  final double height;
  final double delay;

  const _ConfettiParticle({
    required this.color,
    required this.startX,
    required this.startY,
    required this.drift,
    required this.fallSpeed,
    required this.rotation,
    required this.spin,
    required this.width,
    required this.height,
    required this.delay,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  const _ConfettiPainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final localProgress =
          ((progress - particle.delay) / (1 - particle.delay))
              .clamp(0.0, 1.0);

      if (localProgress <= 0 || localProgress >= 1) continue;

      final fall = Curves.easeIn.transform(localProgress);
      final sway = sin(localProgress * pi * 2 + particle.rotation);
      final x = size.width *
          (particle.startX + particle.drift * localProgress + sway * 0.04);
      final y = size.height *
          (particle.startY + particle.fallSpeed * fall);
      final opacity = (1 - localProgress).clamp(0.0, 1.0);

      final paint = Paint()
        ..color = particle.color.withOpacity(opacity);

      canvas
        ..save()
        ..translate(x, y)
        ..rotate(particle.rotation + particle.spin * localProgress);

      final rect = Rect.fromCenter(
        center: Offset.zero,
        width: particle.width,
        height: particle.height,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.particles != particles;
  }
}

class _MoodButton extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodButton({
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 80,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.textPrimary
              : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? AppColors.textPrimary
                : const Color(0xFFEAEAEA),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              emoji,
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isSelected
                    ? Colors.white
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
