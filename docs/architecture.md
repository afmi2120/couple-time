# 画面のボタンからゲームの中まで

## 最初の1問が表示されるまで

1. OS またはブラウザが Flutter を起動し、lib/main.dart の main を呼びます。ensureInitialized で画像などを扱う準備をして、runApp に一番外側の Widget を渡します。
2. lib/app.dart の CoupleTimeApp が作られると initState が1度だけ動きます。_load はローカルの質問 JSON と保存設定を待ちます。その間だけ猫とキャッチコピーを表示します。待機専用のタイマーはありません。
3. 読み込み後に setState すると、次の描画で HomeScreen が表示されます。質問ファイルの内容が不正なときは読み込みエラー画面を表示します。保存情報が壊れた場合に備えて、確認後に初期化する経路もあります。
4. ホームでモードを選ぶと GameSetupScreen を開きます。開始ボタンは GameSettings を組み立て、対象の質問と一緒に GameScreen に渡します。画面を作るときに GameSession が今回の問題を確定します。

### Widget と State の違い

Widget は「この入力ならこう描く」という設定です。たとえば QuestionCard に質問とハートの処理を渡すと、同じ部品で違う質問を表示できます。値を内側で変える必要のない部品は StatelessWidget です。

StatefulWidget では、描画を繰り返しても残したい値を State に置きます。たとえば設定画面で日常をタップすると selected にカテゴリーが入り、setState が次の描画を依頼します。対象件数もそのとき計算し直します。

| 時点 | 何をするか | このアプリの例 |
| --- | --- | --- |
| createState | 新しい状態の入れ物を作る | GameScreen → _GameState |
| initState | 最初の1回に必要な初期化 | ゲームとアプリ状態の監視を作る |
| didChangeDependencies | 親から受け取る設定を参照できる。変更時にも呼ばれる | 設定画面で初回だけ保存済みの選択を復元 |
| build | 現在値から画面を組み立てる。何度も呼ばれる | 回答中か、受け渡し中かでボタンを変える |
| dispose | 画面が外れたら、使っていた資源を解放 | タイマー、入力欄、スクロール、監視を解除 |

非同期処理を待っているうちに画面が閉じられる可能性があります。読み込み後の mounted は、その State が今も画面上で有効かを示します。false なら setState を呼びません。

## 画面のつながり

```text
起動 → ホーム ┬ モード → ゲーム設定 → プレイ → 結果 ┬ もう一度
              │                                   └ ホーム
              ├ 今日のおすすめ → 1問だけプレイ
              ├ お気に入り → ゲーム設定 → プレイ
              └ 設定 → 名前・演出・初期化・アプリ情報
```

Navigator は訪れた画面を重ねて管理します。widgets/common.dart の open が通常の push と置き換えの pushReplacement を使い分けます。プレイ開始時は設定画面を置き換え、ゲームの最後は popUntil で一番下のホームまで戻ります。アプリの一時停止と結果はプレイ画面の中で切り替えます。

## どこを直せば何が変わるか

| ファイル・処理 | 呼び出し元 | 入力 | 中で行う処理・主な呼び出し先 | 出力・変化 |
| --- | --- | --- | --- | --- |
| main.dart の main | Flutter | なし | runApp へ CoupleTimeApp を渡す | 画面の木ができる |
| app.dart の _load | initState、再試行 | 初期化の指定 | rootBundle.loadString、QuestionRepository.parse、SettingsController.load | 起動中からホームへ |
| repositories/question_repository.dart の parse | _load、テスト | JSON の文字列 | jsonDecode、Question.fromJson、Set で重複確認 | 検証済みリストまたは FormatException |
| models/game_settings.dart の matches | 設定画面と GameSession | 質問1件 | モード、カテゴリー、雰囲気を照合 | true なら候補 |
| models/game_session.dart の GameSession | _newGame | 候補一覧、条件、必要なら乱数生成器 | where、shuffle、take、_prepare | 出題順と初期状態が決まる |
| controllers/game_controller.dart の act | プレイ画面のボタン | 実行する関数 | 二重操作を防ぎ、関数を実行し _startClock を呼ぶ | notifyListeners で画面に通知 |
| GameSession の ready / tick | 準備ボタン / タイマー | 現在の秒数 | 秒数をセット、1ずつ減算 | counting から talk へ |
| GameSession の choose | 二択カード | 選択肢の番号 0 または 1 | 1人目を隠す、または2人分を組み合わせる | handoff または reveal |
| GameSession の advance | 次の質問、パス | 表示中の番号、パスの真偽 | 古い操作を拒否、_discard、位置を進める | 次問か finished |
| controllers/settings_controller.dart の save | 名前・設定・お気に入り操作 | 現在の保存対象 | _encode、SettingsRepository.write | 端末に反映し失敗時は再試行を案内 |

