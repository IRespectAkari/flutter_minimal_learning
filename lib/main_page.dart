import 'package:flutter_minimal_learning/calendar/calendar_month_data.dart';
import 'package:flutter_minimal_learning/option/page_scroll_settings.dart';
import 'package:flutter_minimal_learning/tag/tag.dart';
import 'package:flutter_minimal_learning/tag/tag_data.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_minimal_learning/radialAction/radial_action.dart';
import 'package:flutter_minimal_learning/radialAction/radial_action_button.dart';

import 'package:flutter_minimal_learning/task/task.dart';
import 'package:flutter_minimal_learning/task/task_data.dart';
import 'package:flutter_minimal_learning/task/task_database.dart';
import 'package:flutter_minimal_learning/todo/add_task_page.dart';

import 'package:flutter_minimal_learning/todo/todo_page.dart';

import 'package:flutter_minimal_learning/weekSchedule/week_schedule_page.dart';
import 'package:flutter_minimal_learning/timetable/timetable_page.dart';
import 'package:flutter_minimal_learning/calendar/calendar_page.dart';
import 'package:flutter_minimal_learning/option/option_page.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

enum AppPage {
  calendar("カレンダー", Icons.calendar_month),
  weekSchedule("週間スケジュール", Icons.calendar_view_week),
  timetable("時間割", Icons.grid_view),
  todo("タスク", Icons.checklist);
  // settings("設定", Icons.settings);

  final String title;
  final IconData icon;

  const AppPage(this.title, this.icon);
}

