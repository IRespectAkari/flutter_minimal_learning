import 'package:material_ui/material_ui.dart';
import 'package:flutter_minimal_learning/task/task.dart';

class TodoDrawer extends StatefulWidget {
  final List<Task> tasks;
  final Map<String, String> tags;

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
      children: widget.tags.entries.map((tag) => _buildTag(tag.value, tag.key)).toList(),
    );
  }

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
