import 'dart:math';

import 'package:flutter_minimal_learning/tag/tag.dart';
import 'package:flutter_minimal_learning/tag/tag_data.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_minimal_learning/task/task.dart';


class TodoItem extends StatelessWidget {
  final Task task;
  final Set<Tag> tags;
  final VoidCallback onDelete;
  final VoidCallback onChanged;
  final VoidCallback onEdit;
  final VoidCallback onArchive;

  const TodoItem({
    super.key,
    required this.task,
    required this.tags,
    required this.onChanged,
    required this.onDelete,
    required this.onEdit,
    required this.onArchive,
  });

  @override
  Widget build(BuildContext context) {
    var displayUnderline = true;

    double rate = getRate(task.startTime);
    Color rateColor;
    if (rate < 0.5) {
      rateColor = Colors.blue;
    }else if (rate < 0.8) {
      rateColor = Colors.orange;
    }else {
      rateColor = Colors.red;
    }

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        // 枠線を残したい場合だけ side を指定（不要なら省略可）
        side: const BorderSide(color: Colors.lightBlueAccent),
      ),

      // 2. 外枠の角丸に沿って子要素を切り抜く
      clipBehavior: Clip.antiAlias,

      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            // controlAffinity: ListTileControlAffinity.leading,
            // contentPadding: EdgeInsets.zero,
            // contentPadding: EdgeInsets.all(8),
            contentPadding: EdgeInsets.fromLTRB(8, 4, 8, 4),
            visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
            dense: true,
            minTileHeight: 0,
            minVerticalPadding: 3,

