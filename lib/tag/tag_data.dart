import 'package:material_ui/material_ui.dart';
import 'tag.dart';

const Set<Tag> defaultTags = {
  Tag(id: "private", title: "プライベート", color: Color(0xFF7ADC5F)),
  Tag(id: "shopping", title: "買い物", color: Color(0xFF82C5FF)),
  Tag(id: "study", title: "勉強", color: Color(0xFFFFCB7B)),
  Tag(id: "part-time", title: "バイト", color: Color(0xFFEC7BFF)),
  Tag(id: "work", title: "課題", color: Color(0xFFFF7C87)),
  Tag(id: "club", title: "サークル", color: Color(0xFF80FFF6)),
  Tag(id: "memo", title: "メモ", color: Color(0xFFDDDDDD)),
  Tag(id: "course", title: "講義", color: Color(0xFF0080FF)),
};

final Map<String, Tag> tagsById = {
  for(final tag in defaultTags.toList()) tag.id : tag,
};
