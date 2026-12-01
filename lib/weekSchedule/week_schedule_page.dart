import 'package:flutter/material.dart';
import 'package:flutter_minimal_learning/task/task.dart';
import 'package:flutter_minimal_learning/weekSchedule/day_column.dart';

const double _timeRulerWidth = 32;

const int _startHourLimit = 0;
const int _endHourLimit = 24;

const int _startMinutesLimit = _startHourLimit * 60; // 0
const int _endMinutesLimit = _endHourLimit * 60; // 1440
const int _hours = _endHourLimit - _startHourLimit; // 24

const int _initialStartHour = 8; // 初期スクロール位置: 8時
const int _initialVisibleHours = 10; // 初期表示で見せる時間幅: 8時〜18時（10時間分）

/// 週間スケジュール画面
class WeekSchedulePage extends StatefulWidget {
  final List<Task> tasks;

  const WeekSchedulePage({
    super.key,
    required this.tasks,
  });

  @override
  State<WeekSchedulePage> createState() => _WeekSchedulePageState();
}

class _WeekSchedulePageState extends State<WeekSchedulePage> {
  static const weekdays = ['日', '月', '火', '水', '木', '金', '土'];

  late final ScrollController _verticalScrollController;
  double? _lastViewportHeight;
  bool _hasAppliedInitialScroll = false;

  @override
  void initState() {
    super.initState();
    _verticalScrollController = ScrollController();
  }

  @override
  void dispose() {
    _verticalScrollController.dispose();
    super.dispose();
  }

  /// レイアウト確定後に初期表示（8時）へスクロール位置を合わせる
  void _syncInitialScrollIfNeeded(double viewportHeight, double hourHeight) {
    if (_hasAppliedInitialScroll && _lastViewportHeight == viewportHeight) {
      return;
    }
    _lastViewportHeight = viewportHeight;

    final targetOffset = (_initialStartHour - _startHourLimit) * hourHeight;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_verticalScrollController.hasClients) return;
      final position = _verticalScrollController.position;
      final clampedOffset = targetOffset.clamp(
        position.minScrollExtent,
        position.maxScrollExtent,
      );
      if ((position.pixels - clampedOffset).abs() > 0.5) {
        _verticalScrollController.jumpTo(clampedOffset);
      }
      _hasAppliedInitialScroll = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final events = convertTasks(widget.tasks);

    // 今週の日曜日を求める（DateTime.weekday: 月=1..日=7 なので日曜=0に変換）
    final today = DateTime.now();
    final sundayOffset = today.weekday % 7;
    final sunday = DateTime(
      today.year,
      today.month,
      today.day - sundayOffset,
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // 固定表示する曜日・日付ヘッダー（縦スクロールの邪魔をしないよう上部に固定）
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
                              fontSize: 10,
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

            // 時刻目盛り（0〜24時）と日〜土の7列を一緒に縦スクロールする領域
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final viewportHeight = constraints.maxHeight;
                  // 画面の高さを「初期表示で見せたい10時間分（8〜18時）」として1時間の高さを算出
                  final hourHeight = viewportHeight / _initialVisibleHours;
                  final scheduleHeight = hourHeight * _hours;
                  final pixelsPerMinute = hourHeight / 60;

                  _syncInitialScrollIfNeeded(viewportHeight, hourHeight);

                  // return _buildSingleChildScrollView(scheduleHeight, hourHeight, events, pixelsPerMinute);
                  // return _buildSingleChildScrollView2(scheduleHeight, hourHeight, events, pixelsPerMinute, viewportHeight);
                  return _buildNotifications(scheduleHeight, hourHeight, events, pixelsPerMinute, viewportHeight);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  SingleChildScrollView _buildSingleChildScrollView(double scheduleHeight, double hourHeight, List<ScheduleEvent> events, double pixelsPerMinute) {
    return SingleChildScrollView(
                  controller: _verticalScrollController,
                  child: SizedBox(
                    height: scheduleHeight,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 左側の時刻目盛り（0時〜24時）
                        _TimeRuler(
                          hourHeight: hourHeight,
                          scheduleHeight: scheduleHeight,
                        ),

                        // 日〜土の7列
                        Expanded(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (int dayIndex = 0;
                              dayIndex < weekdays.length;
                              dayIndex++)
                                Expanded(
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
  }

  bool _isSnappingScroll = false;

  void _handleScrollEnd(double hourHeight) {
    if (_isSnappingScroll || !_verticalScrollController.hasClients) return;

    final position = _verticalScrollController.position;
    final currentOffset = position.pixels;

    // 最寄りの「1時間（hourHeight）」単位のインデックスを計算
    final nearestHourIndex = (currentOffset / hourHeight).round();
    final targetOffset = (nearestHourIndex * hourHeight).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );

    // すでにほぼピッタリ合っている場合はアニメーションしない
    if ((currentOffset - targetOffset).abs() < 0.5) return;

    _isSnappingScroll = true;
    _verticalScrollController
        .animateTo(
      targetOffset,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
    )
        .whenComplete(() {
      _isSnappingScroll = false;
    });
  }

  Widget _buildNotifications(double scheduleHeight, double hourHeight, List<ScheduleEvent> events, double pixelsPerMinute, double viewportHeight){
    return NotificationListener<ScrollEndNotification>(
      onNotification: (notification) {
        _handleScrollEnd(hourHeight);
        return false;
      },
      child: _buildSingleChildScrollView2(scheduleHeight, hourHeight, events, pixelsPerMinute, viewportHeight),
    );
  }

  SingleChildScrollView _buildSingleChildScrollView2(double scheduleHeight, double hourHeight, List<ScheduleEvent> events, double pixelsPerMinute, double viewportHeight) {
    return SingleChildScrollView(
      controller: _verticalScrollController,
      child: SizedBox(
        height: scheduleHeight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TimeRuler(
              hourHeight: hourHeight,
              scheduleHeight: scheduleHeight,
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int dayIndex = 0; dayIndex < weekdays.length; dayIndex++)
                    Expanded(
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
                        scrollController: _verticalScrollController,
                        viewportHeight: viewportHeight,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 左側の時刻目盛り（0時〜24時）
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
                  ? 0
                  : hour == _endHourLimit
                  ? (scheduleHeight - 14).clamp(0.0, double.infinity)
                  : (hour - _startHourLimit) * hourHeight - 7,
              left: 0,
              right: 4,
              child: Text(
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