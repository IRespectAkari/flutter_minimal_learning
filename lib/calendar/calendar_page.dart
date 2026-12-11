
import 'package:flutter_minimal_learning/option/settings_api.dart';
import 'package:flutter_minimal_learning/tag/tag.dart';
import 'package:flutter_minimal_learning/task/task_utils.dart';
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

  // todo: ドロワーから各種表示設定を切替可能にしたい
  bool _settingsLoaded = false;
  // 講義を表示するか
  bool _isShowCourse = true;
  // 完了タスクを表示するか
  bool _isShowCompletedTask = false;

  final Set<String> selectedTags = <String>{};


  @override
  void initState() {
    super.initState();

    _baseSunday = CalendarMonthData.sundayOf(DateTime.now());

    _scrollController = ScrollController(
      initialScrollOffset: (_baseIndex - 2) * _cellHeight,
      // 今日が画面の中央に来るために、今日の上に「2/* 4 */」週分表示する
    );

    _scrollController.addListener(_updateDisplayedMonth);

    _loadSettings();

    // 初回レイアウト完了後にも表示年月を更新する
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _updateDisplayedMonth();
      }
    });
  }

  Future<void> _loadSettings() async {
    final showCompletedTask = await getShowCompletedTask_cal();
    final showCourse = await getShowCourse();

    if (!mounted) return;

    setState(() {
      _isShowCompletedTask = showCompletedTask;
      _isShowCourse = showCourse;
      _settingsLoaded = true;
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
              monthLabelColor: const Color(0x59A6A6A6),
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

    final List<Task> todaysTask = getCalendarTasksForDate(widget.tasks, date);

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

    debugPrint(result);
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
              ...getCalendarTasksForDate(widget.tasks, date)
                .map((task) => _buildTaskContainer(task)),
            ],
          ),
        ),
      ),
    );
  }

  Container _buildTaskContainer(Task task) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1),
      padding: const EdgeInsets.symmetric(
        horizontal: 3,
        vertical: 1,
      ),
      decoration: BoxDecoration(
        color: task.isAllDay ? Colors.lightBlueAccent.withValues(alpha: 0.25) : null,
        border: Border.all(
          color: task.isAllDay ? Colors.lightBlueAccent : Colors.grey,
          width: 0.8,
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        task.title,
        maxLines: 1,
        overflow: TextOverflow.clip,
        style: TextStyle(
          fontSize: 12,
          height: 1.3,
          // color: task.isAllDay ? Colors.white70 : Colors.black87,
          color: Colors.black87,
        ),
      ),
    );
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
      endDrawer: CalendarDrawer(
        tags: widget.tags,
        onTagSelected: (tag) {
          setState(() {
            if(tag == null || tag.isEmpty) {
              selectedTags.clear();
            }else if (selectedTags.contains(tag)) {
              selectedTags.remove(tag);
            }else {
              selectedTags.add(tag);
            }
          });
        },
        selectedTags: selectedTags,
        isSettingsLoaded: _settingsLoaded,
        isShowCompletedTask: _isShowCompletedTask,
        onShowCompletedTask: _onShowCompletedTaskChanged,
        isShowCourse: _isShowCourse,
        onShowCourse: _onShowCourse,
      ),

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

  List<Task> getCalendarTasksForDate(List<Task> tasks, DateTime date) {
    return getTasksForDate(tasks, date)
        .where((task) => selectedTags.isEmpty || selectedTags.any((tag) => task.hasTag(tag)))
        .where((task) => _isShowCourse ? true : !task.hasTag("course"))
        .where((task) => _isShowCompletedTask ? true : !task.isCompleted)
        .toList();
  }

  /// ドロワーでの表示設定の更新を受け付ける
  Future<void> _onShowCompletedTaskChanged(bool value) async {
    // ① 画面上の状態を先に変更する
    setState(() {
      _isShowCompletedTask = value;
    });

    // ② SharedPreferencesに保存する
    await setShowCompletedTask_cal(value);
  }

  /// ドロワーでの表示設定の更新を受け付ける
  Future<void> _onShowCourse(bool value) async {
    debugPrint(_isShowCourse ? "t" : "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa");
    // ① 画面上の状態を先に変更する
    setState(() {
      _isShowCourse = value;
    });

    // ② SharedPreferencesに保存する
    await setShowCourse(value);
  }}
