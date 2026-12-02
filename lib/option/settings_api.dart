import 'package:shared_preferences/shared_preferences.dart';

const String _keyFontSize = 'font_size';
const String _keyShowWeekend = 'show_weekend';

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
