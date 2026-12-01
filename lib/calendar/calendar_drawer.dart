import 'package:flutter/material.dart';

class CalendarDrawer extends StatefulWidget {
  const CalendarDrawer({super.key});

  @override
  State<CalendarDrawer> createState() => _CalendarDrawerState();
}

class _CalendarDrawerState extends State<CalendarDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(child: ListView(
      children: <Widget>[
        DrawerHeader(child: Text("とりあえずのMENU")),
        ListTile(title: Text("カレンダー"), onTap: ()=>Navigator.pop(context),),
        ListTile(title: Text("スケジュール"), onTap: ()=>Navigator.pop(context),),
        ListTile(title: Text("時間割"), onTap: ()=>Navigator.pop(context),),
        ListTile(title: Text("タスク一覧"), onTap: ()=>Navigator.pop(context),),
        UserAccountsDrawerHeader(accountName: Text("大空あかり"), accountEmail: Text("z2251503@std.kiis.ac.jp"))
      ],
    ),);
  }
}
