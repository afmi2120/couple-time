import 'package:material_ui/material_ui.dart';

import '../controllers/settings_controller.dart';
import '../widgets/common.dart';

class PlayerSetupScreen extends StatefulWidget {
  const PlayerSetupScreen({super.key});
  @override
  State<PlayerSetupScreen> createState() => _PlayersState();
}

class _PlayersState extends State<PlayerSetupScreen> {
  final inputs = [TextEditingController(), TextEditingController()];
  bool loaded = false;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!loaded) {
      final state = AppScope.of(context);
      inputs[0].text = state.first;
      inputs[1].text = state.second;
      loaded = true;
    }
  }

  @override
  void dispose() {
    for (final input in inputs) {
      input.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('ふたりの名前')),
      body: PageBody(
        children: [
          Center(child: art('cats', 164)),
          const SizedBox(height: 18),
          const Text(
            'ニックネームでも、空欄でも大丈夫です。\n秘密回答では1人目から順番に答えます。',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          for (final i in [0, 1])
            Field(
              '${i + 1}人目',
              TextField(
                controller: inputs[i],
                maxLength: 16,
                textInputAction: i == 0
                    ? TextInputAction.next
                    : TextInputAction.done,
                autocorrect: false,
                enableSuggestions: false,
                decoration: InputDecoration(hintText: i == 0 ? 'あなた' : 'パートナー'),
              ),
            ),
          PrimaryButton('保存する', () {
            state.first = inputs[0].text.trim();
            state.second = inputs[1].text.trim();
            state.save();
            Navigator.pop(context);
          }),
        ],
      ),
    );
  }
}
