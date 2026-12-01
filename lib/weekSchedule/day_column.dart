import 'dart:async';
import 'package:flutter/material.dart';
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
    this.scrollController,
    this.viewportHeight,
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
  final ScrollController? scrollController;
  final double? viewportHeight;
  final int snapMinutes;
  final int minDurationMinutes;

  @override
  State<DayColumn> createState() => DayColumnState();
}

class DayColumnState extends State<DayColumn> {
  static const double _edgeThreshold = 48.0; // 上下端から何px以内に入ったら自動スクロールするか
  static const double _maxAutoScrollSpeed = 10.0; // 1ティックあたりの最大移動px

  int? _dragAnchorMinutes; // 長押し開始時点の基準時刻（分）
  int? _dragCurrentMinutes; // 現在の指の位置の時刻（分）
  double? _lastPointerDyInColumn;

  Timer? _autoScrollTimer;
  double _autoScrollDelta = 0.0;

  @override
  void dispose() {
    _stopAutoScroll();
    super.dispose();
  }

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

  void _updateAutoScrollDirection(double pointerDyInColumn) {
    final controller = widget.scrollController;
    final viewportHeight = widget.viewportHeight;
    if (controller == null ||
        !controller.hasClients ||
        viewportHeight == null ||
        viewportHeight <= 0) {
      _stopAutoScroll();
      return;
    }

    // 画面表示枠（ビューポート）内のY座標に変換
    final viewportY = pointerDyInColumn - controller.offset;

    double delta = 0.0;
    if (viewportY < _edgeThreshold) {
      // 上端付近：上へスクロール（負のdelta）
      final ratio = ((_edgeThreshold - viewportY) / _edgeThreshold).clamp(0.0, 1.0);
      delta = -_maxAutoScrollSpeed * ratio;
    } else if (viewportY > viewportHeight - _edgeThreshold) {
      // 下端付近：下へスクロール（正のdelta）
      final distanceFromBottom = viewportHeight - viewportY;
      final ratio =
      ((_edgeThreshold - distanceFromBottom) / _edgeThreshold).clamp(0.0, 1.0);
      delta = _maxAutoScrollSpeed * ratio;
    }

    if (delta == 0.0) {
      _stopAutoScroll();
      return;
    }

    _autoScrollDelta = delta;
    _autoScrollTimer ??= Timer.periodic(const Duration(milliseconds: 16), (_) {
      _performAutoScrollTick();
    });
  }

  void _performAutoScrollTick() {
    final controller = widget.scrollController;
    if (!mounted || controller == null || !controller.hasClients) {
      _stopAutoScroll();
      return;
    }

    final position = controller.position;
    final nextOffset = (position.pixels + _autoScrollDelta).clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );

    if ((nextOffset - position.pixels).abs() < 0.1) {
      _stopAutoScroll();
      return;
    }

    controller.jumpTo(nextOffset);

    // スクロールが進んだ分、指の位置にある時刻も更新する
    if (_lastPointerDyInColumn != null && _dragAnchorMinutes != null) {
      final updatedMinutes = _dyToSnappedMinutes(_lastPointerDyInColumn!);
      if (updatedMinutes != _dragCurrentMinutes) {
        setState(() {
          _dragCurrentMinutes = updatedMinutes;
        });
      }
    }
  }

  void _stopAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer = null;
    _autoScrollDelta = 0.0;
  }

  void _handleLongPressStart(LongPressStartDetails details) {
    final dy = details.localPosition.dy;
    final minutes = _dyToSnappedMinutes(dy);
    _lastPointerDyInColumn = dy;

    setState(() {
      _dragAnchorMinutes = minutes;
      _dragCurrentMinutes = minutes;
    });

    _updateAutoScrollDirection(dy);
  }

  void _handleLongPressMoveUpdate(LongPressMoveUpdateDetails details) {
    if (_dragAnchorMinutes == null) return;
    final dy = details.localPosition.dy;
    _lastPointerDyInColumn = dy;
    final minutes = _dyToSnappedMinutes(dy);

    _updateAutoScrollDirection(dy);

    if (minutes != _dragCurrentMinutes) {
      setState(() {
        _dragCurrentMinutes = minutes;
      });
    }
  }

  void _finishLongPress() {
    _stopAutoScroll();
    final range = _currentDraftRange();

    setState(() {
      _dragAnchorMinutes = null;
      _dragCurrentMinutes = null;
      _lastPointerDyInColumn = null;
    });

    if (range == null) return;

    final draft = CreateEventDraft(
      startMinutes: range.$1,
      endMinutes: range.$2,
    );

    _navigateToCreateEventPage(draft);
  }

  void _handleLongPressEnd(LongPressEndDetails details) {
    _finishLongPress();
  }

  void _handleLongPressCancel() {
    _stopAutoScroll();
    setState(() {
      _dragAnchorMinutes = null;
      _dragCurrentMinutes = null;
      _lastPointerDyInColumn = null;
    });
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

  @override
  Widget build(BuildContext context) {
    final dragPreview = _buildDragPreview();

    return SizedBox(
      height: widget.scheduleHeight,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onLongPressStart: _handleLongPressStart,
        onLongPressMoveUpdate: _handleLongPressMoveUpdate,
        onLongPressEnd: _handleLongPressEnd,
        onLongPressCancel: _handleLongPressCancel,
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
          color: event.isCourse ? event.color : event.color,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: event.isCourse ? const Color(0xFF64B5F6) : Colors.transparent,
            width: event.isCourse ? 1 : 0,
          )
      ),
      clipBehavior: Clip.hardEdge,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (event.isCourse) ...[
            Container(
              width: 2,
              decoration: const BoxDecoration(
                color: Color(0xFF1976D2),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(6),
                  bottomLeft: Radius.circular(6),
                ),
              ),
            ),
            const SizedBox(width: 3), // 縦線と講義の間隔
          ],

          Expanded(child:
          Text(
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
  Color(0xFFC8E6C9),
  Color(0xFFBBDEFB),
  Color(0xFFFFE0B2),
  Color(0xFFE1BEE7),
  Color(0xFFFFCDD2),
  Color(0xFFB2DFDB),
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
