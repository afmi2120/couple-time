import 'dart:math';

import 'question.dart';
import 'game_settings.dart';

enum Stage {
  thinking,
  counting,
  talk,
  first,
  handoff,
  second,
  reveal,
  finished,
}

typedef Answers = ({String first, String second});

/// 1回のプレイで使う質問を最初に確定する。UIにも時計にも依存しない。
class GameSession {
  GameSession(Iterable<Question> pool, this.settings, {Random? random}) {
    final seen = <String>{};
    final deck = pool
        .where(settings.matches)
        .where((q) => seen.add(q.id))
        .toList();
    if (deck.isEmpty) throw StateError('質問がありません');
    if (settings.shuffle) deck.shuffle(random);
    questions = List.unmodifiable(
      settings.limit == 0 ? deck : deck.take(settings.limit),
    );
    _prepare();
  }
  final GameSettings settings;
  late final List<Question> questions;
  late Stage _stage;
  int _index = 0, _passed = 0, _remaining = 0;
  int? _hidden;
  Answers? _revealed;
  Stage get stage => _stage;
  int get remaining => _remaining;
  int get number => _index + 1;
  int get passed => _passed;
  int get answered => _index - _passed;
  int get total => questions.length;
  bool get finished => stage == Stage.finished;
  Question get current => questions[_index];
  Answers? get revealed => _revealed;
  bool get holdingAnswer => _hidden != null;

  void _prepare() {
    _stage = settings.secret && current.mode == Mode.choice
        ? Stage.first
        : Stage.thinking;
  }

  void ready() {
    if (stage != Stage.thinking) return;
    _remaining = settings.seconds;
    _stage = _remaining == 0 ? Stage.talk : Stage.counting;
  }

  void tick() {
    if (stage == Stage.counting && --_remaining == 0) _stage = Stage.talk;
  }

  void choose(int option) {
    if (option != 0 && option != 1) return;
    if (stage == Stage.first) {
      _hidden = option;
      _stage = Stage.handoff;
    } else if (stage == Stage.second) {
      final choices = current.choices;
      _revealed = (first: choices[_hidden!], second: choices[option]);
      _hidden = null;
      _stage = Stage.reveal;
    }
  }

  void receive() {
    if (stage == Stage.handoff) _stage = Stage.second;
  }

  void _discard() {
    _hidden = null;
    _revealed = null;
    _remaining = 0;
  }

  // UIから渡された番号が古ければ、二度目の操作として無視する。
  void advance(int expected, {bool pass = false}) {
    if (finished || expected != number) return;
    final completed = stage == Stage.reveal || stage == Stage.talk;
    if (!pass && !completed) return;
    if (pass && stage == Stage.reveal) return;
    if (pass) _passed++;
    _discard();
    if (++_index == total) {
      _stage = Stage.finished;
    } else {
      _prepare();
    }
  }

  void finish() {
    if (finished) return;
    if (stage == Stage.talk || stage == Stage.reveal) _index++;
    _discard();
    _stage = Stage.finished;
  }
}
