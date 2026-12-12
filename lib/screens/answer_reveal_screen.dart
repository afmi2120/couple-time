import 'package:material_ui/material_ui.dart';

import '../controllers/settings_controller.dart';
import '../core/theme.dart';
import '../models/game_session.dart';
import '../widgets/common.dart';

class AnswerRevealScreen extends StatelessWidget {
  const AnswerRevealScreen(this.answers, {super.key});
  final Answers answers;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    Widget choice(int n, String name, String answer) => Sheet(
      color: Palette.washes[n - 1],
      pad: 16,
      child: Column(
        children: [
          Text('$n人目 ・ $name', textAlign: TextAlign.center, style: font(15)),
          const SizedBox(height: 5),
          Text(
            answer,
            textAlign: TextAlign.center,
            style: font(24, color: Palette.chocolate),
          ),
        ],
      ),
    );
    return Entrance(
      scale: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          choice(1, state.player1, answers.first),
          const SizedBox(height: 12),
          choice(2, state.player2, answers.second),
          const SizedBox(height: 20),
          Text(
            answers.first == answers.second ? '一緒だね！' : '新しい発見だね！理由を話してみよう',
            textAlign: TextAlign.center,
            style: font(20, color: Palette.berry),
          ),
        ],
      ),
    );
  }
}