class _MainPageState extends State<MainPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _isAnimatingByTap = false;
  AppPage _selectedPage = AppPage.calendar;
  DateTime _selectedWeekStart = CalendarMonthData.sundayOf(DateTime.now());

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // BottomNavigationBarタップ時の処理
  Future<void> _onBottomNavTapped(int index) async {
    setState(() {
      _currentIndex = index;
      _isAnimatingByTap = true;
      _selectedPage = AppPage.values[index];
    });

    await _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );

    _isAnimatingByTap = false;
  }


  final Set<Tag> _defaultTags = defaultTags;
  // final Map<String, String> _defaultTags = const {
  //   'private': "プライベート",
  //   'shopping': "買い物",
  //   'study': "勉強",
  //   'part-time': "バイト",
  //   'work': "課題",
  //   'club': "サークル",
  //   'memo': "メモ",
  //   "course": "講義",
  // };
  final List<String> _defaultDropdownlist = const ["1年後期", "2年前期", "2年後期"];


  List<Task> _tasks = [];
  Set<Tag> _tags = {};
  bool _isLoading = true;
  List<RadialAction> _radialActionsList = [];
  String? _error;

  List<String> _dropdownList = [];
  // late String _selectedTerm = _dropdownList[0];
  late String _selectedTerm = "";
  late DateTime _displayedMonth;// MainPage側に年月を保持する変数

  @override
  void initState() {
    super.initState();
    _loadByDatabase();
  }

  // --------------------------------------------------------------------

  // SQLiteを初期化し、タスクを読み込む
  Future<void> _loadByDatabase() async {
    try {
      final database = TaskDatabase.instance;

      // 初回起動時だけ初期データを登録
      await database.initializeWithInitialTasks(initialTasks);

      // SQLiteから現在のタスク一覧を取得
      final loadedTasks = await database.getTasks();

      if (!mounted) return;

      setState(() {
        _tasks = loadedTasks;
        _tags = _defaultTags;
        _dropdownList = _defaultDropdownlist;
        _selectedTerm = _dropdownList[0];
        _isLoading = false;
        final now = DateTime.now();
        _displayedMonth = DateTime(now.year, now.month);
        _radialActionsList = [
          // 左：終日タスク
          RadialAction(
            label: "終日",
            icon: Icons.today,
            // offset: const Offset(-96, 0),
            offset: const Offset(-146, 0),
            onSelected: _createAddTaskHandler(
              draftTask: Task.draft(isAllDay: true),
            ),
          ),

          // 左上：課題タグ付きタスク
          RadialAction(
            label: '課題',
            icon: Icons.assignment_outlined,
            // offset: const Offset(-68, -68),
            offset: const Offset(-103, -103),
            onSelected: _createAddTaskHandler(
              draftTask: Task.draft(tags: {'study'}),
            ),
          ),

          // 上：緊急タグ付きタスク
          RadialAction(
            label: '仕事',
            // icon: Icons.priority_high,
            icon: Icons.work,
            // offset: const Offset(0, -96),
            offset: const Offset(0, -146),
            onSelected: _createAddTaskHandler(
              draftTask: Task.draft(tags: {'work'}),
            ),
          ),

          // 上の左上：メモ
          RadialAction(
            label: 'メモ',
            // icon: Icons.priority_high,
            icon: Icons.post_add,
            // offset: const Offset(0, -96),
            offset: const Offset(-76, -211),
            onSelected: _createAddTaskHandler(
              draftTask: Task.draft(
                tags: {'memo'},
                status: TaskStatus.completed,
                startTime: DateTime.now(),
                endTime: DateTime.now(),
              ),
            ),
          ),
        ];
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  // タスク追加
  Future<void> _addTask(Task task) async {
    await TaskDatabase.instance.insertTask(task);

    if (!mounted) return;
    setState(() {
      _tasks.add(task);
      _tasks.sort((a, b) => a.startTime.compareTo(b.startTime));
    });
  }

  // タスク更新
  Future<void> _updateTask(Task updatedTask) async {
    await TaskDatabase.instance.updateTask(updatedTask);

    if (!mounted) return;
    setState(() {
      // Taskは既存オブジェクトを更新しているため、
      // setStateによって各画面を再描画する。
      final index = _tasks.indexWhere((task) => task.id == updatedTask.id);
      if (index != -1){
        _tasks[index] = updatedTask;
        _tasks.sort((a, b) => a.startTime.compareTo(b.startTime));
      }
    });
  }

  // タスク削除
  Future<void> _deleteTask(Task task) async {
    await TaskDatabase.instance.deleteTask(task.id);

    if (!mounted) return;
    setState(() {
      _tasks.removeWhere((t) => t.id == task.id);
    });
  }

  // DBリセット
  Future<void> _resetDatabase() async {
    await TaskDatabase.instance.resetDatabase();

    final loadedTasks = await TaskDatabase.instance.getTasks();

    if (!mounted) return;

    setState(() {
      _tasks = loadedTasks;
    });
  }

  // アーカイブ化
  Future<void> _archiveTasks(List<Task> tasks) async {
    final archivedAt = DateTime.now();

    // DBを更新
    await TaskDatabase.instance.archiveTasks(tasks, archivedAt);

    if (!mounted) return;

    // 画面上のデータも更新
    final archivedIds = tasks.map((task) => task.id).toSet();

    setState(() {
      _tasks = _tasks.map((task) {
        if (archivedIds.contains(task.id)) {
          return task.copyWith(archivedAt: archivedAt);
        }

        return task;
      }).toList();
    });
  }

  // 通常表示するタスク
  List<Task> get _workingTasks {
    return _tasks
        .where((task) => task.archivedAt == null)
        .toList();
  }

  // // アーカイブ済みタスク
  // List<Task> get _archivedTasks {
  //   return _tasks
  //       .where((task) => task.archivedAt != null)
  //       .toList();
  // }

  // --------------------------------------------------------------------

  // 初期データ読み込み
  Future<bool> _loadInitialData() async {
    final inserted = await TaskDatabase.instance.loadInitialTasks(
      initialTasks,
    );

    final loadedTasks = await TaskDatabase.instance.getTasks();

    if (!mounted) return inserted;

    setState(() {
      _tasks = loadedTasks;
    });

    return inserted;
  }

  // 年月を受け取るメソッド
  void _onDisplayedMonthChanged(DateTime month) {
    if (_displayedMonth.year == month.year &&
        _displayedMonth.month == month.month) {
      return;
    }

    setState(() {
      _displayedMonth = month;
    });
  }

  // 時間割の上部ドロップダウンメニューの自動生成関数
  List<DropdownMenuItem<String>> createDropdownItems(List<String> values) {
    return values.map((value) => DropdownMenuItem<String>(
      value: value,
      child: Text(value),
    )).toList();
  }

  Widget _buildPageHeader(AppPage selectedPage) {
    return switch (selectedPage) {
      AppPage.weekSchedule => Text(selectedPage.title),

      AppPage.todo => Row(children: [
        Text(selectedPage.title),
        // todo: hasTag("course")を1か所にまとめる
        Text("（${_workingTasks.where((task) => !task.hasTag('course')).length}）"),
      ],),

      AppPage.timetable => DropdownButton<String>(
          value: _selectedTerm,
          items: createDropdownItems(_dropdownList),
          onChanged: (value) {
            if (value == null) return;
            setState(() => _selectedTerm = value);
          },
        ),

      AppPage.calendar => Text('${_displayedMonth.year}年${_displayedMonth.month}月',),

    };
  }

  // AppPageに応じたページを返す
  Widget buildPage(AppPage page) {
    return switch (page) {
      AppPage.todo => TodoPage(
          tasks: _workingTasks,
          tags: {
            for (final t in _tags) t.id: t.title,
          },
          // mainPageController: _pageController,
          onTaskAdded: _addTask,
          onTaskUpdated: _updateTask,
          onTaskDeleted: _deleteTask,
          onArchiveTasks: _archiveTasks,
        ),

      AppPage.weekSchedule => WeekSchedulePage(
        tasks: _workingTasks,
        tags: {
          for (final t in _tags) t.id: t.title,
        },
        sunday: _selectedWeekStart,
      ),

      AppPage.timetable => TimetablePage(
          tasks: _workingTasks,
          onTaskAdded: _addTask,
          onTaskUpdated: _updateTask,
          onTaskDeleted: _deleteTask,
        ),

      // AppPage.settings => Timetable2Page(tasks: _workingTasks),
      AppPage.calendar => CalendarPage(
        tasks: _workingTasks,
        onDisplayedMonthChanged: _onDisplayedMonthChanged,
        onWeekSelected: _openWeekSchedule,
        onDateTapped: _onDateTapped,
      ),
    };
  }

  // calendarからweek_scheduleへ飛ぶための関数
  Future<void> _openWeekSchedule(DateTime day) async {
    setState(() {
      _currentIndex = AppPage.weekSchedule.index;
      _selectedPage = AppPage.weekSchedule;
      _selectedWeekStart = CalendarMonthData.sundayOf(day);
    });

    await _pageController.animateToPage(
      AppPage.weekSchedule.index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeIn,
    );

    _isAnimatingByTap = false;
  }

  // calendarの日をタップした時に詳細表示する関数
  Future<void> _onDateTapped(DateTime date) async {
    debugPrint("日付をタップしたよ$date");

    final List<Task> todaysTask = _workingTasks.where((task) {
      DateTime start = DateTime(
        task.startTime.year,
        task.startTime.month,
        task.startTime.day
      );
      DateTime target = DateTime(
        date.year,
        date.month,
        date.day
      );

      return start.isAtSameMomentAs(target);
    }).toList();

    final result = showDialog<String>(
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
                        .map((key) => _tags.where((t) => t.id == key).toList())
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
  }


  Future<void> Function(BuildContext) _createAddTaskHandler({Task? draftTask}) {
    return (context) async {
      final task = await Navigator.push<Task>(
        context,
        MaterialPageRoute(
          builder: (_) => AddTaskPage(
            allTags: _tags,
            initialTask: draftTask,
          ),
        ),
      );

      if (task == null || task.title.trim().isEmpty) {
        return;
      }

      await _addTask(task);
    };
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

    if (_error != null) {
      return Scaffold(
        body: Center(
          child: Text('タスクの読み込みに失敗しました。\n$_error'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        // leading: IconButton(onPressed: ()=>{}, icon: const Icon(Icons.menu)),
        title: _buildPageHeader(_selectedPage),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                // MaterialPageRoute(builder: (context) => OptionPage())
                MaterialPageRoute(
                  builder: (context) => OptionPage(
                    onResetDatabase: _resetDatabase,
                    onLoadInitialData: _loadInitialData,
                  ),
                )
              );
            }
          )
        ],
        centerTitle: _selectedPage == AppPage.timetable,
      ),


      drawer: Drawer(
        elevation: 16,
        child: Container(
          color: Colors.redAccent,
          child: ListView(
            children: <Widget>[
              DrawerHeader(child: Text("へっだぁ")),
              ListTile(title: Text("めにゅーで開いた時"), onTap: ()=>Navigator.pop(context),),
              ListTile(title: Text("ぼたんで開いた時"), onTap: ()=>Navigator.pop(context),),
              UserAccountsDrawerHeader(accountName: Text("大空あかり"), accountEmail: Text("z2251503@std.kiis.ac.jp"))
            ],
          ),
        ),
      ),

      // 画面端からスワイプでドロワーが開く幅（論理ピクセル）
      // 35～50程度がスマホでの0.5～1cmに相当
      // drawerEdgeDragWidth: 40.0,

      body: ValueListenableBuilder<PageScrollSettings>(
        valueListenable: pageScrollSettings,
        builder: (context, settings, child) {
          return PageView(
            physics: FastPageScrollPhysics(
              mass: settings.mass,
              stiffness: settings.stiffness,
              ratio: settings.ratio,
            ),

            controller: _pageController,
            onPageChanged: (index) {
              if (!_isAnimatingByTap) {
                setState(() {
                  _currentIndex = index;
                  _selectedPage = AppPage.values[index];

                });
              }
            },
            children: AppPage.values.map((page) => buildPage(page)).toList(),
          );
        },
      ),

      // body: PageView(
      //   physics: const FastPageScrollPhysics(),
      //
      //   controller: _pageController,
      //   onPageChanged: (index) {
      //     if (!_isAnimatingByTap) {
      //       setState(() {
      //         _currentIndex = index;
      //         _selectedPage = AppPage.values[index];
      //
      //       });
      //     }
      //   },
      //   children: AppPage.values.map((page) => buildPage(page)).toList(),
      // ),

      // 下部のナビゲーションバー
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onBottomNavTapped,
        unselectedItemColor: Colors.black54,
        selectedItemColor: Colors.lightBlue,
        items: AppPage.values.map((page) =>
          BottomNavigationBarItem(icon: Icon(page.icon), label: page.title)
        ).toList(),
      ),


      // body: buildPage(_selectedPage),
      // resizeToAvoidBottomInset: false,

      // bottomNavigationBar: BottomNavigationBar(
      //   currentIndex: _selectedPage.index,
      //   onTap: (index) => setState((){ _selectedPage = AppPage.values[index]; }),
      //   items: AppPage.values.map((page) {
      //     return BottomNavigationBarItem(
      //       icon: Icon(page.icon),
      //       label: page.title,
      //     );
      //   }).toList(),
      //
      //   selectedItemColor: Colors.blue,
      // ),

      backgroundColor: Colors.blueGrey,

      floatingActionButton: (_selectedPage == AppPage.weekSchedule) ?
        null : RadialActionButton(
                 onTap: _createAddTaskHandler(),
                 actions: _radialActionsList,
               ),
    );
  }
}


class FastPageScrollPhysics extends PageScrollPhysics {
  const FastPageScrollPhysics({
    super.parent,
    this.mass = 0.5,
    this.stiffness = 1000.0,
    this.ratio = 1.0,
  });

  final double mass;
  final double stiffness;
  final double ratio;

  @override
  FastPageScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return FastPageScrollPhysics(
      parent: buildParent(ancestor),
      mass: mass,
      stiffness: stiffness,
      ratio: ratio,
    );
  }

  @override
  SpringDescription get spring {
    return SpringDescription.withDampingRatio(
      mass: mass,
      stiffness: stiffness,
      ratio: ratio,
    );
  }

  @override
  bool shouldUpdate(covariant FastPageScrollPhysics old) {
    final parentChanged = super.shouldUpdate(old);

    return mass != old.mass ||
        stiffness != old.stiffness ||
        ratio != old.ratio ||
        parentChanged;
  }
}