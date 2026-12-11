
import 'package:material_ui/material_ui.dart';

import 'package:flutter_minimal_learning/task/task.dart';
import 'package:flutter_minimal_learning/timetable/course_edit_dialog.dart';
import 'package:flutter_minimal_learning/timetable/timetable_drawer.dart';

enum ScheduleView {
  day,
  week,
}

class TimetablePage extends StatefulWidget {
  final List<Task> tasks;
  final Future<void> Function(Task task) onTaskAdded;
  final Future<void> Function(Task task) onTaskUpdated;
  final Future<void> Function(Task task) onTaskDeleted;

  const TimetablePage({
    super.key,
    required this.tasks,
    required this.onTaskAdded,
    required this.onTaskUpdated,
    required this.onTaskDeleted,
  });

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  static const weekdays = ['月', '火', '水', '木', '金'];
  ScheduleView _viewMode = ScheduleView.week;
  int _selectedDay = 0;

  // 各時限の開始・終了時刻
  static const periodTimes = [
    [8, 50, 10, 20],
    [10, 30, 12, 0],
    [12, 50, 14, 20],
    [14, 30, 16, 0],
    [16, 10, 17, 40],
  ];

  // 指定した曜日・時限の講義を取得する
  List<Task> getCoursesAt(int period, int day) {
    return widget.tasks
        .where((task) =>
          task.hasTag('AutoSet-course')
          && task.startTime.weekday == day + 1
          && task.details['period'] == (period + 1).toString()
        ).toList();
  }

  // 指定した曜日の講義を取得する
  List<Task> getDayCoursesAt(int day) {
    return widget.tasks
      .where((task) =>
        task.hasTag('course')
        && task.startTime.weekday == day + 1
      ).toList();
  }

