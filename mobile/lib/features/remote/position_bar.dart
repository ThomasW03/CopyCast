import 'package:copycast_remote/l10n/app_localizations.dart';
import 'package:copycast_remote/widgets/duration_format.dart';
import 'package:material_ui/material_ui.dart';

/// Where the media is, as a bar the user can drag to seek.
class PositionBar extends StatefulWidget {
  const PositionBar({
    super.key,
    required this.position,
    required this.duration,
    required this.enabled,
    required this.onSeek,
  });

  final Duration position;

  /// Null when the length of the media is unknown: the bar cannot be dragged.
  final Duration? duration;
  final bool enabled;
  final ValueChanged<Duration> onSeek;

  @override
  State<PositionBar> createState() => _PositionBarState();
}

class _PositionBarState extends State<PositionBar> {
  /// The position under the finger while dragging, in milliseconds.
  double? _dragging;

  @override
  Widget build(BuildContext context) {
    final texts = AppLocalizations.of(context)!;
    final duration = widget.duration;
    final max = duration == null || duration == Duration.zero ? 1.0 : duration.inMilliseconds.toDouble();
    final value = (_dragging ?? widget.position.inMilliseconds.toDouble()).clamp(0.0, max);
    final shown = Duration(milliseconds: value.round());
    final canSeek = widget.enabled && duration != null && duration > Duration.zero;
    return Column(
      children: [
        Slider(
          value: value,
          max: max,
          semanticFormatterCallback: (_) =>
              texts.positionOf(formatClock(shown), formatClock(duration ?? Duration.zero)),
          onChanged: canSeek ? (value) => setState(() => _dragging = value) : null,
          onChangeEnd: canSeek
              ? (value) {
                  setState(() => _dragging = null);
                  widget.onSeek(Duration(milliseconds: value.round()));
                }
              : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text(formatClock(shown)), Text(duration == null ? '--:--' : formatClock(duration))],
            ),
          ),
        ),
      ],
    );
  }
}
