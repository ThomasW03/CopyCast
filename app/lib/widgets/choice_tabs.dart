import 'package:copycast_app/features/home/section_tab.dart';
import 'package:copycast_app/focus/tv_focusable.dart';
import 'package:material_ui/material_ui.dart';

/// A row of labels of which one is chosen, such as the seasons of a series or
/// the values of a setting. The chosen label is red. Moving the focus does not
/// choose: the user activates a label to choose it.
class ChoiceTabs extends StatelessWidget {
  const ChoiceTabs({super.key, required this.labels, required this.selected, required this.onSelect});

  final List<String> labels;

  /// Index of the chosen label.
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 20,
      runSpacing: 20,
      children: [
        for (final (index, label) in labels.indexed)
          TvFocusable(
            label: label,
            selected: index == selected,
            onActivate: () => onSelect(index),
            child: SectionTab(label: label, current: index == selected),
          ),
      ],
    );
  }
}
