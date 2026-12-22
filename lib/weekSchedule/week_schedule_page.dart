import 'dart:async';

import 'package:flutter_minimal_learning/tag/tag.dart';
import 'package:flutter_minimal_learning/task/task_utils.dart';
import 'package:flutter_minimal_learning/todo/add_task_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_minimal_learning/option/settings_api.dart';
import 'package:flutter_minimal_learning/task/task.dart';
import 'package:flutter_minimal_learning/weekSchedule/day_column.dart';
import 'package:flutter_minimal_learning/weekSchedule/week_schedule_drawer.dart';
import 'package:flutter_minimal_learning/weekSchedule/task_detail_dialog.dart';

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
  final Set<Tag> tags;
  final DateTime? sunday;
  final Future<void> Function(Task task) onTaskAdded;
  // final Future<void> Function(Task task) onTaskDeleted;
  // final Future<void> Function(Task task) onArchiveTasks;
  final Future<void> Function(Task task) onUpdateTasks;

  const WeekSchedulePage({
    super.key,
    required this.tasks,
    required this.tags,
    this.sunday,
    required this.onTaskAdded,
    // required this.onTaskDeleted,
    // required this.onArchiveTasks,
    required this.onUpdateTasks,
  });

  @override
  State<WeekSchedulePage> createState() => _WeekSchedulePageState();
}

class _WeekSchedulePageState extends State<WeekSchedulePage> with WidgetsBindingObserver {
  static const weekdays = ['日', '月', '火', '水', '木', '金', '土'];

  late final ScrollController _verticalScrollController;
  double? _lastViewportHeight;
  bool _hasAppliedInitialScroll = false;

  bool _isShowWeekend = true;// 読込完了前にbuild()してクラッシュするのを防ぐ為
  bool _isShowCompletedTask = false;
  bool _settingsLoaded = false;


  final Set<String> _selectedTags = <String>{};

  DateTime _currentTime = DateTime.now();
  Timer? _clockTimer;

  bool _isInitialScrollPending = false;

