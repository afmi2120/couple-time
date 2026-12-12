# ふたりの時間。 ｜ Couple Time

スマートフォン1台をふたりで使う、声と会話のゲームです。275問から、今日話してみたいテーマを選べます。名前は空欄でも遊べます。答えにくい質問は、いつでもパスしてください。

| ホーム | 口頭での回答 | 端末の受け渡し | ふたりの答え |
| --- | --- | --- | --- |
| ![ホーム](docs/screens/home.png) | ![口頭回答](docs/screens/play.png) | ![受け渡し](docs/screens/hidden.png) | ![同時公開](docs/screens/answers.png) |

## はじめの1回

ホームの「せーので答えよう」を選び、下の「ゲームをはじめる」を押します。ふたりの答えが決まったら「準備できた！」を押し、「せーの！」の合図で声に出してみてください。どちらかが話し足りないときは、そのまま会話を続けられます。「次の質問」を押すまで進みません。

| モード | 問数 | 遊び方 |
| --- | ---: | --- |
| せーので答えよう | 83 | 同じ問いにふたりで答え、違いも楽しむ |
| どっちが好き？ | 68 | 口頭で答えるか、1人ずつ画面を隠して選ぶ |
| ふたりの思い出 | 61 | 出会った頃を思い出す。経験のないことはパスできる |
| これからのふたり | 63 | 行きたい場所や一緒にしたいことを気軽に話す |

- 「今日のおすすめ質問」はタップですぐに1問遊べます。ハートで保存した質問は「お気に入り」からまとめて遊べます。
- 右上の一時停止から途中終了できます。中断中のアプリが終了すると進行状況は消えます。
- カテゴリーは複数選択、雰囲気は「すべて」または1種類です。「無制限」でも同じ回に同じ質問は繰り返しません。
- 口頭回答では3秒・5秒・10秒・オフを選べます。オフではすぐに発声の合図が出ます。
- 設定の「保存データを削除」で名前・設定・お気に入りをまとめて消せます。端末内に回答履歴は作りません。アカウント、広告、分析、録音はありません。

## 開発用に起動する

Flutter 3.50.3 stable（Dart 3.14.3）で作成しました。Flutter の bin を PATH に追加し、展開したフォルダ内で pubspec.yaml と同じ場所を開きます。初回は SDK と依存パッケージの取得にネット接続が必要です。

```sh
flutter doctor -v
flutter pub get --enforce-lockfile
flutter devices
flutter run -d chrome
```

スマートフォンを USB 接続した場合は、最後の行を `flutter run -d 端末ID` に変えます。Android は Android SDK と JDK、iOS は Mac と Xcode と署名設定が必要です。[APK の取得・iPhone での利用・GitHub Actions](docs/deployment.md) に手順をまとめました。

## 自分で読んでみる

1. [lib/main.dart](lib/main.dart) で最初に呼ばれる関数を確認します。
2. [lib/app.dart](lib/app.dart) で質問と設定を読み込んでからホームに切り替えるところを追います。
3. [lib/models/game_session.dart](lib/models/game_session.dart) の ready → tick → advance をたどります。[テスト](test/unit/game_test.dart) の「準備→カウントダウン→発声」と並べて読むと、画面を開かずに流れを確認できます。
4. [lib/screens/game_screen.dart](lib/screens/game_screen.dart) で進行状態がボタンや質問カードにどう対応するかを確認します。

| 調べたいこと | 読む場所 |
| --- | --- |
| Widget、State、画面遷移、ゲームの構造、デザイン変更 | [実装をたどる](docs/architecture.md) |
| 自分だけの質問を1問足す | [質問データの編集](docs/question_format.md) |
| APK、署名、Safari、Pages、CI | [起動と配布](docs/deployment.md) |
| テストの結果、修正した問題、実機での確認項目 | [検証記録](docs/verification.md) |

## 変更後の確認

```sh
dart format lib test integration_test test_driver
flutter analyze
flutter test
```

Flutter 3.50 のテンプレートに合わせ、画面には Flutter 公式の material_ui を使用しています。端末保存には shared_preferences を使用しています。質問と挿絵はローカル資産です。日本語書体は Zen Maru Gothic Medium / Bold です。[SIL Open Font License](assets/fonts/OFL.txt) も同梱しています。
