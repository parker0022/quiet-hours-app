import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/main.dart';
import 'package:quiet_hours/router/routes.dart';

class SessionCompleteScreen  extends StatefulWidget {
  const SessionCompleteScreen ({super.key});

  @override
  State<SessionCompleteScreen> createState() => _SessionCompleteScreenState();
}

class _SessionCompleteScreenState extends State<SessionCompleteScreen> {

  late ConfettiController _confettiController;

  int _streak = 0;

  String? _selectedMood;

  @override
  void initState() {
    super.initState();

    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );

    _confettiController.play();

    _loadStreak();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _confettiController.dispose();
    super.dispose();
  }

  Future <void> _loadStreak() async {
    final sessions = await database.sessionsDao
    .watchAllSessionsDesc()
    .first;

  final completedDays = sessions
  .where((s) => s.status == 'complete')
  .map((s) {
    final date = DateTime.fromMillisecondsSinceEpoch(s.endedAt,
    );
    return DateTime(date.year, date.month, date.day);
  })
  .toSet()
  .toList()
  ..sort((a,b) => b.compareTo(a));

  int streak = 0;
  DateTime cursor = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );

  if(!completedDays.contains(cursor)) {
    cursor = cursor.subtract(const Duration(days: 1));
  }

  while (completedDays.contains(cursor)) {
    streak++;
    cursor = cursor.subtract(const Duration(days: 1));
  }

  if(mounted) {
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
      return "One whole week. Nice.";

      case 14:
      return 'Two weeks straight.';

      case 30:
      return "A whole month. Real habit territory.";

      case 60:
      return "Sixty days. You're a different person now.";

      case 100:
      return "100 days. Take a screenshot.";

      default:
      if(_streak >= 2 && _streak < 7) {
        return 'Streak: $_streak days.';
      }
      return 'Streak: $_streak days.';

    }
  }


  Future<void> _onMoodSelected(String mood) async {
    setState(() {
      _selectedMood = mood;
    });
    
    await Future.delayed(const Duration(milliseconds: 300));
    if(mounted) context.go(Routes.home);
  }

  void _onSkip() {
    context.go(Routes.home);
  }



  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if(!didPop) context.go(Routes.home);

      },

      child: Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [

          Align(
            alignment: AlignmentGeometry.topCenter,
            child: ConfettiWidget(confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            numberOfParticles: 30,
            gravity: 0.3,
            colors: const [
              Color(0xFF2EBBAA),
              Color(0xFF1A1A1A),
              Color(0xFF3A8A5C),
              Colors.orange,
            ],
            ),
          ),
          
          SafeArea(child: Padding(
            padding: const EdgeInsetsGeometry.symmetric(horizontal: 24,
            ),
            
            child: Column(
              children: [
                const Spacer(),

                Text('Done.', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700,
                ),
                ),

                const SizedBox(height: 12),

                Text(_getStreakMessage(),
                style: const TextStyle(

                  fontSize: 17,
                  color: Color(0xFF555555),

                ),

                textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    const Icon(Icons.local_fire_department,
                    color: Colors.orange,
                    size: 48,

                    ),
                    
                    const SizedBox(width: 8),

                    Text('$_streak',
                    style: const TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.w200,
                      color: AppColors.textPrimary,

                    ),
                    ),
                  ],
                ),

                const Spacer(),


                const Text('How was that session?',
                style: TextStyle(
                  fontSize: 15,
                  color: AppColors.textPrimary,
                ),

                textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),


                Row(
                  children: [

                    Expanded(child: _MoodButton(
                       emoji: '😩',
                            label: 'Tough',
                            isSelected:
                                _selectedMood == 'tough',
                            onTap: () =>
                                _onMoodSelected('tough'),
                    ),
                    ),


                    const SizedBox(width: 12),

                    Expanded(child: _MoodButton(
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

                TextButton(onPressed: _onSkip, 
                child: const Text('Skip',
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
            

        ],
      ),
    ),
    );
    
  }
}


class _MoodButton extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;


  const _MoodButton ({
    required this.emoji,
    required this.label,
    required this.onTap,
    required this.isSelected,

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

          Text(emoji,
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