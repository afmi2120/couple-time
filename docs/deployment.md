# ビルド、スマートフォンでの利用、GitHub Actions

## 動作確認用 APK を Android で開く

納品された APK は開発用の鍵で署名したリリースモードの動作確認用です。ストア配布には使いません。

1. Android で APK をダウンロードし、保存したファイルを開きます。GitHub Actions から取得した場合は先に ZIP を展開します。
2. 入手元とファイルの真正性を確認し、必要なら該当ブラウザまたはファイル管理アプリにだけ、提供元不明のアプリのインストールを一時的に許可します。インストール後は許可を戻します。開発者は USB 接続後に `adb install -r couple-time-development.apk` でも確認できます。
3. 起動して機内モードにし、ホームの質問からプレイします。ネイティブ版は質問、挿絵、フォントを同梱しています。

ローカルで作る場合は Flutter 3.50.3、JDK 21、Android SDK 36 とビルドツールを用意し、必要な SDK 利用規約を確認してください。Android の最小 API はこの SDK の既定値 24 です。

```sh
flutter pub get --enforce-lockfile
flutter build apk --release
```

出力先は build/app/outputs/flutter-apk/app-release.apk です。Android の署名設定は android/app/build.gradle.kts にあります。開発鍵は環境ごとに異なり、別の環境でビルドした APK で上書きできないことがあります。削除して再インストールすると端末の保存データも失います。正式配布前には固有の applicationId とリリース用署名を設定し、鍵とパスワードを Git に入れないでください。

## iPhone で遊ぶ

### Safari で開く

iPhone の Safari で、本人用プレビューまたは自分で公開した Web アプリの URL を開きます。納品プレビューでは画面下の「全画面で遊ぶ」でゲーム本体を開けます。継続して使う場合は安定した HTTPS の URL を用意し、共有メニューの「ホーム画面に追加」を選びます。ブラウザのサイトデータ削除や利用する URL の変更で、お気に入りを参照できなくなることがあります。ホーム画面への追加によってオフライン起動が保証されるわけではありません。

### iOS ネイティブ版

Mac に Xcode と iOS 用の Flutter 開発環境を用意します。プロジェクト直下で次を実行します。

```sh
flutter doctor -v
flutter pub get
flutter build ios --release --no-codesign
open ios/Runner.xcworkspace
```

Runner の Signing & Capabilities で自分の Team と一意の Bundle Identifier を設定します。接続した iPhone を実行先に選択し、必要に応じて開発者モードを有効にして Run を押します。署名なしの Runner.app はコンパイル検証用で、iPhone に直接インストールできません。配布用の証明書とプロビジョニングを用意した場合のみ、Xcode の Archive または `flutter build ipa --release` で署名付き成果物を作れます。今回のプロジェクトに証明書や秘密鍵は含みません。

## Web ビルド

```sh
flutter build web --release --no-web-resources-cdn --base-href /couple-time/
```

納品 Web ZIP はこの設定でビルドしています。ZIP を展開し、index.html が作業用フォルダの couple-time/index.html になるように置き、その親で次を実行します。

```sh
python3 -m http.server 3000 --bind 127.0.0.1
```

PC のブラウザで http://127.0.0.1:3000/couple-time/ を開きます。HTML の直接ダブルクリックではアセットを読み込めません。サーバーのルートに置くなら --base-href / に変更して再ビルドします。Web 版のサーバーは静的ファイルを返すだけです。プレイヤーの情報を処理するバックエンドはありません。CanvasKit はビルドに同梱し、フォントの取得先も同一オリジンに限定しています。収録外の珍しい文字や一部の絵文字は端末によって表示できないことがあります。

## GitHub Actions を使う

GitHub Actions はイベントが発生すると YAML の指示に沿って一時的なコンピューター（ランナー）で処理を実行します。ソース ZIP を展開し、**pubspec.yaml と .github が同じリポジトリ直下**に来るように登録します。ZIP 自体をコミットしてもワークフローは起動しません。ドットで始まるフォルダのコピー漏れに注意してください。

- .github/workflows/flutter.yml の check が push、pull_request、手動実行で動きます。SDK とパッケージをキャッシュし、lockfile、書式、静的解析、テストを順に確認します。途中で失敗すると次のビルドは実行されません。
- push と手動実行では check 成功後に Android、iOS、Web を別々のランナーでビルドします。1つの OS で失敗しても他の OS の検証は続きます。プルリクエストでは check のみです。
- 手動で動かすには既定ブランチにワークフローを置き、リポジトリの Actions → Couple Time → Run workflow で対象ブランチを選びます。通常は deploy_pages をオフのままにします。実行には GitHub 側の Actions 許可と利用枠が必要です。特に macOS は利用枠や課金設定を確認してください。
- 実行結果の Summary → Artifacts から、必要なものを14日以内にダウンロードします。

| 名前 | 内容 |
| --- | --- |
| couple-time-android-apk | 開発用署名の couple-time-development.apk |
| couple-time-ios-build | 署名なしの Runner.app を収めた unsigned-app.zip |
| couple-time-web-build | ブラウザから利用する静的ファイル一式 |

### Pages の公開は任意

通常のビルドでは公開しません。Pages は非公開リポジトリでも公開サイトになる場合があります。サイトで閲覧できるアプリや質問ファイルの公開範囲と、既存サイトが上書きされないことを確認してください。公開を決めた場合のみ、Pages のソースを GitHub Actions に設定したリポジトリで、既定ブランチから手動実行時に deploy_pages をオンにします。3種類のビルドが成功した後に pages ジョブが実行されます。Pages 書き込みと ID トークンの権限はそのジョブだけにあります。リポジトリ名からパスを作り、ユーザーサイト・組織サイトはルートを使います。独自ドメインでルート直下に置く場合には base の指定を調整してください。

## 統合テストを再現する

テストは本物の保存処理を通るので、空のテスト用プロフィールを使ってください。Web はインストールした Google Chrome と同じメジャーバージョンの ChromeDriver を別の端末ウィンドウで `chromedriver --port=4444` として起動します。

```sh
flutter drive --driver=test_driver/integration_test.dart --target=integration_test/play_test.dart -d web-server --headless --no-web-resources-cdn
```

Chrome が標準位置にない場合は --chrome-binary に実行ファイルのパスを渡します。Android または iOS 端末では `flutter test integration_test/play_test.dart -d 端末ID` も使えます。同じ作業フォルダ内で Flutter のビルドとテストを並行実行すると生成ファイルが競合するため、コマンドは1つずつ実行してください。
