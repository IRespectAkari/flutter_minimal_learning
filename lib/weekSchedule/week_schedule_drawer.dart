import 'package:material_ui/material_ui.dart';

class WeekScheduleDrawer extends StatefulWidget {
  const WeekScheduleDrawer({
    super.key,
    required this.tags,
    required this.isShowWeekend,
    required this.isSettingsLoaded,
    required this.onShowWeekendChange,
  });

  final Set<String> tags;
  final bool isShowWeekend;
  final bool isSettingsLoaded;
  final Function(bool b) onShowWeekendChange;

  @override
  State<WeekScheduleDrawer> createState() => _WeekSchedulePageDrawerState();
}

class _WeekSchedulePageDrawerState extends State<WeekScheduleDrawer> {
  late Set<String> _selectedTags;

  @override
  void initState() {
    super.initState();
    _selectedTags = <String>{};
  }

  // TODO: todo_drawer.dartと重複する実装
  // TODO: タグリストを返すwidgetに置換予定
  Widget _tags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: widget.tags.map((tag) => _buildTag(tag, tag)).toList(),
    );
  }

  // TODO: todo_drawer.dartと重複する実装
  Widget _buildTag(String label, String? value) {
    var tag = (
    color: Color(0xFFF8E8E7),
    selectedColor: Color(0xFFFF91CA),
    label: label,
    value: value,
    );

    // valueが "" または null（「全て」ボタン）なら、選択リストが空のときにtrueにする
    // final bool selected = (tag.value == null || tag.value!.isEmpty)
    //     ? _selectedTags.isEmpty
    //     : _selectedTags.contains(tag.value);
    final bool selected = _selectedTags.contains(tag.value);

    return FilterChip(
      label: Text(tag.label),
      selected: selected,
      onSelected: (isSelected) {
        setState(() {
          if(isSelected) {
            _selectedTags.add(tag.label);
          }else {
            _selectedTags.remove(tag.label);
          }
        });
      },
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.fromLTRB(1, 4, 1, 4),
      showCheckmark: false, // チェックマークを消す
      backgroundColor: tag.color,
      selectedColor: tag.selectedColor,
    );
  }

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

              Text("タグで絞り込み"),
              _tags(),
            ],
          ),
        ),
      ),
    );
  }
}
