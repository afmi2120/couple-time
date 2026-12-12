import 'package:material_ui/material_ui.dart';

import '../models/question.dart';
import '../core/theme.dart';
import 'common.dart';

class ModeCard extends StatelessWidget {
  const ModeCard(
    this.mode, {
    super.key,
    required this.vertical,
    required this.onTap,
  });
  final Mode mode;
  final bool vertical;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final i = mode.index;
    final accent = Palette.tints[i];
    final arrow = DecoratedBox(
      decoration: BoxDecoration(
        color: Palette.white.withValues(alpha: .8),
        shape: BoxShape.circle,
      ),
      child: Padding(
        padding: EdgeInsets.all(vertical ? 2 : 5),
        child: Icon(
          Icons.chevron_right_rounded,
          color: accent,
          size: vertical ? 19 : 24,
        ),
      ),
    );
    final title = Text(
      mode.label,
      textAlign: vertical ? TextAlign.center : TextAlign.left,
      style: font(vertical ? 16 : 21, color: Palette.chocolate),
    );
    return Semantics(
      button: true,
      child: Sheet(
        onTap: onTap,
        pad: 0,
        color: Palette.washes[i],
        child: vertical
            ? Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 19, 4, 19),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          art(mode.name, 98),
                          const SizedBox(height: 6),
                          title,
                        ],
                      ),
                    ),
                  ),
                  Positioned(right: 9, top: 9, child: arrow),
                ],
              )
            : Padding(
                padding: const EdgeInsets.fromLTRB(17, 20, 17, 20),
                child: Row(
                  children: [
                    art(mode.name, 124),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          title,
                          const SizedBox(height: 6),
                          Text(mode.description, style: font(14, bold: false)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    arrow,
                  ],
                ),
              ),
      ),
    );
  }
}
