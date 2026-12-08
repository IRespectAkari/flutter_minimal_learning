
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class Tag {
  static final Uuid _uuid = Uuid();
  static String generateId() => _uuid.v4();

  final String id;
  final String title;
  final Color color;

  Tag._({
    required this.id,
    required this.title,
    required this.color,
  });

  factory Tag.create({
    // String id,
    required String title,
    Color color = Colors.white,
  }){
    return Tag._(
      id: generateId(),
      title: title,
      color: color,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'color': color,
    };
  }

}