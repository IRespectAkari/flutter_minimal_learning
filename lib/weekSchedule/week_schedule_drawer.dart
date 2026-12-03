import 'package:material_ui/material_ui.dart';

class WeekScheduleDrawer extends StatefulWidget {
  const WeekScheduleDrawer({
    super.key,
    required this.isShowWeekend,
    required this.isSettingsLoaded,
    required this.onShowWeekendChange,
  });

  final bool isShowWeekend;
  final bool isSettingsLoaded;
  final Function(bool b) onShowWeekendChange;

  @override
  State<WeekScheduleDrawer> createState() => _WeekSchedulePageDrawerState();
}

class _WeekSchedulePageDrawerState extends State<WeekScheduleDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.amberAccent,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: ListView(
            children: [
              Text("表示設定"),
              SwitchListTile(
                title: const Text('土日を表示'),
                value: widget.isShowWeekend,
                onChanged: widget.isSettingsLoaded ? widget.onShowWeekendChange : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
