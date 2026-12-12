import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:couple_time/models/game_session.dart';
import 'package:couple_time/models/game_settings.dart';
import 'package:couple_time/models/question.dart';
import 'package:couple_time/repositories/question_repository.dart';
import 'package:couple_time/controllers/game_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final source = File('assets/questions/questions_ja.json').readAsStringSync();
  final repo = QuestionRepository.parse(source);
  final pool = repo.all;
  final choice = pool.firstWhere((q) => q.mode == Mode.choice);
  GameSession secret() =>
      GameSession([choice], const GameSettings(secret: true));
  test('同梱JSONは200問以上。ID、本文、二択の組、分類をすべて検証', () {
    expect(pool.length, greaterThanOrEqualTo(200));
    expect(pool.map((q) => q.id).toSet(), hasLength(pool.length));
    expect(pool.map((q) => q.text).toSet(), hasLength(pool.length));
    expect(pool.map((q) => q.category).toSet(), containsAll(Category.values));
    for (final mode in Mode.values) {
      expect(
        pool.where((q) => q.mode == mode).map((q) => q.mood).toSet(),
        containsAll(Mood.values),
      );
    }
    for (final q in pool) {
      expect(q.choices, hasLength(q.mode == Mode.choice ? 2 : 0));
    }
  });
  test('同じ暦日ならおすすめは固定', () {
    expect(
      repo.daily(DateTime(2026, 5, 4)),
      repo.daily(DateTime(2026, 5, 4, 23, 59)),
    );
    expect(
      repo.daily(DateTime(2026, 5, 5)),
      isNot(repo.daily(DateTime(2026, 5, 4))),
    );
  });
  final sample = (jsonDecode(source) as List).first as Map<String, dynamic>;
  for (final bad in [
    [
      sample,
      {...sample, 'text': '別の質問'},
    ],
    [
      sample,
      {...sample, 'id': 'other'},
    ],
    [
      {...sample, 'category': 'x'},
    ],
    [
      {...sample, 'mode': 'x'},
    ],
    [
      {...sample, 'mood': 'x'},
    ],
    [
      {
        ...sample,
        'mode': 'choice',
        'choices': ['1'],
      },
    ],
    [
      {
        ...sample,
        'mode': 'choice',
        'choices': ['1', '1'],
      },
    ],
    [
      {
        ...sample,
        'mode': 'choice',
        'choices': ['1', '2', '3'],
      },
    ],
  ].indexed) {
    test(
      '不正なデータを拒否 ${bad.$1}',
      () => expect(
        () => QuestionRepository.parse(jsonEncode(bad.$2)),
        throwsFormatException,
      ),
    );
  }
  test('モードを絞り込む', () {
    for (final m in Mode.values) {
      expect(
        GameSession(
          pool,
          GameSettings(mode: m),
        ).questions.every((q) => q.mode == m),
        isTrue,
      );
    }
  });
  test('カテゴリーの和集合と雰囲気を同時に指定', () {
    const settings = GameSettings(
      categories: {Category.first, Category.date},
      mood: Mood.cozy,
      limit: 0,
      shuffle: false,
    );
    final expected = pool.where(
      (q) =>
          (q.category == Category.date || q.category == Category.first) &&
          q.mood == Mood.cozy,
    );
    expect(GameSession(pool, settings).questions, orderedEquals(expected));
  });
  test('シャッフルは並びを変え、元のデータを変更しない', () {
    final before = pool.toList();
    final shuffled = GameSession(
      pool,
      const GameSettings(limit: 0),
      random: Random(42),
    ).questions;
    expect(shuffled, isNot(orderedEquals(before)));
    expect(shuffled, unorderedEquals(before));
    expect(pool, orderedEquals(before));
  });
  test('上限と不足、0件', () {
    for (final n in limits) {
      expect(
        GameSession(pool, GameSettings(limit: n)).total,
        n == 0 ? pool.length : n,
      );
    }
    expect(GameSession(pool.take(2), const GameSettings()).total, 2);
    expect(() => GameSession([], const GameSettings()), throwsStateError);
    expect(
      () => GameSession([choice], const GameSettings(mode: Mode.future)),
      throwsStateError,
    );
  });
  test('無制限でも同じIDを再出題しない。古いボタンからのパスを無視', () {
    final session = GameSession([
      ...pool,
      ...pool,
    ], const GameSettings(limit: 0, seconds: 0));
    final seen = <String>{};
    for (var i = 1; i <= pool.length; i++) {
      expect(seen.add(session.current.id), isTrue);
      if (i.isOdd) {
        session.advance(i, pass: true);
      } else {
        session.ready();
        session.advance(i);
      }
      session.advance(i, pass: true);
    }
    expect(session.finished, isTrue);
    expect(session.passed, (pool.length + 1) ~/ 2);
    expect(session.answered, pool.length ~/ 2);
  });
  test('準備→カウントダウン→発声。オフなら直ちに発声', () {
    for (final n in countdowns) {
      final game = GameSession([choice], GameSettings(seconds: n))..ready();
      for (int i = n; i > 0; i--) {
        expect(game.remaining, i);
        game.tick();
      }
      expect(game.stage, Stage.talk);
      game.advance(1);
      expect(game.finished, isTrue);
    }
  });
  test('二人目が答えるまで非公開。公開後は回答を次に渡さない', () {
    final game = secret()
      ..choose(1)
      ..choose(0);
    expect(game.stage, Stage.handoff);
    expect(game.holdingAnswer, isTrue);
    expect(game.revealed, isNull);
    game.receive();
    expect(game.revealed, isNull);
    game.choose(0);
    expect(game.holdingAnswer, isFalse);
    expect(game.revealed, (
      first: choice.choices[1],
      second: choice.choices[0],
    ));
    game.advance(1);
    expect(game.revealed, isNull);
  });
  test('パス、途中終了、破棄時に秘密を残さない', () {
    for (final step in [0, 1, 2, 3]) {
      final game = secret()..choose(0);
      if (step > 0) game.receive();
      if (step == 3) game.choose(1);
      if (step == 0) {
        game.advance(1, pass: true);
      } else if (step == 1) {
        GameController(game).dispose();
      } else {
        game.finish();
      }
      expect(game.holdingAnswer, isFalse);
      expect(game.revealed, isNull);
      expect(game.finished, isTrue);
    }
  });
  testWidgets('連打を防ぎ、一時停止で時計を止め、終了後に再始動しない', (tester) async {
    final c = GameController(GameSession(pool, const GameSettings(seconds: 5)));
    c.act(c.session.ready);
    c.act(() => c.session.advance(1, pass: true));
    await tester.pump(const Duration(seconds: 1));
    expect(c.session.remaining, 4);
    c.pause();
    await tester.pump(const Duration(seconds: 6));
    expect(c.session.remaining, 4);
    c.resume();
    await tester.pump(const Duration(seconds: 1));
    expect(c.session.remaining, 3);
    c.end();
    await tester.pump(const Duration(seconds: 10));
    expect(c.session.finished, isTrue);
    expect(c.session.remaining, 0);
    c.dispose();
  });
}