  Future<void> editCell(int period, int day) async {
    final courses = getCoursesAt(period, day);

    // 現状は1セルにつき1講義を想定する
    final existingTask = courses.isEmpty ? null : courses.first;

    final controller = TextEditingController(
      text: existingTask?.title ?? '',
    );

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
            child: CourseEditDialog(
              title: existingTask?.title ?? '',
              weekday: weekdays[day],
              period: period,
            ),
          ),
        );
      },
    );

    controller.dispose();

    // キャンセルなら変更しない
    if (result == null) return;

    final title = result.trim();

    // 空欄なら既存の講義を削除
    if (title.isEmpty) {
      for (final task in courses) {
        await widget.onTaskDeleted(task);
      }
      return;
    }

    // 既存講義があれば名称を更新
    if (existingTask != null) {
      // existingTask.title = title;
      // existingTask.updatedAt = DateTime.now();
      final newTask = existingTask.copyWith(
        title: title,
        updatedAt: DateTime.now(),
      );

      await widget.onTaskUpdated(newTask);
      return;
    }

    // 空のセルなら新しい講義を作成
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // 今週の指定曜日の日付を求める
    final date = today.add(
      Duration(days: day + 1 - now.weekday),
    );

    final time = periodTimes[period];

    final task = Task.draft(
      // id: 'course_${now.microsecondsSinceEpoch}',
      title: title,
      startTime: DateTime(
        date.year,
        date.month,
        date.day,
        time[0],
        time[1],
      ),
      endTime: DateTime(
        date.year,
        date.month,
        date.day,
        time[2],
        time[3],
      ),
      tags: {'AutoSet-course'},
      details: {
        'weekday': (day + 1).toString(),
        'period': (period + 1).toString(),
      },
      recurrence: 'weekly',
    );

    await widget.onTaskAdded(task);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,

      endDrawer: TimetableDrawer(),

      body: applyLayout(
        Column(children: [
          wrapInfinitySizedBox(_scheduleHeader()),

          if(_viewMode == ScheduleView.day) wrapInfinitySizedBox(_viewModeSelector()),

          Expanded(
            child: (_viewMode == ScheduleView.week)
              ? _weeklyView() : _dailyView(_selectedDay),
          ),
        ],),
        [
          (child) => Padding(padding: const EdgeInsets.all(8), child: child),
          (child) => SafeArea(child: child),
        ]
      ),
    );
  }

  Widget applyLayout(Widget child, List<Widget Function(Widget)> wrappers) {
    for (final wrapper in wrappers.reversed) {
      child = wrapper(child);
    }
    return child;
  }

  Widget wrapInfinitySizedBox(Widget child) {
    return SizedBox(
      width: double.infinity,
      child: child,
    );
  }

  // String _minToStr(int minute){
  //   return "$minute".padRight(2, "0");
  // }

  Widget _fiveByFive(){
    return applyLayout(
      _createTimetable(),
      [
        (child) => Expanded(child: child),
        (child) => Align(alignment: Alignment.topCenter, child: child),
        (child) => FractionallySizedBox(heightFactor: 0.8, widthFactor: 1, child: child),
      ]
    );
  }

  Widget _createTimetable(){
    return Column(children: [
      for (int period = 0; period < 5; period++)
        Expanded(
          child: Row(
            children: [
              applyLayout(
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    // Text("${periodTimes[period][0]}:${_minToStr(periodTimes[period][1])}"),
                    Text("${period+1}限"),
                    // Text("${periodTimes[period][2]}:${_minToStr(periodTimes[period][3])}"),
                  ]
                ),
                [
                  (child) => Center(child: child),
                  // (child) => SizedBox(width: 35, child: child),
                ]
              ),

              for (int day = 0; day < 5; day++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: InkWell(
                      onTap: () => editCell(period, day),
                      borderRadius: BorderRadius.circular(8),
                      child: _createCell(period, day),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Container _createCell(int period, int day) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: getCoursesAt(period, day).isEmpty ? Colors.grey.shade100 : Colors.lightBlue.shade100,
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        getCoursesAt(period, day)
            .map((task) => task.title)
            .join('\n'),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  SizedBox _weeklyHeader() {
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          const SizedBox(width: 28),

          for (final day in weekdays)
            Expanded(
              child: Center(
                child: Text(day, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
        ],
      ),
    );
  }


  Widget _weeklyView() {
    return Column(children: [
      _weeklyHeader(),
      _fiveByFive(),
    ],);
  }

  Widget _scheduleHeader() {
    return SegmentedButton<ScheduleView>(
      segments: const [
        ButtonSegment(value: ScheduleView.day, label: Text('1日'),),
        ButtonSegment(value: ScheduleView.week, label: Text('1週間'),),
      ],
      selected: {_viewMode},
      onSelectionChanged: (selected) {
        setState(() {
          _viewMode = selected.first;
        });
      },
    );
  }

  Widget _viewModeSelector() {

    return SegmentedButton<int>(
      segments: const [
        ButtonSegment(value: 0, label: Text('月')),
        ButtonSegment(value: 1, label: Text('火')),
        ButtonSegment(value: 2, label: Text('水')),
        ButtonSegment(value: 3, label: Text('木')),
        ButtonSegment(value: 4, label: Text('金')),
      ],

      selected: {_selectedDay},
      onSelectionChanged: (selected) {
        setState(() {
          _selectedDay = selected.first;
        });
      },
    );
  }

  Widget _dailyView(int day) {
    return Column(children: [
      for (int period = 0; period < 5; period++)
        Expanded(child: _dailyPeriodRow(period, day))
    ],);
  }

  Widget _dailyPeriodRow(int period, int day) {
    final courses = getCoursesAt(period, day);
    final course = courses.isEmpty ? null : courses.first;

    return InkWell(
      onTap: () => editCell(period, day),

      child: Row(children: [
        Text("${period + 1}限"),

        const VerticalDivider(
          color: Colors.grey, // 線の色
          thickness: 1,       // 線の太さ
          width: 20,          // 線を含めた左右の余白幅
          indent: 4,          // 上側の余白
          endIndent: 4,       // 下側の余白
        ),

        Expanded(child: Text(course?.title ?? "空きコマ"))
      ],),
    );
  }
}

