import 'package:material_ui/material_ui.dart';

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
