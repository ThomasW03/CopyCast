import 'package:copycast_app/features/home/media_shelf.dart';
import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/leaning_tape.dart';
import 'package:copycast_app/widgets/screen_header.dart';
import 'package:copycast_app/widgets/tv_button.dart';
import 'package:material_ui/material_ui.dart';

/// A section with no media: a lone cassette on a bare shelf, and the Back
/// button, which has the focus.
class EmptySection extends StatelessWidget {
  const EmptySection({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScreenHeader(title: title, rule: false),
          const SizedBox(height: 80),
          Padding(
            padding: const EdgeInsets.only(left: 144),
            child: Align(alignment: Alignment.centerLeft, child: LeaningTape(label: strings.soonTape)),
          ),
          const Padding(padding: EdgeInsets.symmetric(horizontal: 60), child: ShelfPlank()),
          const SizedBox(height: 56),
          Semantics(
            liveRegion: true,
            child: Text(
              strings.emptySection,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge!.copyWith(fontSize: 56),
            ),
          ),
          const SizedBox(height: 40),
          Center(
            child: TvButton(label: strings.back, autofocus: true, onActivate: () => Navigator.of(context).maybePop()),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}
