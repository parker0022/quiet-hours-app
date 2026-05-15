import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:quiet_hours/core/theme/app_colors.dart';
import 'package:quiet_hours/core/theme/app_text_styles.dart';
import 'package:quiet_hours/core/widgets/app_card.dart';
import 'package:quiet_hours/data/db/app_database.dart';


import 'package:quiet_hours/main.dart';
import 'package:quiet_hours/session/logic/streak_calculator.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {

  // data
  List<Session> _sessions = [];
  StreakResult _streak = const StreakResult(0, 0);
  int _totalMinutes = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final sessions = await database.sessionsDao
        .watchAllSessionsDesc()
        .first;

    final totalMinutes =
        await database.sessionsDao.totalCompletedMinutes();

    final streak = computeStreak(
      sessions,
      now: DateTime.now(),
    );

    if (mounted) {
      setState(() {
        _sessions = sessions;
        _streak = streak;
        _totalMinutes = totalMinutes;
        _isLoading = false;
      });
    }
  }

  // format total minutes to hours
  String _formatTotalTime(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  // get sessions for this week
  List<double> _getWeekData() {
    final now = DateTime.now();
    final weekData = List<double>.filled(7, 0);

    for (final session in _sessions) {
      if (session.status != 'complete') continue;

      final date = DateTime.fromMillisecondsSinceEpoch(
        session.endedAt,
      );

      // get day of week 0=Monday 6=Sunday
      final dayIndex = date.weekday - 1;

      // only include this week
      final startOfWeek = now.subtract(
        Duration(days: now.weekday - 1),
      );
      final startOfDay = DateTime(
        startOfWeek.year,
        startOfWeek.month,
        startOfWeek.day,
      );

      if (date.isAfter(startOfDay)) {
        weekData[dayIndex] += session.durationMin;
      }
    }

    return weekData;
  }

  // format date
  String _formatDate(DateTime date) {
    const days = [
      'Mon', 'Tue', 'Wed',
      'Thu', 'Fri', 'Sat', 'Sun',
    ];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr',
      'May', 'Jun', 'Jul', 'Aug',
      'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${days[date.weekday - 1]}, '
        '${months[date.month - 1]} ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final weekData = _getWeekData();
    final maxY = weekData.reduce(
          (a, b) => a > b ? a : b,
        ) +
        20;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        elevation: 0,
        title: Text(
          'Stats',
          style: AppTextStyles.h2,
        ),
        actions: [
          const Icon(Icons.calendar_today_outlined),
          const SizedBox(width: 16),
        ],
      ),
      body: _sessions.isEmpty
          ? _buildEmptyState()
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics:
                    const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [

                    const SizedBox(height: 16),

                    // Top stat cards
                    Row(
                      children: [

                        // Current streak
                        Expanded(
                          child: AppCard(
                            child: Column(
                              children: [
                                const Text(
                                  'Current streak',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors
                                        .textSecondary,
                                  ),
                                  textAlign:
                                      TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment
                                          .center,
                                  children: [
                                    Text(
                                      '${_streak.current}',
                                      style:
                                          AppTextStyles.h1,
                                    ),
                                    const Icon(
                                      Icons
                                          .local_fire_department,
                                      color: Colors.orange,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Longest streak
                        Expanded(
                          child: AppCard(
                            child: Column(
                              children: [
                                const Text(
                                  'Longest streak',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors
                                        .textSecondary,
                                  ),
                                  textAlign:
                                      TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${_streak.longest}',
                                  style: AppTextStyles.h1,
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Total focus
                        Expanded(
                          child: AppCard(
                            child: Column(
                              children: [
                                const Text(
                                  'Total focus',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors
                                        .textSecondary,
                                  ),
                                  textAlign:
                                      TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _formatTotalTime(
                                    _totalMinutes,
                                  ),
                                  style: AppTextStyles.h2,
                                ),
                              ],
                            ),
                          ),
                        ),

                      ],
                    ),

                    const SizedBox(height: 24),

                    // This week header
                    Text(
                      'This week',
                      style: AppTextStyles.h2,
                    ),

                    const SizedBox(height: 16),

                    // Week bar chart
                    AppCard(
                      child: SizedBox(
                        height: 180,
                        child: BarChart(
                          BarChartData(
                            maxY: maxY == 20 ? 100 : maxY,
                            barGroups: List.generate(
                              7,
                              (i) => BarChartGroupData(
                                x: i,
                                barRods: [
                                  BarChartRodData(
                                    toY: weekData[i],
                                    color: weekData[i] > 0
                                        ? AppColors.accent
                                        : const Color(
                                            0xFFDDDDDD,
                                          ),
                                    width: 20,
                                    borderRadius:
                                        BorderRadius.circular(
                                      4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    const days = [
                                      'M', 'T', 'W',
                                      'T', 'F', 'S', 'S',
                                    ];
                                    return Text(
                                      days[value.toInt()],
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors
                                            .textSecondary,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: false,
                                ),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: false,
                                ),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: false,
                                ),
                              ),
                            ),
                            gridData: const FlGridData(
                              show: false,
                            ),
                            borderData: FlBorderData(
                              show: false,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Days this week
                    Text(
                      '${weekData.where((d) => d > 0).length}'
                      ' of 7 days this week',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // All sessions header
                    Text(
                      'All sessions',
                      style: AppTextStyles.h2,
                    ),

                    const SizedBox(height: 16),

                    // Session list
                    ListView.separated(
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      itemCount: _sessions.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final session = _sessions[index];
                        final date =
                            DateTime.fromMillisecondsSinceEpoch(
                          session.startedAt,
                        );

                        return AppCard(
                          child: Row(
                            children: [

                              // Date
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,
                                  children: [
                                    Text(
                                      _formatDate(date),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight:
                                            FontWeight.w500,
                                        color: AppColors
                                            .textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${session.durationMin} min',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors
                                            .textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Mood emoji
                              if (session.mood != null)
                                Text(
                                  session.mood == 'tough'
                                      ? '😩'
                                      : session.mood == 'okay'
                                          ? '🙂'
                                          : '🔥',
                                  style: const TextStyle(
                                    fontSize: 20,
                                  ),
                                ),

                              const SizedBox(width: 8),

                              // Status pill
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: session.status ==
                                          'complete'
                                      ? AppColors.success
                                          .withOpacity(0.1)
                                      : const Color(0xFFEEEEEE),
                                  borderRadius:
                                      BorderRadius.circular(
                                    100,
                                  ),
                                ),
                                child: Text(
                                  session.status == 'complete'
                                      ? 'Complete'
                                      : 'Abandoned',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: session.status ==
                                            'complete'
                                        ? AppColors.success
                                        : AppColors
                                            .textSecondary,
                                  ),
                                ),
                              ),

                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 32),

                  ],
                ),
              ),
            ),
    );
  }

  // empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.bar_chart_outlined,
            size: 64,
            color: AppColors.textSecondary,
          ),
          

          const SizedBox(height: 16),
          const Text(
            'No sessions yet.',
            style: TextStyle(
              fontSize: 17,
              color: AppColors.textSecondary,
            ),
          ),
          
          
          const SizedBox(height: 8),
          const Text(
            'Start one from Home.',
            style: TextStyle(
              fontSize: 15,
              color: AppColors.textTeritary, 
            ),
          ),
        ],
      ),
    );
  } 
}