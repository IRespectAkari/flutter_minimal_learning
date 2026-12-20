
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_minimal_learning/task/task.dart';

/// 入力画面へ渡すための仮データクラス
class CreateEventDraft {
  const CreateEventDraft({
    required this.startMinutes,
    required this.endMinutes,
  });

  final int startMinutes;
  final int endMinutes;
}

/// 曜日ごとの予定列
class DayColumn extends StatefulWidget {
  const DayColumn({
    super.key,
    required this.events,
    required this.hourHeight,
    required this.scheduleHeight,
    required this.pixelsPerMinute,
    required this.startMinutesLimit,
    required this.endMinutesLimit,
    required this.hours,
    required this.currentTime,
    this.snapMinutes = 15, // 何分単位でスナップするか（例: 15分）
    this.minDurationMinutes = 30, // 最小の予定時間（例: 30分）
    required this.onCreateEvent,
    required this.onEventTap,
  });

  final List<Task> events;
  final double hourHeight;
  final double scheduleHeight;
  final double pixelsPerMinute;
  final int startMinutesLimit;
  final int endMinutesLimit;
  final int hours;
  final DateTime currentTime;
  final int snapMinutes;
  final int minDurationMinutes;
  final ValueChanged<CreateEventDraft> onCreateEvent;
  final ValueChanged<Task> onEventTap;

  @override
  State<DayColumn> createState() => _DayColumnState();
}

class _DayColumnState extends State<DayColumn> {
  int? _dragAnchorMinutes; // 長押し開始時点の基準時刻（分）
  int? _dragCurrentMinutes; // 現在の指の位置の時刻（分）
  int get endLimit => widget.endMinutesLimit;
  int get startLimit => widget.startMinutesLimit;


  /// Y座標を表示範囲内の「分」に変換し、snapMinutes単位に丸める
  int _dyToSnappedMinutes(double dy) {
    final clampedDy = dy.clamp(0.0, widget.scheduleHeight);
    final rawMinutes = startLimit + (clampedDy / widget.pixelsPerMinute);
    final snapped = (rawMinutes / widget.snapMinutes).round() * widget.snapMinutes;
    return snapped.clamp(startLimit, endLimit);
  }

  /// 現在のドラッグ範囲（開始分・終了分）を計算する
  (int start, int end)? _currentDraftRange() {
    final anchor = _dragAnchorMinutes;
    final current = _dragCurrentMinutes;
    if (anchor == null || current == null) return null;

    int start = math.min(anchor, current);
    int end   = math.max(anchor, current);

    int minDuration = widget.minDurationMinutes;

    // 押し始めと現在位置が同じ場合は、最低限の長さ（例: 30分）を確保する
    if (end - start < minDuration) {
      if (current >= anchor) {
        // 下方向にドラッグ（又はタップのみ）：start基準で伸ばし、上限を超えたら押し戻す
        start = start.clamp(startLimit, endLimit - minDuration);
        end = start + minDuration;
      } else {
        // 上方向にドラッグ：end基準で伸ばし、加減を超えたら押し戻す
        end = end.clamp(startLimit + minDuration, endLimit);
        start = end - minDuration;
      }
    }

    return (start, end);
  }

  void _handleLongPressStart(LongPressStartDetails details) {
    final minutes = _dyToSnappedMinutes(details.localPosition.dy);
    setState(() {
      _dragAnchorMinutes = minutes;
      _dragCurrentMinutes = minutes;
    });
  }

  void _handleLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    if (_dragAnchorMinutes == null) return;
    final minutes = _dyToSnappedMinutes(details.localPosition.dy);
    if (minutes == _dragCurrentMinutes) return;

