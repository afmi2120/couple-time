import 'package:material_ui/material_ui.dart';

import '../controllers/settings_controller.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import 'player_setup_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    Widget option(String title, bool current, ValueChanged<bool> update) =>
        SwitchListTile(
          title: Text(title, style: font(16)),
          value: current,
          onChanged: (v) {
            update(v);
            state.feedback();
            state.save();
          },
        );
    Future<void> reset() async {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('保存データを削除しますか？'),
          content: const Text('ふたりの名前、設定、お気に入りをすべて削除します。元には戻せません。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('キャンセル'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('削除する'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
      await state.reset();
      if (context.mounted && !state.saveFailed) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('保存データを削除しました')));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('設定')),
      body: PageBody(
        children: [
          Sheet(
            pad: 4,
            child: ListTile(
              title: Text('ふたりの名前', style: font(17)),
              subtitle: Text('${state.player1} ・ ${state.player2}'),
              leading: const Icon(Icons.people_outline_rounded),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => open(context, const PlayerSetupScreen()),
            ),
          ),
          const SizedBox(height: 22),
          Field(
            'カウントダウン',
            countdownOptions(state.seconds, (v) {
              state.seconds = v;
              state.save();
            }),
          ),
          Sheet(
            pad: 4,
            child: Column(
              children: [
                option(
                  'アニメーション',
                  state.animations,
                  (v) => state.animations = v,
                ),
                option('振動', state.vibration, (v) => state.vibration = v),
                option('サウンド', state.sound, (v) => state.sound = v),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Text(
              '演出は端末の設定や対応状況によって変わります。',
              style: font(14, bold: false),
            ),
          ),
          Sheet(
            pad: 4,
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('アプリ情報'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'ふたりの時間。',
                    applicationVersion: 'Couple Time  1.0.0',
                    children: [art('cats', 120), const Text('ふたりを、もう少し知る時間。')],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline_rounded),
                  title: const Text('プライバシーについて'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (c) => AlertDialog(
                      scrollable: true,
                      title: const Text('プライバシーについて'),
                      content: const Text(
                        '名前、設定、お気に入りはこの端末のアプリまたはブラウザに保存します。共有端末では他の利用者からも見える場合があります。\n\n音声は録音しません。秘密回答は公開画面を離れると破棄します。回答は保存せず、個人情報や利用状況を送信しません。\n\n端末のバックアップ設定によっては保存データが複製される場合があります。',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(c),
                          child: const Text('閉じる'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          TextButton(onPressed: reset, child: const Text('保存データを削除')),
        ],
      ),
    );
  }
}
