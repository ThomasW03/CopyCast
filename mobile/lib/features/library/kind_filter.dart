import 'package:copycast_remote/api/api.dart';
import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:copycast_remote/widgets/media_kind_label.dart';
import 'package:material_ui/material_ui.dart';

/// A row of chips to show one kind of media, or all of them.
class KindFilter extends StatelessWidget {
  const KindFilter({super.key, required this.selected, required this.onSelected});

  /// Null shows every kind.
  final MediaKind? selected;
  final ValueChanged<MediaKind?> onSelected;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          _chip(texts.allKinds, null),
          for (final kind in MediaKind.values) _chip(mediaKindLabel(texts, kind), kind),
        ],
      ),
    );
  }

  Widget _chip(String label, MediaKind? kind) {
    return ChoiceChip(label: Text(label), selected: selected == kind, onSelected: (_) => onSelected(kind));
  }
}
