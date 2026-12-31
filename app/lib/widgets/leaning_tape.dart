import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A lone cassette leaning on a shelf, with one word on its label.
class LeaningTape extends StatelessWidget {
  const LeaningTape({super.key, required this.label});

  final String label;

  static const height = 260.0;

  @override
  Widget build(BuildContext context) {
    // Decoration only: the message near it says the same.
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: 0.21,
        alignment: Alignment.bottomRight,
        child: Container(
          width: 96,
          height: height,
          padding: const EdgeInsets.fromLTRB(10, 18, 10, 40),
          decoration: BoxDecoration(color: VideoClubColors.teal, borderRadius: BorderRadius.circular(8)),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(color: VideoClubColors.paper, borderRadius: BorderRadius.circular(4)),
            child: RotatedBox(
              quarterTurns: 3,
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleLarge!.copyWith(color: VideoClubColors.background),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
