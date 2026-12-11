
import 'package:flutter_minimal_learning/tag/tag.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_minimal_learning/calendar/calendar_drawer.dart';
import 'package:flutter_minimal_learning/task/task.dart';

import 'package:flutter_minimal_learning/calendar/calendar_grid_painter.dart';
import 'package:flutter_minimal_learning/calendar/calendar_month_data.dart';

class CalendarPage extends StatefulWidget {
  final List<Task> tasks;
  final Set<Tag> tags;
  final ValueChanged<DateTime>? onDisplayedMonthChanged;
  final ValueChanged<DateTime> onWeekSelected;
  final void Function(DateTime, String) onDateTapped;

  const CalendarPage({
    super.key,
    required this.tasks,
    required this.tags,
    this.onDisplayedMonthChanged,
    required this.onWeekSelected,
    required this.onDateTapped,
  });

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  static const double _cellHeight = 107;// カレンダー上の1日のセルの高さ
  static const int _baseIndex = 100000;

  late final DateTime _baseSunday;
  late final ScrollController _scrollController;

  // Stateに最後に通知した年月を保持
  DateTime? _lastReportedMonth;

  static const _weekdays = ['日', '月', '火', '水', '木', '金', '土'];

  bool _isCourseShow = true;

  @override
  void initState() {
    super.initState();

    _baseSunday = CalendarMonthData.sundayOf(DateTime.now());

    _scrollController = ScrollController(
      initialScrollOffset: (_baseIndex - 2) * _cellHeight,
      // 今日が画面の中央に来るために、今日の上に「2/* 4 */」週分表示する
    );

    _scrollController.addListener(_updateDisplayedMonth);

    // 初回レイアウト完了後にも表示年月を更新する
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateDisplayedMonth();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Widget _buildWeekdayHeader() {
    return Row(
      children: [
        for (final weekday in _weekdays)
          Expanded(
            child: SizedBox(
              height: 28,
              child: Center(
                child: Text(
                  weekday,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildWeek(int index) {
    final weekOffset = index - _baseIndex;
    final weekStart = CalendarMonthData.weekStartAt(
      _baseSunday,
      weekOffset,
    );

    return SizedBox(
      height: _cellHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: CalendarGridPainter(
              weekStart: weekStart,
              cellHeight: _cellHeight,
              lineColor: const Color(0xFF555568),
              monthBoundaryColor: const Color(0xFF7A7A7A),
              monthLabelColor: const Color(0xFFA6A6A6),
              // 下はダークモード用に残しておく
              // monthBoundaryColor: const Color(0xFFD6A52B),
              // monthLabelColor: const Color(0xFFD6A52B),
            ),
          ),

          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < 7; i++)
                Expanded(
                  child: _buildDayCell(weekStart.add(Duration(days: i)), i),
                ),
            ],
          ),
        ],
      ),
    );
  }
  // ---
  // calendarの日をタップした時に詳細表示する関数
  Future<String?> _onDateTappedInCalendar(DateTime date) async {
    debugPrint("calendar_page: 日付をタップしたよ$date");

    final List<Task> todaysTask = _getTasksForDate2(date);

    final result = await showDialog<String>(
      context: context,
      useSafeArea: true,
      builder: (context) {
        return MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: Transform.translate(
            offset: Offset(
              0,
              -MediaQuery.sizeOf(context).height * 0.1,
            ),
            child: AlertDialog(
              title: Text('${date.month}月${date.day}日 の予定'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: todaysTask.length,
                    itemBuilder: (context, index){
                      List<String>? tags = todaysTask[index].tags
                          .map((key) => widget.tags.where((t) => t.id == key).toList())
                          .whereType<String>()
                          .toList();

                      // .map((entry) => Tag(id: entry.key, title: entry.value))

                      return ListTile(
                        title: Text(todaysTask[index].title),
                        subtitle: Text(tags.toString()),
                      );
                    }
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('キャンセル'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, /* controller.text */),
                  child: const Text('保存'),
                ),
              ],
            ),
          ),
        );
      },
    );

    debugPrint(await result);
    return result;
  }

  // ---
  Widget _buildDayCell(DateTime date, int i) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          String? result = await _onDateTappedInCalendar(date);
          if (result == null) return;

