import 'package:material_ui/material_ui.dart';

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
        DrawerHeader(child: Text("カレンダーのMENU")),
        ListTile(title: Text("カレンダー"), onTap: ()=>Navigator.pop(context),),
        ListTile(title: Text("イベント"), onTap: ()=>Navigator.pop(context),),
        ListTile(title: Text("タグ"), onTap: ()=>Navigator.pop(context),),
        ListTile(title: Text("直近の予定"), onTap: ()=>Navigator.pop(context),),
        UserAccountsDrawerHeader(accountName: Text("大空あかり"), accountEmail: Text("z2251503@std.kiis.ac.jp"))
      ],
    ),);
  }
}
