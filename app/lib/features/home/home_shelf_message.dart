import 'package:copycast_app/features/home/media_shelf.dart';
import 'package:copycast_app/widgets/leaning_tape.dart';
import 'package:material_ui/material_ui.dart';

/// What takes the place of the home shelf when it has nothing to show: a bare
/// plank, then a short title and, below it, an explanation or a button.
class HomeShelfMessage extends StatelessWidget {
  const HomeShelfMessage({super.key, required this.title, this.hint, this.action, this.leaningTape});

  final String title;
  final String? hint;
  final Widget? action;

  /// The word on a lone cassette leaning on the plank, or null for none.
  final String? leaningTape;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tape = leaningTape;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: LeaningTape.height + 20,
          width: double.infinity,
          child: tape == null
              ? null
              : Align(
                  alignment: Alignment.bottomLeft,
                  child: Padding(padding: const EdgeInsets.only(left: 48), child: LeaningTape(label: tape)),
                ),
        ),
        const ShelfPlank(),
        const SizedBox(height: 40),
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge!.copyWith(fontSize: 56)),
              if (hint != null)
                Text(hint!, style: theme.textTheme.bodyLarge!.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        if (action != null) ...[const SizedBox(height: 24), action!],
      ],
    );
  }
}
