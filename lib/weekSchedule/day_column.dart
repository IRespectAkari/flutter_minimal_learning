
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
  });

  final List<ScheduleEvent> events;
  final double hourHeight;
  final double scheduleHeight;
  final double pixelsPerMinute;
  final int startMinutesLimit;
  final int endMinutesLimit;
  final int hours;
  final DateTime currentTime;
  final int snapMinutes;
  final int minDurationMinutes;

  @override
  State<DayColumn> createState() => _DayColumnState();
}

class _DayColumnState extends State<DayColumn> {
  int? _dragAnchorMinutes; // 長押し開始時点の基準時刻（分）
  int? _dragCurrentMinutes; // 現在の指の位置の時刻（分）

  /// Y座標を表示範囲内の「分」に変換し、snapMinutes単位に丸める
  int _dyToSnappedMinutes(double dy) {
    final clampedDy = dy.clamp(0.0, widget.scheduleHeight);
    final rawMinutes = widget.startMinutesLimit + (clampedDy / widget.pixelsPerMinute);
    final snapped = (rawMinutes / widget.snapMinutes).round() * widget.snapMinutes;
    return snapped.clamp(widget.startMinutesLimit, widget.endMinutesLimit);
  }

  /// 現在のドラッグ範囲（開始分・終了分）を計算する
  (int start, int end)? _currentDraftRange() {
    final anchor = _dragAnchorMinutes;
    final current = _dragCurrentMinutes;
    if (anchor == null || current == null) return null;

    var start = anchor < current ? anchor : current;
    var end = anchor > current ? anchor : current;

    // 押し始めと現在位置が同じ場合は、最低限の長さ（例: 30分）を確保する
    if (end - start < widget.minDurationMinutes) {
      if (current >= anchor) {
        end = (start + widget.minDurationMinutes).clamp(widget.startMinutesLimit, widget.endMinutesLimit);
        start = (end - widget.minDurationMinutes).clamp(widget.startMinutesLimit, widget.endMinutesLimit);
      } else {
        start = (end - widget.minDurationMinutes).clamp(widget.startMinutesLimit, widget.endMinutesLimit);
        end = (start + widget.minDurationMinutes).clamp(widget.startMinutesLimit, widget.endMinutesLimit);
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

    _navigateToCreateEventPage(draft);
  }

  void _navigateToCreateEventPage(CreateEventDraft draft) {
    // TODO: 実際のイベント入力画面ができたら置き換える
    debugPrint(
      'CreateEventPageへ遷移: start=${draft.startMinutes}, end=${draft.endMinutes}',
    );

    // 遷移イメージ:
    // Navigator.of(context).push(
    //   MaterialPageRoute(
    //     builder: (_) => CreateEventPage(
    //       startMinutes: draft.startMinutes,
    //       endMinutes: draft.endMinutes,
    //     ),
    //   ),
    // );
  }

  Widget _buildEventItem(ScheduleEvent event) {
    final eventTop = event.startMinutes.clamp(widget.startMinutesLimit, widget.endMinutesLimit);
    final eventBottom = event.endMinutes.clamp(widget.startMinutesLimit, widget.endMinutesLimit);

    return Positioned(
      top: (eventTop - widget.startMinutesLimit) * widget.pixelsPerMinute,
      height: (eventBottom - eventTop) * widget.pixelsPerMinute,
      left: 2,
      right: 2,
      child: _EventCard(event: event),
    );
  }

  Widget? _buildDragPreview() {
    final range = _currentDraftRange();
    if (range == null) return null;

    final (startMinutes, endMinutes) = range;

    return Positioned(
      top: (startMinutes - widget.startMinutesLimit) * widget.pixelsPerMinute,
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
    if (currentMinutes < widget.startMinutesLimit ||
        currentMinutes >= widget.endMinutesLimit) {
      return null;
    }

    final top_base = (currentMinutes - widget.startMinutesLimit) * widget.pixelsPerMinute;
    final top = (top_base * 2).round() / 2;

    return Positioned(
      top: top - 1,
      left: 0,
      right: 0,
      height: 1,
      child: const ColoredBox(
        color: Colors.red,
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
                .where((event) =>
                  event.endMinutes > widget.startMinutesLimit && event.startMinutes < widget.endMinutesLimit,
                )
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
  const _EventCard({required this.event});

  final ScheduleEvent event;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          color: event.isCourse ? const Color(0xFF0080FF).withValues(alpha: 0.25) : event.color.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: event.isCourse ? const Color(0xFF000000) : event.color,
            width: event.isCourse ? 2 : 1.5,
          )
      ),
      clipBehavior: Clip.hardEdge,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (event.isCourse) ...[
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
                event.isCourse ? FontWeight.bold : FontWeight.normal,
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


// 仮の色。講義ごとに色が変わる
const _eventColors = <Color>[
  Color(0xFF7ADC5F),
  Color(0xFF82C5FF),
  Color(0xFFFFCB7B),
  Color(0xFFEC7BFF),
  Color(0xFFFF7C87),
  Color(0xFF80FFF6),
];

List<ScheduleEvent> convertTasks(List<Task> tasks) {
  return [
    for (var i = 0; i < tasks.length; i++)
      ScheduleEvent(
        dayIndex: tasks[i].startTime.weekday,
        title: tasks[i].title,
        startMinutes:
        tasks[i].startTime.hour * 60 + tasks[i].startTime.minute,
        endMinutes:
        tasks[i].endTime.hour * 60 + tasks[i].endTime.minute,
        color: _eventColors[i % _eventColors.length],
        isCourse: tasks[i].hasTag("course"),
      ),
  ];
}
