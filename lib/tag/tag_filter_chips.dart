import 'package:material_ui/material_ui.dart';
import 'tag.dart';

/// タグ1つ分のFilterChip
class TagFilterChip extends StatelessWidget {
  const TagFilterChip({
    super.key,
    required this.tag,
    required this.selected,
    required this.onSelected,
  });

  final Tag tag;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(tag.title),
      selected: selected,
      onSelected: onSelected,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: const EdgeInsets.fromLTRB(1, 4, 1, 4),
      showCheckmark: false,
      backgroundColor: tag.color ?? const Color(0xFFF8E8E7),
      selectedColor: const Color(0xE223FFFF),
    );
  }
}

/// FilterChipのリストを生成する
List<Widget> buildTagFilterChipItems({
  required List<Tag> tags,
  required Set<String> selectedTagIds,
  required ValueChanged<Set<String>> onChanged,
  bool showAllChip = false,
}) {
  final chips = <Widget>[];

  // すべて
  if (showAllChip) {
    chips.add(
      FilterChip(
        label: const Text('すべて'),
        selected: selectedTagIds.isEmpty,
        onSelected: (_) => onChanged(<String>{}),
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: const EdgeInsets.fromLTRB(1, 4, 1, 4),
        showCheckmark: false,
        backgroundColor: const Color(0xFFF8E8E7),
        selectedColor: const Color(0xE223FFFF),
      ),
    );
  }

  // 各タグ
  for (final tag in tags) {
    final selected = selectedTagIds.contains(tag.id);

    chips.add(
      TagFilterChip(
        tag: tag,
        selected: selected,
        onSelected: (isSelected) {
          final next = Set<String>.from(selectedTagIds);

          if (isSelected) {
            next.add(tag.id);
          } else {
            next.remove(tag.id);
          }

          onChanged(next);
        },
      ),
    );
  }

  return chips;
}