    setState(() {
      _dragCurrentMinutes = minutes;
    });
  }

  void _handleLongPressEnd(LongPressEndDetails details) {
    final range = _currentDraftRange();

    setState(() {
      _dragAnchorMinutes = null;
      _dragCurrentMinutes = null;
    });

    if (range == null) return;

    final draft = CreateEventDraft(
      startMinutes: range.$1,
      endMinutes: range.$2,
    );

    widget.onCreateEvent(draft);
  }

  Widget _buildEventItem(Task task) {
    final eventTop = (task.startTime.hour * 60 + task.startTime.minute).clamp(startLimit, endLimit);
    final eventBottom = (task.endTime.hour * 60 + task.endTime.minute).clamp(startLimit, endLimit);

    return Positioned(
      top: (eventTop - startLimit) * widget.pixelsPerMinute,
      height: (eventBottom - eventTop) * widget.pixelsPerMinute,
      left: 2,
      right: 2,
      child: _EventCard(
        event: task,
        onTap: () => widget.onEventTap(task),
      ),
    );
  }

  Widget? _buildDragPreview() {
    final range = _currentDraftRange();
    if (range == null) return null;

    final (startMinutes, endMinutes) = range;

    return Positioned(
      top: (startMinutes - startLimit) * widget.pixelsPerMinute,
      height: (endMinutes - startMinutes) * widget.pixelsPerMinute,
      left: 2,
      right: 2,
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.25),
            border: Border.all(
              color: Theme.of(context).colorScheme.primary,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(6),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          child: Text(
            '${_formatMinutes(startMinutes)} - ${_formatMinutes(endMinutes)}',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }

  String _formatMinutes(int minutes) {
    final h = (minutes ~/ 60).toString().padLeft(2, '0');
    final m = (minutes % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }

  Widget? _buildCurrentTimeIndicator() {
    final now = widget.currentTime;

    // // この列が今日のものか確認する
    // if (!DateUtils.isSameDay(widget.date, now)) {
    //   return null;
    // }

    // 現在時刻を「分」に変換（秒も含めて滑らかに位置を計算）
    final currentMinutes = now.hour * 60 + now.minute + now.second / 60;

    // 表示範囲外なら描画しない
    if (currentMinutes < startLimit || currentMinutes >= endLimit) {
      return null;
    }

    final topBase = (currentMinutes - startLimit) * widget.pixelsPerMinute;
    final top = (topBase * 2).round() / 2;

    return Positioned(
      top: top - 1,
      left: 0,
      right: 0,
      height: 1,
      child: ColoredBox(
        color: Colors.red.withValues(alpha: 0.75),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final timeIndicator = _buildCurrentTimeIndicator();
    final dragPreview = _buildDragPreview();

    return SizedBox(
      height: widget.scheduleHeight,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPressStart: _handleLongPressStart,
        onLongPressMoveUpdate: _handleLongPressMoveUpdate,
        onLongPressEnd: _handleLongPressEnd,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _GridPainter(hourHeight: widget.hourHeight, hours: widget.hours),
              ),
            ),

            ...widget.events
                .where((task) => isMatchTask(task, startLimit, endLimit))
                .map(_buildEventItem),

            ?timeIndicator,

            ?dragPreview,
          ],
        ),
      ),
    );
  }
}

/// 時間軸の格子線
class _GridPainter extends CustomPainter {
  const _GridPainter({
    required this.hourHeight,
    required this.hours,
  });

  final double hourHeight;
  final int hours;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD0D5DA)
      ..strokeWidth = 0.7;

    // 時間ごとの横線
    for (int i = 0; i <= hours; i++) {
      final y = i * hourHeight;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }

    // 曜日の左右の境界線
    canvas.drawLine(
      const Offset(0, 0),
      Offset(0, size.height),
      paint,
    );

    canvas.drawLine(
      Offset(size.width, 0),
      Offset(size.width, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) {
    return oldDelegate.hourHeight != hourHeight;
  }
}

/// 予定カード
class _EventCard extends StatelessWidget {
  const _EventCard({
    required this.event,
    required this.onTap,
  });

  final Task event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Color courseColor = const Color(0xFF0080FF);
    // 仮の色。tagごとに色が変わる
    final Map<String, Color> tagColorTable = const {
      'private': Color(0xFF7ADC5F),
      'shopping': Color(0xFF82C5FF),
      'study': Color(0xFFFFCB7B),
      'part-time': Color(0xFFEC7BFF),
      'work': Color(0xFFFF7C87),
      'club': Color(0xFF80FFF6),
      'memo': Color(0xFFDDDDDD),
      // 'course': Color(0xFFAA5C5C),
    };
    bool isCourse = event.hasTag("course");
    Color cardColor = isCourse ? courseColor : tagColorTable[event.tags.firstOrNull]
        ?? Colors.black;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 1),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
            color: cardColor.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: isCourse ? const Color(0xFF000000) : cardColor,
              width: isCourse ? 2 : 1.5,
            )
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isCourse) ...[
              Container(
                height: 2,
                decoration: const BoxDecoration(color: Color(0xFF1976D2)),
              ),

              const SizedBox(width: 3), // 縦線と講義の間隔
            ],

            Expanded(
              child: Text(
                event.title,
                style: TextStyle(
                  fontSize: 12,
                  color: const Color(0xFF30343B),
                  fontWeight:
                  isCourse ? FontWeight.bold : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 4,
              ),
            )
          ],
        ),

        // child: Text(
        //   event.title,
        //   style: TextStyle(
        //     fontSize: 9,
        //     color: const Color(0xFF30343B),
        //     fontWeight:
        //     event.isCourse ? FontWeight.bold : FontWeight.normal,
        //   ),
        //   overflow: TextOverflow.ellipsis,
        //   maxLines: 4,
        // ),
      ),
    );
  }
}

/// 予定データ
class ScheduleEvent {
  const ScheduleEvent({
    required this.dayIndex,
    required this.title,
    required this.startMinutes,
    required this.endMinutes,
    required this.color,
    this.isCourse = false,
  });

  /// 日曜 = 0、月曜 = 1、...、土曜 = 6
  final int dayIndex;

  final String title;

  /// 午前0時からの経過分数
  final int startMinutes;
  final int endMinutes;

  final Color color;

  final bool isCourse;
}


bool isMatchTask(Task task, int startLimit, int endLimit){
  int start = task.startTime.hour * 60 + task.startTime.minute;
  int end =  task.endTime.hour * 60 + task.endTime.minute;

  return startLimit < end && start < endLimit;
}
