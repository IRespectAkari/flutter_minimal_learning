import 'package:material_ui/material_ui.dart';

class Tag {
  const Tag({
    required this.id,
    required this.title,
    this.color,
  });

  final String id;
  final String title;
  final Color? color;
}