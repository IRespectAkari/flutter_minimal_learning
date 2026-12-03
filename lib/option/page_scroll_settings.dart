import 'package:flutter/foundation.dart';
import 'settings_api.dart';

@immutable
class PageScrollSettings {
  const PageScrollSettings({
    this.mass = 0.5,
    this.stiffness = 1000.0,
    this.ratio = 1.0,
  });

  final double mass;
  final double stiffness;
  final double ratio;

  PageScrollSettings copyWith({
    double? mass,
    double? stiffness,
    double? ratio,
  }) {
    return PageScrollSettings(
      mass: mass ?? this.mass,
      stiffness: stiffness ?? this.stiffness,
      ratio: ratio ?? this.ratio,
    );
  }
}

// アプリ全体で共有する設定
final ValueNotifier<PageScrollSettings> pageScrollSettings =
ValueNotifier(const PageScrollSettings());

// 保存済み設定を読み込む
Future<void> loadPageScrollSettings() async {
  final values = await Future.wait<double>([
    getPageScrollMass(),
    getPageScrollStiffness(),
    getPageScrollRatio(),
  ]);

  pageScrollSettings.value = PageScrollSettings(
    mass: values[0],
    stiffness: values[1],
    ratio: values[2],
  );
}