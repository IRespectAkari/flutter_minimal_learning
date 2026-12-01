import 'package:flutter/material.dart';
import 'package:flutter_minimal_learning/task/task.dart';

class WeekScheduleDrawer extends StatefulWidget {
  final List<Task> tasks;

  const WeekScheduleDrawer({
    super.key,
    required this.tasks,
  });

  @override
  State<WeekScheduleDrawer> createState() => _WeekScheduleDrawerState();
}

class _WeekScheduleDrawerState extends State<WeekScheduleDrawer> {
  bool _showSundayAndSaturday = false;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      // appBar: AppBar(title: Text("あっぷばー")),

      child: Container(
          color: Colors.amberAccent,
          child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(children: [
          Text("表示設定"),
          SwitchListTile(
            title: const Text('土日の表示'),
            value: _showSundayAndSaturday,
            onChanged: (value) {
              setState(() {
                _showSundayAndSaturday = value;
              });
            },
          ),
        ],),
      )),
    );
  }
}
