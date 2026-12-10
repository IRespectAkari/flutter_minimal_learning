import 'package:material_ui/material_ui.dart';

class WeekScheduleDrawer extends StatefulWidget {
  const WeekScheduleDrawer({
    super.key,
    required this.tags,
    required this.selectedTags,
    required this.isShowWeekend,
    required this.isSettingsLoaded,
    required this.onShowWeekendChange,
    required this.onTagSelected,
    required this.isShowCompletedTask,
    required this.onShowCompletedTaskChange,
  });

  final Map<String, String> tags;
  final Set<String> selectedTags;
  final bool isShowWeekend;
  final bool isSettingsLoaded;
  final Function(bool b) onShowWeekendChange;
  final ValueChanged<String?> onTagSelected;
  final bool isShowCompletedTask;
  final Function(bool b) onShowCompletedTaskChange;

  @override
  State<WeekScheduleDrawer> createState() => _WeekSchedulePageDrawerState();
}

class _WeekSchedulePageDrawerState extends State<WeekScheduleDrawer> {
  Set<String> selectedTags = {};

  @override
  void initState() {
    super.initState();
    selectedTags = <String>{};
  }

  // TODO: todo_drawer.dartと重複する実装
  // TODO: タグリストを返すwidgetに置換予定
  Widget _buildTagList() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildTag(MapEntry("", "すべて")),
        ...widget.tags.entries.map((tag) => _buildTag(tag)),
      ],
    );
  }

  Widget _buildTag(MapEntry<String, String> tag_) {
    var tag = (
      color: Color(0xFFF8E8E7),
      label: tag_.value,
      value: tag_.key,
    );

    // valueが "" または null（「全て」ボタン）なら、選択リストが空のときにtrueにする
    final bool selected = (tag.value.isEmpty)
        ? widget.selectedTags.isEmpty
        : widget.selectedTags.contains(tag.value);

    return FilterChip(
      label: Text(tag.label),
      selected: selected,
      onSelected: (_) => widget.onTagSelected(tag.value),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.fromLTRB(1, 4, 1, 4),
      showCheckmark: false, // チェックマークを消す
      backgroundColor: tag.color,
      selectedColor: Color(0xE223FFFF),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Color(0xC2F5FFFF),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: ListView(
            children: [
              Text("表示設定", style: const TextStyle(fontSize: 17)),
              SwitchListTile(
                title: const Text('土日を表示'),
                value: widget.isShowWeekend,
                onChanged: widget.isSettingsLoaded ? widget.onShowWeekendChange : null,
              ),

              SwitchListTile(
                title: const Text('完了タスクを表示'),
                value: widget.isShowCompletedTask,
                onChanged: widget.isSettingsLoaded ? widget.onShowCompletedTaskChange : null,
              ),

              Text("タグで絞り込み", style: const TextStyle(fontSize: 17)),

              // タグ一覧
              Padding(padding: const EdgeInsets.only(top: 5), child: _buildTagList()),


            ],
          ),
        ),
      ),
    );
  }
}
