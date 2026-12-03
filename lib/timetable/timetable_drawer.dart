import 'package:material_ui/material_ui.dart';

class TimetableDrawer extends StatefulWidget {
  const TimetableDrawer({super.key});

  @override
  State<TimetableDrawer> createState() => _TimetableDrawerState();
}

class _TimetableDrawerState extends State<TimetableDrawer> {
  @override
  Widget build(BuildContext context) {
    return Drawer(child: ListView(
      children: <Widget>[
        DrawerHeader(child: Text("時間割のMENU")),
        ListTile(title: Text("時間割"), onTap: ()=>Navigator.pop(context),),
        ListTile(title: Text("学期選択"), onTap: ()=>Navigator.pop(context),),
        ListTile(title: Text("編集モード"), onTap: ()=>Navigator.pop(context),),
        ListTile(title: Text("イベント絞り込み"), onTap: ()=>Navigator.pop(context),),
        UserAccountsDrawerHeader(accountName: Text("大空あかり"), accountEmail: Text("z2251503@std.kiis.ac.jp"))
      ],
    ),);
  }
}
