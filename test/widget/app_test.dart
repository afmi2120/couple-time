import 'dart:io';

import 'package:couple_time/app.dart';
import 'package:couple_time/controllers/settings_controller.dart';
import 'package:couple_time/models/game_settings.dart';
import 'package:couple_time/models/question.dart';
import 'package:couple_time/repositories/question_repository.dart';
import 'package:couple_time/repositories/settings_repository.dart';
import 'package:couple_time/screens/game_setup_screen.dart';
import 'package:couple_time/screens/game_screen.dart';
import 'package:couple_time/widgets/question_card.dart';
import 'package:couple_time/widgets/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

class LocalStore implements SettingsRepository {
  String? data;
  @override
  Future<String?> read() async => data;
  @override
  Future<void> write(String? value) async {
    data = value;
  }
}

final questions = QuestionRepository.parse(
  File('assets/questions/questions_ja.json').readAsStringSync(),
);

Future<SettingsController> launch(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  double scale = 1,
  LocalStore? repo,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  final state = SettingsController(questions, repo ?? LocalStore())
    ..vibration = false;
  await state.load();
  await tester.pumpWidget(CoupleTimeApp(settings: state));
  await tester.pumpAndSettle();
  return state;
}

Future<void> press(WidgetTester t, Finder finder) async {
  final target = finder.first;
  await t.ensureVisible(target);
  await t.pumpAndSettle();
  await t.tap(target);
  await t.pumpAndSettle();
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> tap(WidgetTester t, String text) => press(t, find.text(text));

void main() {
  testWidgets('ホームの表示と今日の質問のお気に入り・解除', (t) async {
    final db = LocalStore();
    final state = await launch(t, repo: db);
    expect(find.text('ふたりの時間。'), findsOneWidget);
    expect(find.text('今日のおすすめ質問'), findsOneWidget);
    await press(t, find.byTooltip('お気に入りに追加'));
    expect(state.favorites, hasLength(1));
    final restored = SettingsController(questions, db);
    await restored.load();
    expect(restored.favorites, state.favorites);
    await tap(t, 'お気に入り');
    await press(t, find.byTooltip('お気に入りから外す'));
    expect(state.favorites, isEmpty);
    expect(find.text('お気に入りはまだありません'), findsOneWidget);
    restored.dispose();
  });
  for (final m in Mode.values) {
    testWidgets('${m.label}の設定・順番出題・一時停止・終了・再開', (t) async {
      await launch(t);
      await tap(t, m.label);
      expect(find.byType(GameSetupScreen), findsOneWidget);
      await tap(t, '順番');
      await tap(t, '10問');
      await tap(t, 'ゲームをはじめる');
      expect(find.byType(GameScreen), findsOneWidget);
      expect(find.text('1 / 10 問'), findsOneWidget);
      expect(
        t.widget<QuestionCard>(find.byType(QuestionCard)).question,
        questions.all.firstWhere((q) => q.mode == m),
      );
      await tap(t, 'パス');
      expect(find.text('2 / 10 問'), findsOneWidget);
      await press(t, find.byTooltip('一時停止・終了'));
      await tap(t, 'ここで終了する');
      expect(find.text('回答 0問　・　パス 1問'), findsOneWidget);
      await tap(t, 'もう一度遊ぶ');
      expect(find.text('1 / 10 問'), findsOneWidget);
    });
  }
  testWidgets('カウントダウン、次の質問、パス、結果とホーム', (t) async {
    await launch(t);
    await tap(t, 'せーので答えよう');
    await tap(t, 'ゲームをはじめる');
    await press(t, find.byTooltip('お気に入りに追加'));
    final first = t.widget<QuestionCard>(find.byType(QuestionCard)).question;
    await t.tap(find.text('準備できた！'));
    await t.pump();
    for (final n in ['3', '2', '1']) {
      expect(find.text(n), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
    }
    expect(find.text('せーの！'), findsOneWidget);
    await tap(t, '次の質問');
    for (var i = 0; i < 4; i++) {
      await tap(t, 'パス');
    }
    expect(find.text('遊んだ質問　5問'), findsOneWidget);
    expect(find.text('回答 1問　・　パス 4問'), findsOneWidget);
    expect(find.text(first.text), findsOneWidget);
    await tap(t, 'ホームに戻る');
    expect(find.text('ふたりの時間。'), findsOneWidget);
  });
  testWidgets('秘密回答は受け渡し中、戻る操作、2人目の回答前も隠す', (t) async {
    final db = LocalStore();
    await launch(t, repo: db);
    await tap(t, 'どっちが好き？');
    await tap(t, '秘密回答');
    await tap(t, '順番');
    await tap(t, 'ゲームをはじめる');
    await tap(t, '手をつなぐ');
    expect(find.text('答えを隠しました'), findsOneWidget);
    expect(find.text('手をつなぐ', skipOffstage: false), findsNothing);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.text('ひとやすみ'), findsOneWidget);
    await tap(t, 'つづける');
    await tap(t, '受け取ったよ');
    expect(find.text('2人目 ・ パートナー'), findsOneWidget);
    expect(find.text('手をつなぐ'), findsOneWidget);
    expect(find.text('1人目 ・ あなた'), findsNothing);
    await tap(t, 'ハグする');
    expect(find.text('新しい発見だね！理由を話してみよう'), findsOneWidget);
    expect(find.text('手をつなぐ'), findsOneWidget);
    expect(find.text('ハグする'), findsOneWidget);
    expect(db.data, isNot(contains('ハグする')));
    await tap(t, '次の質問');
    expect(find.text('ハグする', skipOffstage: false), findsNothing);
    await tap(t, '会いたい');
    await tap(t, '受け取ったよ');
    await tap(t, '会いたい');
    expect(find.text('一緒だね！'), findsOneWidget);
  });
  testWidgets('0問なら開始不可。不足時は実際の数を表示', (t) async {
    await launch(t);
    await tap(t, 'せーので答えよう');
    await tap(t, '第一印象');
    await tap(t, 'ほのぼの');
    expect(t.widget<PrimaryButton>(find.byType(PrimaryButton)).onTap, isNull);
    await tap(t, 'すべて');
    expect(find.textContaining('全2問'), findsOneWidget);
    await tap(t, 'ゲームをはじめる');
    expect(find.text('1 / 2 問'), findsOneWidget);
  });
  testWidgets('お気に入りだけを使う。カウントダウンなしで完了', (t) async {
    final state = await launch(t);
    final q = questions.all.last;
    state.toggle(q.id);
    await t.pumpAndSettle();
    await tap(t, 'お気に入り');
    await tap(t, 'お気に入りで遊ぶ');
    await tap(t, 'オフ');
    await tap(t, 'ゲームをはじめる');
    expect(find.text(q.text), findsOneWidget);
    await tap(t, '準備できた！');
    expect(find.text('せーの！'), findsOneWidget);
    await tap(t, 'ゲームを終える');
    expect(find.text('遊んだ質問　1問'), findsOneWidget);
  });
  for (final scale in [1.0, 1.6, 2.0]) {
    testWidgets('320×568、文字倍率$scaleでホーム・設定・プレイを表示', (t) async {
      await launch(t, size: const Size(320, 568), scale: scale);
      expect(t.takeException(), isNull);
      await tap(t, 'これからのふたり');
      expect(t.takeException(), isNull);
      await tap(t, 'ゲームをはじめる');
      expect(t.takeException(), isNull);
      await tap(t, 'パス');
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('名前・設定の復元と全削除', (t) async {
    final db = LocalStore();
    final s = await launch(t, repo: db);
    await press(t, find.byTooltip('設定'));
    await tap(t, 'ふたりの名前');
    await t.enterText(find.byType(TextField).first, '  ねこ  ');
    await tap(t, '保存する');
    await tap(t, '5秒');
    await tap(t, 'アニメーション');
    final restored = SettingsController(questions, db);
    await restored.load();
    expect(restored.player1, 'ねこ');
    expect(restored.player2, 'パートナー');
    expect(restored.seconds, 5);
    expect(restored.animations, isFalse);
    await tap(t, '保存データを削除');
    await tap(t, '削除する');
    expect(db.data, isNull);
    expect(s.player1, 'あなた');
    restored.dispose();
  });
  test('保存設定はモード別に復元', () async {
    final db = LocalStore();
    final s = SettingsController(questions, db);
    s.remember(
      const GameSettings(
        mode: Mode.choice,
        categories: {Category.shy},
        secret: true,
        mood: Mood.thrill,
      ),
    );
    await s.save();
    final other = SettingsController(questions, db);
    await other.load();
    expect(other.preset(Mode.choice).secret, isTrue);
    expect(other.preset(Mode.choice).categories, {Category.shy});
    expect(other.preset(Mode.together).categories, isEmpty);
    s.dispose();
    other.dispose();
  });
}
