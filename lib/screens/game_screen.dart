import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../models/game_settings.dart';
import '../models/game_session.dart';
import '../models/question.dart';
import '../controllers/game_controller.dart';
import '../controllers/settings_controller.dart';
import '../widgets/common.dart';
import '../widgets/countdown.dart';
import '../widgets/question_card.dart';
import 'answer_reveal_screen.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.pool, required this.settings});
  final List<Question> pool;
  final GameSettings settings;
  @override
  State<GameScreen> createState() => _GameState();
}

class _GameState extends State<GameScreen> {
  late GameController game;
  late AppLifecycleListener lifecycle;
  final added = <String>{};
  final scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    _newGame();
    lifecycle = AppLifecycleListener(
      onInactive: () => game.pause(),
      onHide: () => game.pause(),
    );
  }

  void _newGame([List<Question>? pool]) {
    added.clear();
    game = GameController(GameSession(pool ?? widget.pool, widget.settings));
  }

  void _again() {
    final state = AppScope.of(context);
    final pool = widget.settings.mode == null
        ? widget.pool.where((q) => state.favorites.contains(q.id)).toList()
        : widget.pool;
    if (!pool.any(widget.settings.matches)) {
      Navigator.pop(context);
      return;
    }
    game.dispose();
    setState(() => _newGame(pool));
  }

  @override
  void dispose() {
    lifecycle.dispose();
    game.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _home() => Navigator.popUntil(context, (route) => route.isFirst);
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return ListenableBuilder(
      listenable: game,
      builder: (context, _) {
        final session = game.session;
        // 画面履歴にはゲーム全体を1件として載せ、回答ごとのルートを作らない。
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (popped, _) {
            if (popped) return;
            if (session.finished) {
              _home();
            } else if (game.paused) {
              game.resume();
            } else {
              game.pause();
            }
          },
          child: session.finished
              ? ResultScreen(
                  answered: session.answered,
                  passed: session.passed,
                  favorites: session.questions
                      .where(
                        (q) =>
                            added.contains(q.id) &&
                            state.favorites.contains(q.id),
                      )
                      .toList(),
                  again: _again,
                  home: _home,
                )
              : game.paused
              ? _pause()
              : _play(state),
        );
      },
    );
  }

  Widget _pause() => Scaffold(
    body: PageBody(
      center: true,
      children: [
        Center(child: art('cats', 182)),
        const SizedBox(height: 20),
        Text('ひとやすみ', style: font(27), textAlign: TextAlign.center),
        const SizedBox(height: 30),
        PrimaryButton('つづける', game.resume, icon: Icons.play_arrow_rounded),
        const SizedBox(height: 12),
        TextButton(onPressed: game.end, child: const Text('ここで終了する')),
      ],
    ),
  );
  Widget _play(SettingsController state) {
    final session = game.session;
    final q = session.current;
    final n = session.number;
    final stage = session.stage;
    final choosing = stage == Stage.first || stage == Stage.second;
    void act(void Function() event) {
      game.act(() {
        state.feedback();
        event();
        if (scroll.hasClients) scroll.jumpTo(0);
        // 文字を拡大した画面でも数字と発声の合図を視界に入れる。
        if (session.stage == Stage.counting || session.stage == Stage.talk) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && scroll.hasClients) {
              scroll.jumpTo(scroll.position.maxScrollExtent);
            }
          });
        }
      });
    }

    void next({bool pass = false}) => act(() => session.advance(n, pass: pass));
    final player = stage == Stage.first
        ? '1人目 ・ ${state.player1}'
        : '2人目 ・ ${state.player2}';
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(q.mode.label),
        actions: [
          IconButton(
            tooltip: '一時停止・終了',
            onPressed: game.pause,
            icon: const Icon(Icons.pause_circle_outline_rounded, size: 31),
          ),
        ],
      ),
      body: PageBody(
        center: true,
        controller: scroll,
        children: [
          Row(
            children: [
              Text('$n / ${session.total} 問', style: font(15)),
              const SizedBox(width: 16),
              Expanded(
                child: LinearProgressIndicator(
                  value: n / session.total,
                  backgroundColor: Palette.cream,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (stage == Stage.handoff) ...[
            Center(child: art('letter', 124)),
            Text('答えを隠しました', style: font(22), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              '2人目の「${state.player2}」に\nスマートフォンを渡してね。',
              textAlign: TextAlign.center,
              style: font(18, bold: false),
            ),
            const SizedBox(height: 36),
            PrimaryButton('受け取ったよ', () => act(session.receive)),
          ] else ...[
            if (choosing) ...[
              Text(
                player,
                style: font(20, color: Palette.berry),
                textAlign: TextAlign.center,
              ),
              const Text('相手に見えないように、好きな方をタップ', textAlign: TextAlign.center),
              const SizedBox(height: 12),
            ],
            Entrance(
              key: ValueKey((q.id, choosing ? stage : null)),
              child: QuestionCard(
                q,
                compact: stage == Stage.reveal,
                onFavorite: (liked) {
                  if (liked) {
                    added.add(q.id);
                  } else {
                    added.remove(q.id);
                  }
                },
                choose: choosing ? (i) => act(() => session.choose(i)) : null,
              ),
            ),
            const SizedBox(height: 18),
            if (stage == Stage.thinking) ...[
              Text(
                'ふたりで答えを考えてね',
                textAlign: TextAlign.center,
                style: font(16, bold: false),
              ),
              const SizedBox(height: 15),
              PrimaryButton('準備できた！', () => act(session.ready)),
            ],
            if (stage == Stage.counting || stage == Stage.talk)
              Countdown(session.remaining),
            if (stage == Stage.reveal) AnswerRevealScreen(session.revealed!),
            if (stage == Stage.counting) const SizedBox(height: 86),
            if (stage == Stage.talk || stage == Stage.reveal) ...[
              if (stage == Stage.talk)
                Text(
                  '声に出して、自由に話そう',
                  style: font(16, bold: false),
                  textAlign: TextAlign.center,
                ),
              const SizedBox(height: 16),
              PrimaryButton(
                n == session.total ? 'ゲームを終える' : '次の質問',
                next,
                icon: Icons.arrow_forward_rounded,
              ),
            ],
          ],
          if (stage != Stage.reveal) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => next(pass: true),
              icon: const Icon(Icons.skip_next_rounded),
              label: const Text('パス'),
            ),
          ],
        ],
      ),
    );
  }
}
