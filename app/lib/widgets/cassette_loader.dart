import 'dart:math' as math;

import 'package:copycast_app/theme/tv_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The waiting screen of the video club: a cassette whose reels turn while it
/// rewinds. They stay still when the system asks to reduce motion.
class CassetteLoader extends StatefulWidget {
  const CassetteLoader({super.key, required this.caption});

  final String caption;

  @override
  State<CassetteLoader> createState() => _CassetteLoaderState();
}

class _CassetteLoaderState extends State<CassetteLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this, duration: const Duration(seconds: 2));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 600,
            height: 340,
            padding: const EdgeInsets.fromLTRB(60, 50, 60, 36),
            decoration: BoxDecoration(color: VideoClubColors.surface, borderRadius: BorderRadius.circular(24)),
            child: Column(
              children: [
                Container(
                  height: 170,
                  decoration: BoxDecoration(color: VideoClubColors.paper, borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [_reel(), _reel()],
                  ),
                ),
                const Spacer(),
                Container(
                  height: 44,
                  margin: const EdgeInsets.symmetric(horizontal: 60),
                  decoration: BoxDecoration(color: VideoClubColors.red, borderRadius: BorderRadius.circular(6)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
          Text(widget.caption, style: theme.textTheme.titleLarge!.copyWith(fontSize: 56)),
        ],
      ),
    );
  }

  Widget _reel() {
    return RotationTransition(
      turns: _turn,
      child: const CustomPaint(size: Size.square(120), painter: _ReelPainter()),
    );
  }
}

/// A dark disc with three light spokes.
class _ReelPainter extends CustomPainter {
  const _ReelPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(center, radius, Paint()..color = VideoClubColors.background);
    final spoke = Paint()
      ..color = VideoClubColors.paper
      ..strokeWidth = radius / 4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / 3;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(center + direction * radius * 0.12, center + direction * radius * 0.72, spoke);
    }
  }

  @override
  bool shouldRepaint(_ReelPainter old) => false;
}
