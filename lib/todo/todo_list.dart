import 'package:material_ui/material_ui.dart';
import 'package:flutter_minimal_learning/task/task.dart';
import 'package:flutter_minimal_learning/todo/todo_item.dart';

class TodoList extends StatelessWidget {
  final List<Task> tasks;
  final Map<String, String> tags;
  final ValueChanged<int> onToggle;
  final ValueChanged<int> onDelete;

  const TodoList({
    super.key,
    required this.tasks,
    required this.tags,
    required this.onToggle,
    required this.onDelete,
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
            onChanged: (_) => onToggle(index),
            onDelete: () => onDelete(index),
          );
        }
      )
    );
  }
}
