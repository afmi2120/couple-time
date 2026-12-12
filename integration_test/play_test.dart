import 'package:couple_time/main.dart' as app;
import 'package:couple_time/widgets/question_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

// 新規のテスト用プロフィールで実行。実際の質問ファイルと保存プラグインを使う。
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('ホームから秘密回答を開始し、受け渡し・公開・結果・ホームまで進む', (t) async {
    Future<void> waitFor(Finder f) async {
      for (var i = 0; i < 100 && f.evaluate().isEmpty; i++) {
        await t.pump(const Duration(milliseconds: 150));
      }
      expect(f, findsWidgets);
      await t.pumpAndSettle();
    }

    Future<void> tap(Finder f) async {
      await waitFor(f);
      await t.ensureVisible(f.first);
      await t.pumpAndSettle();
      await t.tap(f.first);
      await t.pumpAndSettle();
      await t.pump(const Duration(milliseconds: 420));
    }

    app.main();
    await tap(find.text('どっちが好き？'));
    await tap(find.text('秘密回答'));
    await tap(find.text('ゲームをはじめる'));
    await waitFor(find.byType(QuestionCard));
    final q = t.widget<QuestionCard>(find.byType(QuestionCard)).question;
    await tap(find.text(q.choices.first));
    expect(find.text(q.choices.first), findsNothing);
    await tap(find.text('受け取ったよ'));
    await tap(find.text(q.choices.last));
    expect(find.text('新しい発見だね！理由を話してみよう'), findsOneWidget);
    await tap(find.text('次の質問'));
    await tap(find.byTooltip('一時停止・終了'));
    await tap(find.text('ここで終了する'));
    expect(find.text('遊んだ質問　1問'), findsOneWidget);
    await tap(find.text('ホームに戻る'));
    expect(find.text('ふたりの時間。'), findsOneWidget);
  });
}
