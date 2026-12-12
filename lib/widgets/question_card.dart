import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../models/question.dart';
import 'common.dart';
import 'favorite_button.dart';

class QuestionCard extends StatelessWidget {
  const QuestionCard(
    this.question, {
    super.key,
    required this.onFavorite,
    this.choose,
    this.compact = false,
  });
  final Question question;
  final ValueChanged<bool> onFavorite;
  final ValueChanged<int>? choose;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final q = question;
    final pair = q.choices.isNotEmpty;
    return Sheet(
      pad: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  q.category.label,
                  style: font(15, color: Palette.berry),
                ),
              ),
              FavoriteButton(q.id, onChanged: onFavorite),
            ],
          ),
          if (!compact) ...[
            if (!pair) Center(child: art(q.mode.name, 92)),
            Padding(
              padding: EdgeInsets.symmetric(
                vertical: pair ? 13 : 28,
                horizontal: 6,
              ),
              child: Text(
                pair && q.choices.every(q.text.contains) ? 'どっちが好き？' : q.text,
                style: font(pair ? 22 : 25, color: Palette.chocolate),
                textAlign: TextAlign.center,
              ),
            ),
            if (pair)
              for (final i in [0, 1])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Material(
                    borderRadius: BorderRadius.circular(17),
                    clipBehavior: Clip.antiAlias,
                    color: Palette.washes[i],
                    child: InkWell(
                      enableFeedback: false,
                      onTap: choose == null ? null : () => choose!(i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 16,
                        ),
                        child: Text(
                          q.choices[i],
                          style: font(21),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                ),
          ] else
            Text(q.text, style: font(16), textAlign: TextAlign.center),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
