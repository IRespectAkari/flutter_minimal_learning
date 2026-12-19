import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_minimal_learning/app_page.dart';

const String _keyFontSize = 'font_size';
const String _keyShowWeekend = 'show_weekend';
const String _keyShowCompletedTaskInCalendar = 'show_completedTask_cal';
const String _keyShowCompletedTaskInWeekSchedule = 'show_completedTask_we';
const String _keyPageScrollMass = 'page_scroll_mass';
const String _keyPageScrollStiffness = 'page_scroll_stiffness';
const String _keyPageScrollRatio = 'page_scroll_ratio';
const String _keyShowCourse = 'show_course';
const String _initialPageKey = 'initial_page';

Future<double> getPageScrollMass() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getDouble(_keyPageScrollMass) ?? 0.5;
}

Future<void> setPageScrollMass(double value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(_keyPageScrollMass, value);
}

Future<double> getPageScrollStiffness() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getDouble(_keyPageScrollStiffness) ?? 1000.0;
}

Future<void> setPageScrollStiffness(double value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(_keyPageScrollStiffness, value);
}

Future<double> getPageScrollRatio() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getDouble(_keyPageScrollRatio) ?? 1.0;
}

Future<void> setPageScrollRatio(double value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(_keyPageScrollRatio, value);
}

Future<double> getFontSize() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getDouble(_keyFontSize) ?? 14.0; // デフォルト 14.0
}

Future<void> setFontSize(double value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setDouble(_keyFontSize, value);
}

Future<bool> getShowWeekend() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_keyShowWeekend) ?? true;
}

Future<void> setShowWeekend(bool value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_keyShowWeekend, value);
}

Future<bool> getShowCompletedTaskCal() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_keyShowCompletedTaskInCalendar) ?? true;
}

Future<void> setShowCompletedTaskCal(bool value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_keyShowCompletedTaskInCalendar, value);
}

Future<bool> getShowCompletedTaskWeek() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_keyShowCompletedTaskInWeekSchedule) ?? true;
}

Future<void> setShowCompletedTaskWeek(bool value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_keyShowCompletedTaskInWeekSchedule, value);
}

Future<bool> getShowCourse() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(_keyShowCourse) ?? true;
}

Future<void> setShowCourse(bool value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(_keyShowCourse, value);
}

Future<void> setInitialPage(AppPage page) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_initialPageKey, page.name);
}

Future<AppPage> getInitialPage() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_initialPageKey);

  return AppPage.values.firstWhere(
    (page) => page.name == saved,
    orElse: () => AppPage.calendar,
  );
}