            title: Text(task.title),
            subtitle: Wrap(
              children: task.tags
                  .map((id) => defaultTags.where((t) => t.id == id).firstOrNull?.title)
                  .nonNulls
                  .map((title) => _createTag(title))
                  .toList(),
              // children: task.tags
              //   .map((key) => tags[key])
              //   .whereType<String>()
              //   .map((tag) => _createTag(tag))
              //   .toList(),
            ),
            // subtitle: Text(
            //   task.tags.join(' · '),
            //   maxLines: 1,
            //   overflow: TextOverflow.ellipsis,
            // ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showDetailDialog(context),
          ),

          // 3. 左端から指定した割合（%）で線を引く
          if (displayUnderline)
            Align(
            alignment: Alignment.centerLeft, // 左端基準にする
            child: FractionallySizedBox(
              // widthFactor: 0.7, // 0.0 〜 1.0 で割合を指定（0.7 = 70%）
              widthFactor: rate, // 0.0 〜 1.0 で割合を指定（0.7 = 70%）
              child: Container(
                height: 4.0, // 線の太さ（高さ）
                // color: Colors.blue, // 線の色
                color: rateColor, // 線の色
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDetailDialog(BuildContext context) {
    // # 非同期処理（DB更新など）のあとにダイアログを開く場合の注意点について
    // _showDetailDialog の中で await を挟むときは、ダイアログを開く前に
    // if (!context.mounted) return;
    // を入れると安全

    showDialog(
      context: context,
      builder: (dialogContext) {
        final isCompleted = task.status == TaskStatus.completed;

        // ダイアログを閉じてから操作を実行
        void closeAndRun(VoidCallback action) {
          Navigator.pop(dialogContext);
          action();
        }

        return AlertDialog(
          title: Text(task.title),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // タスクの説明
                if (task.description.isNotEmpty) ...[
                  Text(task.description),
                  const SizedBox(height: 16),
                ],

                // ステータス
                Text(
                  '状態: ${_statusLabel(task.status)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),

                // 期限
                Row(
                  children: [
                    Icon(Icons.access_time, size: 12),
                    Text(" 期限: ", style: TextStyle(fontSize: 14)),
                    Text(_limitText(task), style: TextStyle(fontSize: 14)),
                  ],
                ),

                const SizedBox(height: 12),

                // タグ
                if (task.tags.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: task.tags
                      .map((id) => defaultTags.where((t) => t.id == id).firstOrNull?.title)
                      .nonNulls
                      .map((title) => _createTag(title))
                      .toList(),

                    // children: task.tags
                    //   .map((key) => tags[key])
                    //   .whereType<String>()
                    //   .map((tag) => _createTag(tag))
                    //   .toList(),

                    // children: task.tags.map((tag) {
                    //   return Chip(
                    //     label: Text(tag),
                    //   );
                    // }).toList(),
                  ),

                const SizedBox(height: 16),

                // 編集
                OutlinedButton.icon(
                  onPressed: () => closeAndRun(onEdit),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('編集'),
                ),

                const SizedBox(height: 8),

                // 完了 / 未完了
                if (isCompleted)
                  FilledButton.icon(
                    onPressed: () => closeAndRun(onChanged),
                    icon: const Icon(Icons.archive_outlined),
                    label: const Text('未完了にする'),
                  )
                else if (task.status != TaskStatus.cancelled)
                FilledButton.tonalIcon(
                  // onPressed: () => closeAndRun(onToggle),
                  onPressed: () => closeAndRun(onChanged),
                  icon: const Icon(Icons.check),
                  label: const Text('完了にする'),
                ),

                // アーカイブ
                if (isCompleted)
                  FilledButton.icon(
                    onPressed: () => closeAndRun(onArchive),
                    icon: const Icon(Icons.archive_outlined),
                    label: const Text('アーカイブ'),
                  )
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('閉じる'),
            ),
          ],
        );
      },
    );
  }

  String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return '未着手';
      case TaskStatus.inProgress:
        return '進行中';
      case TaskStatus.completed:
        return '完了';
      case TaskStatus.cancelled:
        return 'キャンセル';
    }
  }

  // Widget _createCheckboxListTile() {
  //   return CheckboxListTile(
  //     controlAffinity: ListTileControlAffinity.leading,
  //     contentPadding: EdgeInsets.zero,
  //     visualDensity: const VisualDensity(horizontal: 0, vertical: -4),
  //     dense: true,
  //     minTileHeight: 0,
  //     minVerticalPadding: 3,
  //
  //
  //     title: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         Row(
  //           spacing: 6,
  //           children: task.tags
  //             .map((key) => tags[key])
  //             .whereType<String>()
  //             .map((tag) => _createTag(tag))
  //             .toList()
  //         ),
  //
  //         Text(
  //           task.title,
  //           style: TextStyle(
  //             // decoration: task.done ? TextDecoration.lineThrough : null
  //             decoration: task.isCompleted ? TextDecoration.lineThrough : null,
  //             fontSize: 13,
  //           ),
  //         ),
  //
  //         Row(
  //           children: [
  //             Icon(Icons.access_time, size: 12),
  //             Text(" 期限: ", style: TextStyle(fontSize: 10)),
  //             Text(_limitText(task), style: TextStyle(fontSize: 10)),
  //           ],
  //         ),
  //       ],),
  //
  //     value: task.isCompleted,
  //
  //     onChanged: (value) { onChanged(value ?? false); },
  //   );
  // }

  Widget _createTag(String txt) {
    return Container(
      padding: const EdgeInsets.fromLTRB(3, 0, 3, 0),

      decoration: BoxDecoration(
        border: Border.all(color: Colors.lightBlueAccent),
        borderRadius: BorderRadius.circular(4),
      ),

      child: Text("#$txt", style: const TextStyle(fontSize: 11)),
    );
  }

  String _limitText(Task task) {
    if(task.endTime.isBefore(DateTime.now())) {
      return "期限切れ";
    }

    Duration diff = task.endTime.difference(DateTime.now());
    int days = diff.inDays;
    int hours = diff.inHours.remainder(24);
    int minutes = diff.inMinutes.remainder(60);

    String day = days > 0 ? "$days日" : "";
    String hour = hours > 0 ? "$hours時間" : "";
    String minute = minutes > 0 ? "$minutes分" : "";

    return "あと$day$hour$minute";
  }

  double getRate(DateTime time) {
    final base = Duration(hours: 1).inMinutes;

    var now = DateTime.now();
    var diff = time.difference(now).inMinutes;

    final double rate = min(1, max(0, (base - diff) / base));

debugPrint("A $time:${rate.toString()}");

    // 残り30分で残り2割
    // 残り3時間で残り5割
    // 残り10時間で残り8割

    return rate;
  }
}