          widget.onDateTapped(date, result);
        },
        child: Padding(
          padding: const EdgeInsets.only(top: 3, right: 3, left: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 日付は従来どおり右上に表示
              Align(
                alignment: Alignment.topRight,
                child: Text(
                  '${date.day}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: (i == 0 || i == 6) ? FontWeight.bold : FontWeight.w400,
                    color: i == 0 ? Colors.redAccent
                        : i == 6 ? const Color(0xFF313AFF)
                        : Colors.black,
                    // 以下はダークモード用に残しておく
                    // color: i == 0
                    //     ? Colors.redAccent : i == 6
                    //     ? Colors.lightBlueAccent : Colors.white,
                  ),
                ),
              ),

              // その日の予定を表示
            ..._getTasksForDate2(date).map((task) {
                return Container(
                  margin: const EdgeInsets.symmetric(vertical: 1),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: task.isAllDay
                          ? Colors.blue
                          : Colors.grey,
                      width: task.isAllDay ? 1.5 : 0.8,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    task.title,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.3,
                      color: Colors.black87,
                    ),
                  ),
                );
              }),
              // // その日の予定を表示
              // ..._getTasksForDate2(date)
              //     .map((task) => Text(
              //       task.title,
              //       maxLines: 1,
              //       overflow: TextOverflow.clip,
              //       style: const TextStyle(
              //         fontSize: 12,
              //         height: 1.3,
              //         color: Colors.black87,
              //       ),
              //     ),
              // ),
            ],
          ),
        ),
      ),
    );
  }

  // (開始日が一致 || (毎週繰り返し && 曜日が一致))するTaskを返す
  List<Task> _getTasksForDate2(DateTime date) {
    return widget.tasks
        .where((task) {
          final isSameDate = task.startTime.year == date.year &&
              task.startTime.month == date.month &&
              task.startTime.day == date.day;
          final isWeekly =
              task.recurrence == "weekly" &&
              task.startTime.weekday == date.weekday;

          return isSameDate || isWeekly;
        })
        .where((task) => _isCourseShow ? true : !task.hasTag('course'))
        .toList()
      ..sort((a, b) {
        final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
        final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
        return aMinutes.compareTo(bMinutes);
      });
  }

  // 開始日が一致するTask（講義を除く）を表示
  List<Task> _getTasksForDate(DateTime date) {
    return widget.tasks.where((task) {
      // まずは開始日が一致する予定だけを表示する。
      return task.startTime.year == date.year &&
          task.startTime.month == date.month &&
          task.startTime.day == date.day;
    })
    .where((task) => _isCourseShow ? true : !task.hasTag('course'))
    .toList()
    ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  // 年月を更新するメソッド
  void _updateDisplayedMonth() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    // 画面中央のスクロール座標
    final centerOffset =
        position.pixels + position.viewportDimension / 2;

    // itemExtent が _cellHeight なので、スクロール位置をセルの高さで割れば、画面中央にある週のインデックスを求められます。
    // さらに、既存の _buildWeek() と同じ方法で週の開始日を取得できます。

    // 画面中央にある週のインデックス
    final weekIndex = (centerOffset / _cellHeight).floor();

    final weekOffset = weekIndex - _baseIndex;

    final weekStart = CalendarMonthData.weekStartAt(
      _baseSunday,
      weekOffset,
    );

    // 週の中央（水曜日）を基準に年月を判定
    final centerDate = weekStart.add(const Duration(days: 3));

    final newMonth = DateTime(
      centerDate.year,
      centerDate.month,
    );

    // 前回と同じ年月なら通知しない
    if (_lastReportedMonth?.year == newMonth.year &&
        _lastReportedMonth?.month == newMonth.month) {
      return;
    }

    _lastReportedMonth = newMonth;

    // MainPageに年月を通知
    widget.onDisplayedMonthChanged?.call(newMonth);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      endDrawer: CalendarDrawer(),

      body: SafeArea(
        left: false,
        right: false,
        child: Column(
          children: [
            _buildWeekdayHeader(),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.zero,
                itemExtent: _cellHeight,
                itemBuilder: (context, index) => _buildWeek(index),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
