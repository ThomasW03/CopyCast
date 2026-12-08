import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The look of one home entry: the label of an aisle of the video club,
/// red when it is the current one.
class SectionTab extends StatelessWidget {
  const SectionTab({super.key, required this.label, required this.current});

  final String label;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
      decoration: BoxDecoration(
        color: current ? VideoClubColors.red : VideoClubColors.cream,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleLarge!.copyWith(
              color: current ? VideoClubColors.paper : VideoClubColors.background,
            ),
      ),
    );
  }
}
