import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import 'common.dart';

class Countdown extends StatelessWidget {
  const Countdown(this.seconds, {super.key});
  final int seconds;
  @override
  Widget build(BuildContext context) {
    final cue = seconds == 0;
    return Semantics(
      liveRegion: true,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(seconds),
        tween: Tween(begin: 0, end: 1),
        duration: motion(context, cue ? 540 : 740),
        builder: (_, t, child) => Transform.scale(
          scale: 1 + sin(t * pi) * (cue ? .12 : .20),
          child: child,
        ),
        child: Text(
          cue ? 'せーの！' : '$seconds',
          style: font(cue ? 36 : 54, color: Palette.berry),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
