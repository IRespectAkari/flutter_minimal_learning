
import 'package:flutter_minimal_learning/tag/tag.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_minimal_learning/task/task.dart';
import 'package:flutter_minimal_learning/task/task_utils.dart';
import 'package:flutter_minimal_learning/todo/tag_search_header.dart';
import 'package:flutter_minimal_learning/todo/todo_drawer.dart';
import 'package:flutter_minimal_learning/todo/todo_list.dart';

class TodoPage extends StatefulWidget {
  final List<Task> tasks;
  final Set<Tag> tags;
  final Future<void> Function(Task task) onTaskAdded;
  final Future<void> Function(Task task) onTaskUpdated;
  final Future<void> Function(Task task) onTaskDeleted;
  final Future<void> Function(List<Task>) onArchiveTasks;

  const TodoPage({
    super.key,
    required this.tasks,
    required this.tags,
    required this.onTaskAdded,
    required this.onTaskUpdated,
    required this.onTaskDeleted,
    required this.onArchiveTasks,
  });

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  String searchQuery = '';
  Set<String> selectedTags = {};
  TaskStatusFilter selectedState = TaskStatusFilter.todo;

  TaskSortField sortField = TaskSortField.endTime;
  SortDirection sortDirection = SortDirection.ascending;

  Future<void> _confirmAndArchive(List<Task> tasks) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('アーカイブしますか？'),
        content: Text(
          '${tasks.length}件の完了タスクをアーカイブします。\n'
              'アーカイブ後は通常のカレンダーや週間ページに表示されなくなります。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('アーカイブ'),
          ),
        ],
      ),
    );

    if (result != true || !mounted) return;

    await widget.onArchiveTasks(tasks);
  }

  Future<void> _confirmAndArchiveOne(Task tasks) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('アーカイブしますか？'),
        content: Text(
          'この完了タスクをアーカイブします。\n'
              'アーカイブ後は通常のカレンダーや週間ページに表示されなくなります。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('アーカイブ'),
          ),
        ],
      ),
    );

    if (result != true || !mounted) return;

    await widget.onArchiveTasks([tasks]);
  }

  @override
  Widget build(BuildContext context) {
    final taskList = widget.tasks
        .where((task) => !task.hasTag('course'))
        .toList();

    final filteredTasks = taskList
        .where((task) => task.title.contains(searchQuery))
        .where((task) => selectedTags.isEmpty || selectedTags.every((tag) => task.hasTag(tag)))
        .where((task) => selectedState.matches(task.status))
        .toList();

    filteredTasks.sort((a, b) => compareTasks(a, b, sortField, sortDirection));


    final completedTasks = widget.tasks
        .where((task) => task.status == TaskStatus.completed)
        .toList();

    final Map<TaskStatusFilter, int> statusCounts = {
      for(final filter in TaskStatusFilter.values)
        filter: taskList
            .where((task) => task.title.contains(searchQuery))
            .where((task) => selectedTags.isEmpty || selectedTags.every((tag) => task.hasTag(tag)))
            .where((task) => filter.matches(task.status))
            .length
    };



    return Scaffold(
      endDrawer: TodoDrawer(tasks: taskList, tags: widget.tags),

      body: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
        child: Column(
          spacing: 8,
          children: [
            // _searchBar(),
            _searchHeader(widget.tags, statusCounts),

            if (selectedState == TaskStatusFilter.completed)
              buildPadding(completedTasks),

            _todoListExpand(filteredTasks),
          ],
        )
      ),
    );
  }

  Padding buildPadding(List<Task> completedTasks) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: FilledButton.icon(
          onPressed: completedTasks.isEmpty
              ? null
              : () => _confirmAndArchive(completedTasks),
          icon: const Icon(Icons.archive_outlined),
          label: Text(
            '完了タスクを全てアーカイブ (${completedTasks.length})',
          ),
        ),
      ),
    );
  }

  Widget _todoListExpand(List<Task> filteredTasks) {
    return TodoList(
      tasks: filteredTasks,

      tags: widget.tags,

      // 完了状態の変更
      onChanged: (index) async {
        final task = filteredTasks[index];

        final updatedTask = task.copyWith(
          status: task.isCompleted ? TaskStatus.todo : TaskStatus.completed,
        );

        await widget.onTaskUpdated(updatedTask);
      },

      // 削除
      onDelete: (index) async {
        final task = filteredTasks[index];
        await widget.onTaskDeleted(task);
      },

      // 編集
      // TODO: 未実装
      onEdit: (index) {
        debugPrint("onEdit-todo_page");
      },

      // アーカイブ化
      onArchive: (index) {
        _confirmAndArchiveOne(filteredTasks[index]);
      },
    );
  }


  Widget _searchHeader(Set<Tag> tags, Map<TaskStatusFilter, int> statusCounts) {
    return TagSearchHeader(
      tags: tags,
      selectedTags: selectedTags,
      selectedState: selectedState,
      statusCounts: statusCounts,
      onTagSelected: (tag) {
        setState(() {
          if(tag == null || tag.isEmpty) {
            selectedTags.clear();
          }else if (selectedTags.contains(tag)) {
            selectedTags.remove(tag);
          }else {
            selectedTags.add(tag);
          }
        });
      },
      onSearchChanged: (query) {
        setState(() {
          searchQuery = query;
        });
      },
      onStateSelected: (state) {
        setState(() {
          selectedState = state;
        });
      },
      onSortChanged: (field, direction) {
        setState(() {
          sortField = field;
          sortDirection = direction;
        });
      },
    );
  }

}
