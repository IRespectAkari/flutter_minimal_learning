
import 'package:flutter/material.dart';
import 'package:flutter_minimal_learning/task/task.dart';
import 'package:flutter_minimal_learning/weekSchedule/day_column.dart';

const double _timeRulerWidth = 29;

const int _startHourLimit = 8;
const int _endHourLimit = 18;

const int _startMinutesLimit = _startHourLimit * 60;
const int _endMinutesLimit = _endHourLimit * 60;
const int _hours = _endHourLimit - _startHourLimit;

/// 週間スケジュール画面
class WeekSchedulePage extends StatelessWidget {
  final List<Task> tasks;

  const WeekSchedulePage({
    super.key,
    required this.tasks,
  });

  static const weekdays = ['日', '月', '火', '水', '木', '金', '土'];

  // 仮の予定データ。後からタスク等のデータに置き換える。
  // static final events = convertTasks(initialTasks.cast<Task>());

  @override
  Widget build(BuildContext context) {
    final events = convertTasks(tasks);

    // 今週の日曜日を求める。
    final today = DateTime.now();
    final sunday = DateTime(
      today.year,
      today.month,
      today.day - today.weekday,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 固定表示する曜日・日付ヘッダー
            Row(
              children: [
                const SizedBox(width: _timeRulerWidth),
                for (int i = 0; i < weekdays.length; i++)
                  Expanded(
                    child: Container(
                      height: 36,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF3F5F7),
                        border: Border(
                          bottom: BorderSide(
                            color: Color(0xFFD0D5DA),
                          ),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            weekdays[i],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 10
                            ),
                          ),
                          Text(
                            '${sunday.add(Duration(days: i)).day}日',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            // 時刻目盛りと日〜土を一緒に表示する領域
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // 曜日ヘッダーを除いた領域を10時間で分割する
                  final scheduleHeight = constraints.maxHeight;
                  final hourHeight = scheduleHeight / _hours;
                  final pixelsPerMinute = hourHeight / 60;

                  return SingleChildScrollView(
                    child: SizedBox(
                      height: scheduleHeight,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 左側の時刻目盛り
                          _TimeRuler(
                            hourHeight: hourHeight,
                            scheduleHeight: scheduleHeight,
                          ),

                          // 5曜日を1つの横並び領域にする。
                          // 月〜金の予定列
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                for (int dayIndex = 0; dayIndex < weekdays.length; dayIndex++)
                                  Expanded(
                                    /// 曜日ごとの予定列
                                    child: DayColumn(
                                      events: events
                                          .where((e) => e.dayIndex == dayIndex)
                                          .toList(),
                                      hourHeight: hourHeight,
                                      scheduleHeight: scheduleHeight,
                                      pixelsPerMinute: pixelsPerMinute,
                                      startMinutesLimit: _startMinutesLimit,
                                      endMinutesLimit: _endMinutesLimit,
                                      hours: _hours,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 左側の時刻目盛り
class _TimeRuler extends StatelessWidget {
  const _TimeRuler({
    required this.hourHeight,
    required this.scheduleHeight,
  });

  final double hourHeight;
  final double scheduleHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _timeRulerWidth,
      height: scheduleHeight,
      child: Stack(
        children: [
          for (int hour = _startHourLimit; hour <= _endHourLimit; hour++)
            Positioned(
              top: hour == _startHourLimit
                  ? 0 : hour == _endHourLimit
                  ? scheduleHeight - 14 : (hour - _startHourLimit) * hourHeight - 7,
              left: 0,
              right: 4,
              child: Text(
                // '$hour:00',
                '$hour時',
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.grey,
                ),
              ),
            ),
        ],
      ),
    );
  }
}






