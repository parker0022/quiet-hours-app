import 'dart:async';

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
  const ActiveSessionScreen({
    required this.durationMin,
    super.key,
  });

  final int durationMin;

  @override
  State<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends State<ActiveSessionScreen>
    with WidgetsBindingObserver {
  Timer? _timer;
  Timer? _completionTimer;
  Timer? _notificationTimer;
  late DateTime _startedAt;
  late DateTime _endsAt;
  late int _totalSeconds;
  int _remainingSeconds = 0;
  bool _isSessionActive = false;
  bool _isEndingSession = false;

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
    unawaited(_startSession());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _timer?.cancel();
    _timer = null;
    _completionTimer?.cancel();
    _completionTimer = null;
    _notificationTimer?.cancel();
    _notificationTimer = null;

    unawaited(WakelockPlus.disable());
    unawaited(
      SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.edgeToEdge,
      ),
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
    await SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersive,
    );

    _startedAt = DateTime.now();
    _totalSeconds = widget.durationMin * 60;
    _endsAt = _startedAt.add(Duration(seconds: _totalSeconds));
    _remainingSeconds = _totalSeconds;
    _isSessionActive = true;

    await WakelockPlus.enable();
    await BlockerService.enableDnd();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'active_session',
      '${_startedAt.millisecondsSinceEpoch},'
          '${widget.durationMin}',
    );

    await _initNotifications();
    _scheduleEndNotification();
    _completionTimer = Timer(
      Duration(seconds: _totalSeconds),
      () => unawaited(_onSessionComplete()),
    );

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _onTick(),
    );
  }

  void _onTick() {
    _recomputeRemainingTime();
  }

  void _recomputeRemainingTime() {
    if (!_isSessionActive) return;

    final remaining = _secondsUntil(_endsAt);

    if (remaining <= 0) {
      unawaited(_onSessionComplete());
    } else {
      if (mounted) {
        setState(() {
          _remainingSeconds = remaining;
        });
      }
    }
  }

  Future<void> _onSessionComplete() async {
    if (_isEndingSession) return;
    _isEndingSession = true;
    _isSessionActive = false;
    _timer?.cancel();
    _timer = null;
    _completionTimer?.cancel();
    _completionTimer = null;
    _notificationTimer?.cancel();
    _notificationTimer = null;

    if (mounted) {
      setState(() {
        _remainingSeconds = 0;
      });
    }

    await _disableDnd();
    await SystemSound.play(SystemSoundType.alert);
    await _cancelNotification();
    await _saveSession(status: 'complete');

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('active_session');

    if (mounted) {
      context.go(Routes.sessionComplete);
    }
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

  void _scheduleEndNotification() {
    final delaySeconds = widget.durationMin * 60;

    _notificationTimer = Timer(
      Duration(seconds: delaySeconds),
      () {
        if (!_isSessionActive) return;

        const androidDetails = AndroidNotificationDetails(
          'session_complete',
          'Session Complete',
          importance: Importance.high,
          priority: Priority.high,
        );

        const iosDetails = DarwinNotificationDetails();

        const details = NotificationDetails(
          android: androidDetails,
          iOS: iosDetails,
        );

        unawaited(
          _notifications.show(
            id: 0,
            title: 'Session complete',
            body: 'Great work. Tap to log how it went.',
            notificationDetails: details,
          ),
        );
      },
    );
  }

  Future<void> _cancelNotification() async {
    await _notifications.cancel(id: 0);
  }

  Future<void> _disableDnd() async {
    await BlockerService.disableDnd().timeout(
      const Duration(seconds: 2),
      onTimeout: () {},
    );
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

    if (confirmed ?? false) {
      _isSessionActive = false;
      _isEndingSession = true;
      _timer?.cancel();
      _timer = null;
      _completionTimer?.cancel();
      _completionTimer = null;
      _notificationTimer?.cancel();
      _notificationTimer = null;

      await _disableDnd();
      await _saveSession(status: 'abandoned');

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('active_session');

      await _cancelNotification();

      if (mounted) context.go(Routes.home);
    }
  }

  Future<void> _onFinishNow() async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Finish session now?'),
        content: const Text(
          'This will count as a completed session.',
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep going'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Finish now'),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await _onSessionComplete();
    }
  }

  String _getPhrase() {
    final remainingMin = (_remainingSeconds / 60).floor();
    final elapsedMin = ((_totalSeconds - _remainingSeconds) / 60).floor();

    if (remainingMin <= 10 && remainingMin > 0) {
      return _phrases[5];
    }

    final index = (elapsedMin ~/ 5) % 5;
    return _phrases[index];
  }

  String _formatTime(int seconds) {
    final s = seconds < 0 ? 0 : seconds;
    final minutes = s ~/ 60;
    final secs = s % 60;
    return '${minutes.toString().padLeft(2, '0')}'
        ':${secs.toString().padLeft(2, '0')}';
  }

  int _secondsUntil(DateTime end) {
    final remainingMs = end.difference(DateTime.now()).inMilliseconds;
    if (remainingMs <= 0) return 0;
    return (remainingMs / 1000).ceil();
  }

  double get _progress => _totalSeconds > 0
      ? (_remainingSeconds / _totalSeconds).clamp(0.0, 1.0)
      : 0;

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
                horizontal: MediaQuery.of(context).size.width * 0.15,
              ),
              child: LinearProgressIndicator(
                value: _progress,
                minHeight: 4,
                backgroundColor: const Color(0xFF444444),
                valueColor: const AlwaysStoppedAnimation<Color>(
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

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: _isEndingSession ? null : _onFinishNow,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(
                      color: Color(0xFF555555),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Finish now',
                    style: TextStyle(fontSize: 15),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            TextButton(
              onPressed: _isEndingSession ? null : _onGiveUp,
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
