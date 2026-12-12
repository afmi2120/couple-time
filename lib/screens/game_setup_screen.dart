import 'package:material_ui/material_ui.dart';

import '../controllers/settings_controller.dart';
import '../models/game_settings.dart';
import '../models/question.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'game_screen.dart';
import 'player_setup_screen.dart';

class GameSetupScreen extends StatefulWidget {
  const GameSetupScreen({super.key, required this.mode});
  final Mode? mode;
  @override
  State<GameSetupScreen> createState() => _SetupState();
}

class _SetupState extends State<GameSetupScreen> {
  Mode? mode;
  final selected = <Category>{};
  Mood? mood;
  late bool secret, shuffle;
  late int seconds, limit;
  bool initialized = false, starting = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      seconds = AppScope.of(context).seconds;
      _select(widget.mode);
      initialized = true;
    }
  }

  void _select(Mode? newMode) {
    mode = newMode;
    final preset = AppScope.of(context).preset(mode);
    final state = AppScope.of(context);
    selected
      ..clear()
      ..addAll(
        preset.categories.where(
          (category) => state.questions.all.any(
            (q) =>
                q.category == category &&
                (newMode == null
                    ? state.favorites.contains(q.id)
                    : q.mode == newMode),
          ),
        ),
      );
    mood = preset.mood;
    secret = preset.secret;
    shuffle = preset.shuffle;
    limit = preset.limit;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final mixed = mode == null;
    final pool = state.questions.all
        .where((q) => !mixed || state.favorites.contains(q.id))
        .toList();
    final candidates = pool.where((q) => mixed || mode == q.mode).toList();
    final settings = GameSettings(
      mode: mode,
      categories: Set.unmodifiable(selected),
      mood: mood,
      limit: limit,
      seconds: seconds,
      shuffle: shuffle,
      secret: secret,
    );
    final count = candidates.where(settings.matches).length;
    final hasChoice = candidates.any((q) => q.mode == Mode.choice);
    final showClock = !(secret && mode == Mode.choice);
    final message = count == 0
        ? '該当する質問がありません。条件を変えてみてね。'
        : limit > count
        ? '該当する質問は$count問です。全$count問で遊べます。'
        : '$count問の中から${limit == 0 ? 'すべて' : '$limit問'}を出題';
    void start() {
      if (starting || count == 0) return;
      starting = true;
      state.feedback();
      state.remember(settings);
      open(context, GameScreen(pool: pool, settings: settings), replace: true);
    }

    return Scaffold(
      appBar: AppBar(title: Text(mixed ? 'お気に入りで遊ぶ' : 'ゲーム設定')),
      body: PageBody(
        children: [
          Sheet(
            pad: 16,
            color: mixed ? Palette.washes[0] : Palette.washes[mode!.index],
            child: Column(
              children: [
                if (mixed)
                  Text('お気に入りの質問だけで遊ぼう', style: font(17))
                else
                  Row(
                    children: [
                      art(mode!.name, 62),
                      const SizedBox(width: 14),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<Mode>(
                            value: mode,
                            isExpanded: true,
                            itemHeight: null,
                            style: font(18),
                            items: [
                              for (final m in Mode.values)
                                DropdownMenuItem(
                                  value: m,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 9,
                                    ),
                                    child: Text(m.label),
                                  ),
                                ),
                            ],
                            onChanged: (v) => setState(() => _select(v)),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (!mixed)
                  Text(mode!.description, style: font(14, bold: false)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (hasChoice) ...[
            Field(
              mixed ? '二択の回答方式' : '回答方式',
              Options(
                {false: '口頭回答', true: '秘密回答'},
                (b) => b == secret,
                (v) => setState(() => secret = v),
              ),
            ),
            if (secret)
              Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Text(
                  '1人ずつ選んで、ふたりの答えを同時に公開します。',
                  style: font(14, bold: false),
                ),
              ),
          ],
          Sheet(
            pad: 0,
            child: ListTile(
              leading: const Icon(Icons.people_outline_rounded),
              title: Text(
                '${state.player1} ・ ${state.player2}',
                style: font(16),
              ),
              subtitle: const Text('名前を変更する（任意）'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => open(context, const PlayerSetupScreen()),
            ),
          ),
          const SizedBox(height: 20),
          Field(
            'カテゴリー（複数選択可）',
            Options<Category?>(
              {
                null: 'すべておまかせ',
                for (final c in Category.values)
                  if (candidates.any((q) => q.category == c)) c: c.label,
              },
              (v) => v == null ? selected.isEmpty : selected.contains(v),
              (v) => setState(() {
                if (v == null) {
                  selected.clear();
                } else if (!selected.remove(v)) {
                  selected.add(v);
                }
              }),
            ),
          ),
          Field(
            '質問の雰囲気',
            Options<Mood?>(
              {null: 'すべて', for (final m in Mood.values) m: m.label},
              (v) => mood == v,
              (v) => setState(() => mood = v),
            ),
          ),
          Field(
            '出題数',
            Options(
              {for (final n in limits) n: n == 0 ? '無制限' : '$n問'},
              (v) => v == limit,
              (v) => setState(() => limit = v),
            ),
          ),
          if (showClock)
            Field(
              'カウントダウン',
              countdownOptions(seconds, (v) => setState(() => seconds = v)),
            ),
          Field(
            '出題順',
            Options(
              {true: 'ランダム', false: '順番'},
              (v) => v == shuffle,
              (v) => setState(() => shuffle = v),
            ),
          ),
          Text('答えたくないときは、いつでもパスできます。', style: font(14, bold: false)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: font(14, color: Palette.berry),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: PrimaryButton(
                  'ゲームをはじめる',
                  count == 0 ? null : start,
                  icon: Icons.play_arrow_rounded,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
