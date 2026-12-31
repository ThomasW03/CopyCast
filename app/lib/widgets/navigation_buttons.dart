import 'package:copycast_app/l10n/app_localizations.dart';
import 'package:copycast_app/widgets/tv_button.dart';
import 'package:material_ui/material_ui.dart';

/// Returns to the previous screen.
class BackTvButton extends StatelessWidget {
  const BackTvButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TvButton(label: AppLocalizations.of(context)!.back, onActivate: () => Navigator.of(context).maybePop());
  }
}

/// Returns to the first screen, however deep the user is.
class HomeTvButton extends StatelessWidget {
  const HomeTvButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TvButton(
      label: AppLocalizations.of(context)!.home,
      onActivate: () => Navigator.of(context).popUntil((route) => route.isFirst),
    );
  }
}