### 例題で確かめる出題順

「デート」と「日常・好み」を選んだら、どちらかに属すればカテゴリー条件を通ります。さらに選んだモードと雰囲気の両方を満たす必要があります。「すべておまかせ」はカテゴリー条件のチェックを省きます。

候補を A、B、C、D の4問とします。ランダムなら Dart の List.shuffle が配列の末尾から順に、残っている要素から無作為に選んだ1つと入れ替えます。たとえば C、A、D、B になったとします。順番を選んだ場合は JSON の順です。元のリストを変更しないよう先にコピーします。

出題上限が5問でも候補は4問なので開始前に4問と案内します。C をパスして A に回答すると、位置は2、パスは1、回答数は 2 − 1 で1、次は D です。位置は後戻りしません。パスも消費済み扱いです。候補0件では UI が開始を止め、モデル側でも例外にします。テストでは乱数の種を固定でき、順番の再現が可能です。

### 時計と秘密回答

- 口頭では thinking → counting → talk と進みます。オフでは counting を飛ばします。1秒ごとの Timer は GameController が管理します。モデルの tick は秒数を減らすだけなので実時間を待たずテストできます。アプリを離れると時計を止め、再開後は残りの整数秒から進みます。
- 連打を350ミリ秒だけ抑え、古い質問番号の操作も拒否します。ゲーム終了時、画面破棄時にタイマーを止めます。進行とは別に、ホームでは日付変更時のおすすめ更新を予約します。
- 秘密回答は first → handoff → second → reveal の順です。1人目の選択番号は GameSession 内にだけ置きます。受け渡しでは両方のボタンを画面から外します。2人目の回答直後にその番号を破棄し、表示用の2つの文字列だけを公開中に保持します。次問・パス・終了・破棄時に参照を外します。
- 前の画面を残す切り替え演出を避け、PopScope で戻る操作を一時停止に変えます。アプリが非アクティブになると質問を隠します。OS のスクリーンショットや、隣から画面が見えることまでは防げません。
- 口頭回答はマイクを使わないため、実際に発声したかは判定しません。「せーの！」以降に進むか終了した質問を回答に数えます。公開済みの二択も同様です。考え中に終了した問いは数えません。

### 保存とデザイン

AppScope は画面の親から SettingsController を参照する仕組みです。ChangeNotifier が変化を知らせると、必要な部品が描き直されます。保存は shared_preferences の非同期 API で couple_time.v1 というキーに行います。名前、演出設定、秒数、質問ID、モードごとの条件だけを JSON 化し、直前の書き込みの終了を待って次を書きます。端末のバックアップや共有ブラウザの扱いには注意してください。

色を変えるには lib/core/theme.dart の Palette と coupleTheme を編集します。washes と tints は Mode の4種類と同じ順です。カード内の余白は widgets/mode_card.dart、画面幅による並べ方は screens/home_screen.dart にあります。挿絵の差し替えは assets/images 内の同名の PNG で行えます。アニメーションの長さは common.dart の motion を通し、端末の動きを減らす設定とアプリ内のスイッチに従います。
