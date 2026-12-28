import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// The volume of the big screen, from 0 to 100.
///
/// The slider sends the level when the finger lifts, not on every move, so
/// the daemon gets one command per change.
class VolumeControl extends StatefulWidget {
  const VolumeControl({super.key, required this.volume, required this.onChanged});

  final int volume;
  final ValueChanged<int> onChanged;

  /// How much the minus and plus buttons change the volume.
  static const step = 5;

  @override
  State<VolumeControl> createState() => _VolumeControlState();
}

class _VolumeControlState extends State<VolumeControl> {
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    final volume = widget.volume;
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.volume_down),
          tooltip: texts.volumeDown,
          onPressed: volume > 0 ? () => widget.onChanged((volume - VolumeControl.step).clamp(0, 100)) : null,
        ),
        Expanded(
          child: Slider(
            value: _dragging ?? volume.toDouble(),
            max: 100,
            divisions: 100,
            label: '${(_dragging ?? volume).round()}',
            semanticFormatterCallback: (value) => texts.volumeLevel(value.round()),
            onChanged: (value) => setState(() => _dragging = value),
            onChangeEnd: (value) {
              setState(() => _dragging = null);
              widget.onChanged(value.round());
            },
          ),
        ),
        IconButton(
          icon: const Icon(Icons.volume_up),
          tooltip: texts.volumeUp,
          onPressed: volume < 100 ? () => widget.onChanged((volume + VolumeControl.step).clamp(0, 100)) : null,
        ),
      ],
    );
  }
}
