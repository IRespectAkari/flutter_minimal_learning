import 'package:flutter_minimal_learning/tag/tag.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_minimal_learning/task/task.dart';
import 'package:flutter_minimal_learning/todo/todo_item.dart';

class TodoList extends StatelessWidget {
  final List<Task> tasks;
  final Set<Tag> tags;
  final ValueChanged<int> onChanged;
  final ValueChanged<int> onDelete;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onArchive;

  const TodoList({
    super.key,
    required this.tasks,
    required this.tags,
    required this.onChanged,
    required this.onDelete,
    required this.onEdit,
    required this.onArchive,
  });

  @override
  Widget build(BuildContext context) {
    if(tasks.isEmpty){
      return const Center(child: Text('タスクがありません'));
    }

    return Expanded(
      child: ListView.separated(
        itemCount: tasks.length,

        separatorBuilder: (context, index) => const SizedBox(height: 5),

        itemBuilder: (context, index){
          return TodoItem(
            task: tasks[index],
            tags: tags,
            onChanged: () => onChanged(index),
            onEdit: () => onEdit(index),
            onArchive: () => onArchive(index),
            onDelete: () => onDelete(index),
          );
        }
      )
    );
  }
}
