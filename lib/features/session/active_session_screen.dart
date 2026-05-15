import 'dart:async';
import 'package:drift/drift.dart' as drift;
import 'package:drift/drift.dart' as drift show Value;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:quiet_hours/data/blocker/blocker_service.dart';
import 'package:quiet_hours/data/db/app_database.dart';
import 'package:quiet_hours/main.dart';
import 'package:quiet_hours/router/routes.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class ActiveSessionScreen extends StatefulWidget {
  final int durationMin;

  const ActiveSessionScreen({
    super.key,
    required this.durationMin,
  });

  @override
  State<ActiveSessionScreen> createState() =>
      _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends State<ActiveSessionScreen>
    with WidgetsBindingObserver {

  Timer? _timer;
  late DateTime _startedAt;
  late int _totalSeconds;
  int _remainingSeconds = 0;

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  final List<String> _phrases = [
    'One thing at a time.',
    'Your future self will thank you.',
    'Deep work is rare.',
    'This is the work.',
    'Stay with it.',
    'Almost there.',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startSession();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    );
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _recomputeRemainingTime();
    }
  }

  Future<void> _startSession() async {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersive,
    );

    _startedAt = DateTime.now();
    _totalSeconds = widget.durationMin * 60;
    _remainingSeconds = _totalSeconds;

    await WakelockPlus.enable();
    await BlockerService.enableDnd();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'active_session',
      '${_startedAt.millisecondsSinceEpoch},'
          '${widget.durationMin}',
    );

    await _initNotifications();
    await _scheduleEndNotification();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _onTick(),
    );
  }

  void _onTick() {
    _recomputeRemainingTime();
  }

  void _recomputeRemainingTime() {
    final elapsed =
        DateTime.now().difference(_startedAt).inSeconds;
    final remaining = _totalSeconds - elapsed;

    if (remaining <= 0) {
      _onSessionComplete();
    } else {
      if (mounted) {
        setState(() {
          _remainingSeconds = remaining;
        });
      }
    }
  }

  Future<void> _onSessionComplete() async {
    _timer?.cancel();
    await BlockerService.disableDnd();
    SystemSound.play(SystemSoundType.alert);
    await _cancelNotification();
    await _saveSession(status: 'complete');

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('active_session');

    if (mounted) context.go(Routes.sessionComplete);
  }

  Future<void> _saveSession({required String status}) async {
    final now = DateTime.now();
    await database.sessionsDao.insertSession(
      SessionsCompanion(
        id: drift.Value(
          'session-${_startedAt.millisecondsSinceEpoch}',
        ),
        startedAt: drift.Value(_startedAt.millisecondsSinceEpoch),
        endedAt: drift.Value(now.millisecondsSinceEpoch),
        durationMin: drift.Value(widget.durationMin),
        status: drift.Value(status),
        mood: const drift.Value(null),
        createdAt: drift.Value(now.millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> _initNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );
    await _notifications.initialize(settings: initSettings);
  }


  Future<void> _scheduleEndNotification() async {
  final delaySeconds = widget.durationMin * 60;
  

  Future.delayed(Duration(seconds: delaySeconds), () async {

    const notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'session_complete',
        'Session Complete',
        importance: Importance.high,
        priority: Priority.high,
      ),

      iOS: DarwinNotificationDetails(),
    );

   await _notifications.show(
    id: 0, 
    title: 'Session complete', 
    body: 'Great work'
    );
   
  });
}

  
    
  Future<void> _cancelNotification() async {
    await _notifications.cancel(id: 0);
  }

  Future<void> _onGiveUp() async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Give up?'),
        content: const Text(
          "This won't count toward your streak.",
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep going'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Give up'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      _timer?.cancel();
      await BlockerService.disableDnd();
      await _saveSession(status: 'abandoned');

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('active_session');

      await _cancelNotification();

      if (mounted) context.go(Routes.home);
    }
  }

  String _getPhrase() {
    final remainingMin = (_remainingSeconds / 60).floor();
    final elapsedMin =
        ((_totalSeconds - _remainingSeconds) / 60).floor();

    if (remainingMin <= 10 && remainingMin > 0) {
      return _phrases[5];
    }

    final index = (elapsedMin ~/ 5) % 5;
    return _phrases[index];
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}'
        ':${secs.toString().padLeft(2, '0')}';
  }

  double get _progress =>
      _totalSeconds > 0 ? _remainingSeconds / _totalSeconds : 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      body: SafeArea(
        child: Column(
          children: [

            const Spacer(),

            // FOCUSING text
            const Text(
              'FOCUSING',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF888888),
                letterSpacing: 4,
              ),
            ),

            const SizedBox(height: 48),

            // Countdown timer
            Text(
              _formatTime(_remainingSeconds),
              style: const TextStyle(
                fontSize: 96,
                fontWeight: FontWeight.w200,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 32),

            // Progress bar
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal:
                    MediaQuery.of(context).size.width * 0.15,
              ),
              child: LinearProgressIndicator(
                value: _progress,
                minHeight: 4,
                backgroundColor: const Color(0xFF444444),
                valueColor:
                    const AlwaysStoppedAnimation<Color>(
                  Colors.white,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Motivational phrase
            Text(
              _getPhrase(),
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF888888),
                fontWeight: FontWeight.w300,
              ),
              textAlign: TextAlign.center,
            ),

            const Spacer(),

            // Give up button
            TextButton(
              onPressed: _onGiveUp,
              child: const Text(
                'Give up',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF666666),
                ),
              ),
            ),

            const SizedBox(height: 32),

          ],
        ),
      ),
    );
  }
}




// import 'package:flutter/material.dart';

// class ActiveSessionScreen extends StatelessWidget {
//   const ActiveSessionScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return const Scaffold(
//       body: Center(
//         child: Text('Acive Session'),
//       ),
//     );
//   }
// }