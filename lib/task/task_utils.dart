// 開始日が一致 するTaskと、
// 開始日以降の繰り返し && (毎週繰り返し && 曜日が一致) || 毎日繰り返し) するTask
// を返す
import 'package:flutter_minimal_learning/task/task.dart';

// 開始日が一致 するTaskと、
// 開始日以降の繰り返し && (毎週繰り返し && 曜日が一致) || 毎日繰り返し) するTask
// を返す
List<Task> getTasksForDate(List<Task> tasks, DateTime date) {
  final targetDate = DateTime(date.year, date.month, date.day);

  return tasks.where((task) {
    final start = task.startTime;
    final startDate = DateTime(start.year, start.month, start.day);

    // 開始日より前なら表示しない
    if (targetDate.isBefore(startDate)) return false;

    final isSameDate = (startDate == targetDate);

    final isDaily = task.recurrence == 'daily';

    final isWeekly =
        task.recurrence == 'weekly' &&
        start.weekday == targetDate.weekday;

    return isSameDate || isDaily || isWeekly;
  }).toList()
    ..sort((a, b) {
      final aMinutes = a.startTime.hour * 60 + a.startTime.minute;
      final bMinutes = b.startTime.hour * 60 + b.startTime.minute;
      return aMinutes.compareTo(bMinutes);
    });
}

enum TaskSortField {
  endTime,
  startTime;
}
enum SortDirection {
  ascending,
  descending,
}

int compareTasks(
    Task a,
    Task b,
    TaskSortField field,
    SortDirection direction,
    ) {
  final aTime = field == TaskSortField.startTime
      ? a.startTime
      : a.endTime;

  final bTime = field == TaskSortField.startTime
      ? b.startTime
      : b.endTime;

  final result = aTime.compareTo(bTime);

  return direction == SortDirection.ascending
      ? result
      : -result;
}
