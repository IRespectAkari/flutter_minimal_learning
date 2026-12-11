import 'package:flutter_minimal_learning/task/task.dart';
import 'package:material_ui/material_ui.dart';

class TaskDetailDialog extends StatelessWidget {
  const TaskDetailDialog({
    super.key,
    required this.task,
  });

  final Task task;

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final dateText = task.isAllDay
        ? '${_formatDate(task.startTime)}（終日）'
        : '${_formatDate(task.startTime)}\n'
        '${_formatTime(task.startTime)} ～ ${_formatTime(task.endTime)}';

    return AlertDialog(
      title: Text(
        task.title.isEmpty ? '予定の詳細' : task.title,
      ),

      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 日時
            _infoRow('日時', dateText),

            // 説明
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: 16),
              _infoRow('説明', task.description),
            ],

            // タグ
            if (task.tags.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'タグ',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: task.tags.map((tag) {
                  return Chip(
                    label: Text(tag),
                    visualDensity: VisualDensity.compact,
                  );
                }).toList(),
              ),
            ],

            // 詳細情報
            if (task.details.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                '詳細情報',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              ...task.details.entries.map((entry) {
                return _infoRow(entry.key, entry.value);
              }),
            ],
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('閉じる'),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }
}
