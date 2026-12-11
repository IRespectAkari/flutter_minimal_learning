import 'package:flutter_minimal_learning/tag/tag.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_minimal_learning/task/task.dart';

class TodoDrawer extends StatefulWidget {
  final List<Task> tasks;
  final Set<Tag> tags;

  const TodoDrawer({
    super.key,
    required this.tasks,
    required this.tags,
  });


  @override
  State<TodoDrawer> createState() => _TodoDrawerState();
}

class _TodoDrawerState extends State<TodoDrawer> {
  late Set<String> _selectedTags;

  @override
  void initState() {
    super.initState();
    _selectedTags = <String>{};
  }

  // TODO: タグのチップリストを返すwidgetを作って、置き換え予定
  Widget _tags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: widget.tags
          // todo: 除外せず、「講義を表示」と連動させてなんとかする！
          .where((t) => t.id != "course")
          .map((tag) => _buildTag(tag)).toList(),
    );
  }

  Widget _buildTag(Tag tag) {
    // valueが "" または null（「全て」ボタン）なら、選択リストが空のときにtrueにする
    // final bool selected = (tag.value == null || tag.value!.isEmpty)
    //     ? _selectedTags.isEmpty
    //     : _selectedTags.contains(tag.value);
    final bool selected = _selectedTags.contains(tag.id);

    return FilterChip(
      label: Text(tag.title),
      selected: selected,
      onSelected: (isSelected) {
        setState(() {
          if(isSelected) {
            _selectedTags.add(tag.id);
          }else {
            _selectedTags.remove(tag.id);
          }
        });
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
      child: Column(
          children: [
            Text("詳細絞り込み"),

            Padding(
              padding: const EdgeInsets.all(8),
              child: _tags(),
            )
          ]
      )
    );
    // return Scaffold(
    //   appBar: AppBar(title: Text("詳細絞り込み"),),
    //   body: SafeArea(child: Padding(
    //     padding: const EdgeInsets.all(8),
    //     child: _tags(),
    //   )),
    // );
  }
}
