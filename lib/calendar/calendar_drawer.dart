import 'package:flutter_minimal_learning/tag/tag.dart';
import 'package:material_ui/material_ui.dart';

class CalendarDrawer extends StatefulWidget {
  const CalendarDrawer({
    super.key,
    required this.tags,
    required this.selectedTags,
    required this.onTagSelected,

    required this.isSettingsLoaded,
    required this.isShowCourse,
    required this.onShowCourse,
    required this.isShowCompletedTask,
    required this.onShowCompletedTask,
  });

  final Set<Tag> tags;
  final Set<String> selectedTags;
  final ValueChanged<String?> onTagSelected;

  final bool isSettingsLoaded;
  final bool isShowCourse;
  final Function(bool b) onShowCourse;
  final bool isShowCompletedTask;
  final Function(bool b) onShowCompletedTask;

  @override
  State<CalendarDrawer> createState() => _CalendarDrawerState();
}

class _CalendarDrawerState extends State<CalendarDrawer> {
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
        _buildTag(Tag(id: '', title: 'すべて')),
        ...widget.tags
            // todo: 除外せず、「講義を表示」と連動させてなんとかする！
            .where((t) => t.id != "course")
            .map((tag) => _buildTag(tag)),
      ],
    );
  }

  Widget _buildTag(Tag tag) {
    // valueが "" または null（「全て」ボタン）なら、選択リストが空のときにtrueにする
    final bool selected = (tag.id.isEmpty)
        ? widget.selectedTags.isEmpty
        : widget.selectedTags.contains(tag.id);

    return FilterChip(
      label: Text(tag.title),
      selected: selected,
      // onSelected: (_) => widget.onTagSelected(tag.id),
      onSelected: (_) {
        widget.onTagSelected(tag.id);
        debugPrint("widget.onTagSelected(tag.id)");
      },
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      showCheckmark: false, // チェックマークを消す
      backgroundColor: tag.color?.withValues(alpha: 0.25),
      selectedColor: tag.color,
      // 選択時にボーダーを太くして、動かないようにその分paddingを減らす
      side: selected ? const BorderSide(width: 2.5) : const BorderSide(width: 0.5),
      padding: EdgeInsets.symmetric(
        horizontal: selected ? 1 : 1 + 2,
        vertical: selected ? 4 : 4 + 4,
      ),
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
                title: const Text('講義を表示'),
                value: widget.isShowCourse,
                onChanged: widget.isSettingsLoaded ? widget.onShowCourse : null,
              ),

              SwitchListTile(
                title: const Text('完了タスクを表示'),
                value: widget.isShowCompletedTask,
                onChanged: widget.isSettingsLoaded ? widget.onShowCompletedTask : null,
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