  @override
  void initState() {
    super.initState();
    _verticalScrollController = ScrollController();
    _loadSettings();

    WidgetsBinding.instance.addObserver(this);

    _clockTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) {
        if(mounted){
          setState(() {
            _currentTime = DateTime.now();
          });
        }
      },
    );
  }

  Future<void> _loadSettings() async {
    final showWeekend = await getShowWeekend();
    final showCompletedTask = await getShowCompletedTaskWeek();

    if (!mounted) return;

    setState(() {
      _isShowWeekend = showWeekend;
      _isShowCompletedTask = showCompletedTask;
      _settingsLoaded = true;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // フォアグラウンド復帰
      _clockTimer?.cancel();

      setState(() {
        _currentTime = DateTime.now();
      });
    }else if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden){
      // バックグラウンド移行
      _clockTimer?.cancel();
    }
  }


  @override
  void dispose() {
    _verticalScrollController.dispose();

    WidgetsBinding.instance.removeObserver(this);
    _clockTimer?.cancel();

    super.dispose();
  }

  /// レイアウト確定後に初期表示（8時）へスクロール位置を合わせる
  void _syncInitialScrollIfNeeded(double viewportHeight, double hourHeight) {
    if (_hasAppliedInitialScroll && _lastViewportHeight == viewportHeight) {
      return;
    }
    if(_isInitialScrollPending) return;

    _lastViewportHeight = viewportHeight;
    _isInitialScrollPending = true;

    final targetOffset = (_initialStartHour - _startHourLimit) * hourHeight;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_verticalScrollController.hasClients) {
        _isInitialScrollPending = false;
        return;
      }

      final position = _verticalScrollController.position;
      final clampedOffset = targetOffset
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();

      if ((position.pixels - clampedOffset).abs() > 0.5) {
        _verticalScrollController.jumpTo(clampedOffset);
      }

      _hasAppliedInitialScroll = true;
      _isInitialScrollPending = false;
    });
  }

  /// ドロワーでの表示設定の更新を受け付ける
  Future<void> _onShowWeekendChanged(bool value) async {
    // ① 画面上の状態を先に変更する
    setState(() {
      _isShowWeekend = value;
    });

    // ② SharedPreferencesに保存する
    await setShowWeekend(value);
  }

  // べた書きで実装済み
  // /// タスクの表示絞り込み
  // Future<void> _onTagSelected(Set<String> tags) async {
  //   // ① 画面上の状態を先に変更する
  //   setState(() {
  //     _selectedTags = tags;
  //   });
  //
  //   // ② SharedPreferencesに保存する
  //   // await setShowWeekend(value);
  // }

  /// ドロワーでの表示設定の更新を受け付ける
  Future<void> _onShowCompletedTaskChanged(bool value) async {
    // ① 画面上の状態を先に変更する
    setState(() {
      _isShowCompletedTask = value;
    });

    // ② SharedPreferencesに保存する
    await setShowCompletedTaskWeek(value);
  }

  @override
  Widget build(BuildContext context) {
    // 表示条件を足した時にここに反映させれば、一括で週間關係の全てに反映される
    List<Task> filteredTasks = widget.tasks
        .where((task) => _selectedTags.isEmpty || _selectedTags.any((tag) => task.hasTag(tag)))
        // .where((task) => !task.hasTag("memo"))// TODO: 強制的にメモを非表示にしてるのをなんとかする！
        .where((task) => _isShowCompletedTask ? true : !task.isCompleted)
        .toList();

    // 今週の日曜日を求める（DateTime.weekday: 月=1..日=7 なので日曜=0に変換）
    final today = DateTime.now();
    final sundayOffset = today.weekday % 7;
    final sunday = widget.sunday ?? DateTime(
      today.year,
      today.month,
      today.day - sundayOffset,
    );

    return Scaffold(
      endDrawer: WeekScheduleDrawer(
        tags: widget.tags,
        selectedTags: _selectedTags,
        isShowWeekend: _isShowWeekend,
        isSettingsLoaded: _settingsLoaded,
        onShowWeekendChange: _onShowWeekendChanged,
        onTagSelected: (tag) {
          setState(() {
            if(tag == null || tag.isEmpty) {
              _selectedTags.clear();
            }else if (_selectedTags.contains(tag)) {
              _selectedTags.remove(tag);
            }else {
              _selectedTags.add(tag);
            }
          });
        },
        isShowCompletedTask: _isShowCompletedTask,
        onShowCompletedTaskChange: _onShowCompletedTaskChanged,
      ),

      body: SafeArea(
        child: Column(
          children: [
            // 固定表示する曜日・日付ヘッダー（縦スクロールの邪魔をしないよう上部に固定）
            _buildDayHeader(sunday, today),

            // 時刻目盛り（0〜24時）と日〜土の7列を一緒に縦スクロールする領域
            Expanded(
              child: _buildScheduleViewport(filteredTasks, sunday),
            ),
          ],
        ),
      ),
    );
  }

  LayoutBuilder _buildScheduleViewport(List<Task> tasks, DateTime sunday) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportHeight = constraints.maxHeight;
        // 画面の高さを「初期表示で見せたい10時間分（8〜18時）」として1時間の高さを算出
        final hourHeight = viewportHeight / _initialVisibleHours;
        final scheduleHeight = hourHeight * _hours;
        final pixelsPerMinute = hourHeight / 60;

        _syncInitialScrollIfNeeded(viewportHeight, hourHeight);

        return SingleChildScrollView(
          controller: _verticalScrollController,
          // 線の間隔でスナップするスクロール
          physics: _IntervalSnapScrollPhysics(snapInterval: hourHeight),
          child: SizedBox(
            height: scheduleHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 左側の時刻目盛り（0時〜24時）
                _TimeRuler(
                  hourHeight: hourHeight,
                  scheduleHeight: scheduleHeight,
                  currentTime: _currentTime,
                  pixelsPerMinute: pixelsPerMinute,
                ),

                // 日〜土の7列
                _buildDayColumn(tasks, hourHeight, scheduleHeight, pixelsPerMinute, sunday),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDayHeader(DateTime sunday, DateTime today) {
    int startIndex = _isShowWeekend ? 0 : 1;
    int endIndex = _isShowWeekend ? weekdays.length : weekdays.length - 1;

    Color todayColor = Color(0xFFAFD4FF);

    return Row(
      children: [
        const SizedBox(width: _timeRulerWidth),
        for (int i = startIndex; i < endIndex; i++)
          Expanded(
            child: Container(
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: (sunday.add(Duration(days: i)).day == today.day)
                    ? todayColor : Color(0xFFF3F5F7),
                border: Border(
                  bottom: BorderSide(color: Color(0xFFD0D5DA)),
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
    );
  }

  Widget _buildDayColumn(
    List<Task> tasks,
    double hourHeight,
    double scheduleHeight,
    double pixelsPerMinute,
    DateTime sunday
  ) {
    int startIndex = _isShowWeekend ? 0 : 1;
    int endIndex = _isShowWeekend ? weekdays.length : weekdays.length - 1;

    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int dayIndex = startIndex; dayIndex < endIndex; dayIndex++)
            Expanded(
              child: DayColumn(
                events: getTasksForDate(
                  tasks,
                  sunday.add(Duration(days: dayIndex))
                ),
                hourHeight: hourHeight,
                scheduleHeight: scheduleHeight,
                pixelsPerMinute: pixelsPerMinute,
                startMinutesLimit: _startMinutesLimit,
                endMinutesLimit: _endMinutesLimit,
                hours: _hours,
                currentTime: _currentTime,
                onCreateEvent: (CreateEventDraft draft) {
                  final dayDate = sunday.add(Duration(days: dayIndex));

                  _navigateToAddTaskPage(dayDate, draft);
                },
                onEventTap: _showTaskDetails,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _navigateToAddTaskPage(DateTime date, CreateEventDraft draft) async {
    final baseDate = DateTime(date.year, date.month, date.day);

    final taskDraft = Task.draft(
      startTime: baseDate.add(
        Duration(minutes: draft.startMinutes),
      ),
      endTime: baseDate.add(
        Duration(minutes: draft.endMinutes),
      ),
    );

    final task = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddTaskPage(
          allTags: widget.tags,
          initialTask: taskDraft,
        ),
      ),
    );

    if (task == null || task.title.trim().isEmpty) {
      return;
    }

    await widget.onTaskAdded(task);
  }

  void _showTaskDetails(Task task) {
    showDialog(
      context: context,
      builder: (context) {
        return TaskDetailDialog(
          task: task,
          onUpdate: widget.onUpdateTasks,
        );
      },
    );
  }}


class _IntervalSnapScrollPhysics extends ScrollPhysics {
  /// スナップ間隔（線の間隔）（単位：ピクセル）
  final double snapInterval;

  const _IntervalSnapScrollPhysics({
    required this.snapInterval,
    super.parent,
  });

  @override
  _IntervalSnapScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return _IntervalSnapScrollPhysics(
      snapInterval: snapInterval,
      parent: buildParent(ancestor),
    );
  }

  // 設定値が変更された場合もPhysicsを更新する
  @override
  bool shouldUpdate(covariant _IntervalSnapScrollPhysics old) {
    return (snapInterval != old.snapInterval) || super.shouldUpdate(old);
  }

  // バネの設定
  // 1. バネの強さ（stiffness）を下げて、穏やかにスッと止まるように調整
  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
    mass: 1.0,
    stiffness: 500.0, // デフォルトより強め（数値を小さくするとさらにゆっくりになる）
    ratio: 1.0,    // 揺り戻し（ビヨンビヨン感）を抑える減衰率
  );


  /// スクロール位置とフリック速度から停止位置を計算
  /// 現在のスクロール位置と指を離した速度から、停止すべき「線の位置」を計算
  double _getTargetPixels(ScrollMetrics position, double velocity) {
    double page = (position.pixels - position.minScrollExtent) / snapInterval;

    final double targetPage;

    // 一定以上の速度でフリックした場合は、次の線（または前の線）へ進める
    if (velocity.abs() < minFlingVelocity) {
      // 通常のスクロール：最も近い目盛り
      targetPage = page.roundToDouble();
    } else if (velocity > 0) {
      // 下方向へのフリック：次の目盛り
      targetPage = page.floorToDouble() + 1;
    } else {
      // 上方向へのフリック：前の目盛り
      targetPage = page.ceilToDouble() - 1;
    }

    // 最も近い線のインデックスに丸めてピクセル位置を算出
    // final double target = page.roundToDouble() * snapInterval;
    final double target = position.minScrollExtent + targetPage * snapInterval;

    // スクロール範囲（0 〜 maxScrollExtent）を超えないように制限
    return target
        .clamp(position.minScrollExtent, position.maxScrollExtent)
        .toDouble();
  }

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    // スクロール範囲外への移動は親のPhysicsに任せる
    // すでにバウンド（オーバースクロール）している場合は標準の挙動に任せる
    if ((velocity <= 0.0 && position.pixels <= position.minScrollExtent) ||
        (velocity >= 0.0 && position.pixels >= position.maxScrollExtent)) {
      return super.createBallisticSimulation(position, velocity);
    }

    final Tolerance tolerance = toleranceFor(position);
    final double target = _getTargetPixels(position, velocity);

    // 目標位置との差が許容範囲内ならアニメーション不要
    // すでに目標位置にピタッと止まっている場合はアニメーション不要
    // if (target == position.pixels) {
    if ((target - position.pixels).abs() <= tolerance.distance) {
      return null;
    }

    // 目標の線に向かってバネのように吸いつくアニメーションを返す
    return ScrollSpringSimulation(
      spring,
      position.pixels,
      target,
      0.0,
      // velocity,
      tolerance: tolerance,
    );
  }

  @override
  bool get allowImplicitScrolling => false;
}


/// 左側の時刻目盛り（0時〜24時）
class _TimeRuler extends StatelessWidget {
  const _TimeRuler({
    required this.hourHeight,
    required this.scheduleHeight,
    required this.currentTime,
    required this.pixelsPerMinute,
  });

  final double hourHeight;
  final double scheduleHeight;
  final DateTime currentTime;
  final double pixelsPerMinute;

  Widget? _buildCurrentTime() {
    final now = currentTime;

    int endLimit = _endMinutesLimit;
    int startLimit = _startMinutesLimit;

    // 現在時刻を「分」に変換（秒も含めて滑らかに位置を計算）
    final currentMinutes = now.hour * 60 + now.minute + now.second / 60;

    // 表示範囲外なら描画しない
    if (currentMinutes < startLimit || currentMinutes >= endLimit) {
      return null;
    }

    final topBase = (currentMinutes - startLimit) * pixelsPerMinute;
    final top = (topBase * 2).round() / 2;

    return Positioned(
      top: top - 9,
      left: 0,
      right: 0,
      child: Text(
        "${now.minute}分",
        textAlign: TextAlign.right,
        style: TextStyle(
          fontSize: 10,
          color: Colors.red,
          backgroundColor: Colors.white.withValues(alpha: 0.5),
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    var currentTime = _buildCurrentTime();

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

          ?currentTime,
        ],
      ),
    );
  }
}