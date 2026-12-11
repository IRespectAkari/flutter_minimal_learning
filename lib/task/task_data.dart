
import 'package:flutter_minimal_learning/task/task.dart';

// 1限〜5限の開始・終了時刻
const periodTimes = [
  [8, 50, 10, 20],
  [10, 30, 12, 0],
  [12, 50, 14, 20],
  [14, 30, 16, 0],
  [16, 10, 17, 40],
];

// 基準となる月曜日
final baseMonday = DateTime(2026, 10, 12);

DateTime classDate(int weekday, int hour, int minute) {
  final date = baseMonday.add(Duration(days: weekday - 1));
  return DateTime(
    date.year,
    date.month,
    date.day,
    hour,
    minute,
  );
}

Task createCourseTask({
  // required String id,
  required int weekday,
  required int period,
  required String title,
  required String room,
  required String teacher,
  required String memo,
  String? recurrence,
}) {
  final time = periodTimes[period - 1];

  return Task.draft(
    // id: id,
    title: title,
    description: memo,
    startTime: classDate(weekday, time[0], time[1]),
    endTime: classDate(weekday, time[2], time[3]),
    tags: {"AutoSet-course"},
    details: {
      'room': room,
      'teacher': teacher,
      'weekday': weekday.toString(),
      'period': period.toString(),
    },
    recurrence: recurrence ?? 'weekly',
  );
}

final List<Task> initialTasks = [
  createCourseTask(
    // id: 'course-mon-3',
    weekday: 1,
    period: 1,
    title: '統計学',
    room: '1号館 201室',
    teacher: '山田恒一',
    memo: '消費者心理と購買行動について学ぶ・資料配布あり',
    recurrence: 'weekly',
  ),
  createCourseTask(
    // id: 'course-mon-4',
    weekday: 2,
    period: 1,
    title: 'アプリ共同開発',
    room: '3号館 203室',
    teacher: '佐々木美香',
    memo: '社会構造と現代社会の課題を扱う・出席重視',
    recurrence: 'weekly',
  ),
  createCourseTask(
    // id: 'course-tue-2',
    weekday: 2,
    period: 2,
    title: '中級韓国語',
    room: '1号館 大講義室',
    teacher: '中川恒一',
    memo: '宗教の基礎概念と社会との関係を学ぶ・小レポートあり',
    recurrence: 'weekly',
  ),
  createCourseTask(
    // id: 'course-tue-3',
    weekday: 2,
    period: 4,
    title: '経営情報学2',
    room: '2号館 PC室1',
    teacher: '吉田拓也',
    memo: 'Officeソフトを使った実習中心・課題提出あり',
    recurrence: 'weekly',
  ),
  createCourseTask(
    // id: 'course-wed-1',
    weekday: 3,
    period: 1,
    title: '人工知能',
    room: '1号館 105室',
    teacher: '山口智子',
    memo: '就職活動やキャリア形成について考える・自己分析課題あり',
    recurrence: 'weekly',
  ),
  createCourseTask(
    // id: 'course-wed-2',
    weekday: 4,
    period: 1,
    title: '統計プログラミング',
    room: '4号館 ネットワーク演習室',
    teacher: '森田和也',
    memo: 'ネットワークの基礎と通信の仕組みを学ぶ・実習あり',
    recurrence: 'weekly',
  ),
  createCourseTask(
    // id: 'course-wed-4',
    weekday: 4,
    period: 2,
    title: 'データモデリング',
    room: '3号館 102室',
    teacher: '石井恒一',
    memo: '集合と論理・確率など情報系の基礎数学を扱う・小テストあり',
    recurrence: 'weekly',
  ),
  createCourseTask(
    // id: 'course-wed-5',
    weekday: 4,
    period: 3,
    title: '基礎ゼミ',
    room: 'キャリア支援室',
    teacher: '藤田直子',
    memo: 'インターンシップに向けた事前指導・活動報告書の提出あり',
    recurrence: 'weekly',
  ),
  createCourseTask(
    // id: 'course-thu-2',
    weekday: 5,
    period: 3,
    title: 'NwApp構築',
    room: '2号館 PC室2',
    teacher: '高田翔太',
    memo: 'プログラミングコンテスト形式の演習・C++推奨',
    recurrence: 'weekly',
  ),
  // 以下は講義以外のテストデータ
  // 月曜日
  Task.draft(
    // id: 'event-mon-lunch',
    title: '友人と昼食',
    description: '学食で友人と昼食をとる',
    startTime: DateTime(2026, 10, 12, 12, 0),
    endTime: DateTime(2026, 10, 12, 12, 40),
    tags: {'private'},
  ),
  Task.draft(
    // id: 'event-mon-study',
    title: '課題に取り組む',
    description: 'プログラミングの課題を進める',
    startTime: DateTime(2026, 10, 12, 10, 30),
    endTime: DateTime(2026, 10, 12, 12, 0),
    tags: {'study'},
  ),

  // 火曜日
  Task.draft(
    // id: 'event-tue-library',
    title: '図書館で勉強',
    description: '次回の講義の予習と資料の整理',
    startTime: DateTime(2026, 10, 13, 14, 20),
    endTime: DateTime(2026, 10, 13, 15, 20),
    tags: {'study'},
  ),
  Task.draft(
    // id: 'event-tue-shopping',
    title: '日用品の買い物',
    description: '帰宅前に必要な日用品を購入する',
    startTime: DateTime(2026, 10, 13, 16, 0),
    endTime: DateTime(2026, 10, 13, 17, 0),
    tags: {'shopping'},
    recurrence: 'weekly',
  ),

  // 水曜日
  Task.draft(
    // id: 'event-wed-break',
    title: 'カフェで休憩',
    description: '講義の合間に飲み物を買って休憩する',
    startTime: DateTime(2026, 10, 14, 12, 0),
    endTime: DateTime(2026, 10, 14, 12, 40),
    tags: {'private'},
  ),
  Task.draft(
    // id: 'event-wed-teacher',
    title: '先生に質問',
    description: '講義で分からなかった内容を確認する',
    startTime: DateTime(2026, 10, 14, 13, 50),
    endTime: DateTime(2026, 10, 14, 14, 30),
    tags: {'study'},
  ),

  // 木曜日
  Task.draft(
    // id: 'event-thu-lunch',
    title: '昼食',
    description: '空き時間に昼食をとる',
    startTime: DateTime(2026, 10, 15, 12, 0),
    endTime: DateTime(2026, 10, 15, 12, 40),
    tags: {'private'},
  ),
  Task.draft(
    // id: 'event-thu-club',
    title: 'プログラミングサークル',
    description: 'メンバーと競技プログラミングの問題を解く',
    startTime: DateTime(2026, 10, 15, 14, 0),
    endTime: DateTime(2026, 10, 15, 16, 10),
    tags: {'club'},
    recurrence: 'weekly',
  ),

  // 金曜日
  Task.draft(
    // id: 'event-fri-review',
    title: '今週の振り返り',
    description: '課題の残りと来週の予定を整理する',
    startTime: DateTime(2026, 10, 16, 14, 40),
    endTime: DateTime(2026, 10, 16, 16, 0),
    tags: {'study'},
  ),
  Task.draft(
    // id: 'event-fri-parttime',
    title: 'アルバイト',
    description: '飲食店でのアルバイト',
    startTime: DateTime(2026, 10, 16, 16, 30),
    endTime: DateTime(2026, 10, 16, 18, 0),
    tags: {'part-time'},
    recurrence: 'weekly',
  ),

];