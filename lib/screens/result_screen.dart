import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../models/question.dart';
import '../widgets/common.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.answered,
    required this.passed,
    required this.favorites,
    required this.again,
    required this.home,
  });
  final int answered, passed;
  final List<Question> favorites;
  final VoidCallback again, home;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PageBody(
      center: true,
      children: [
        Entrance(scale: true, child: Center(child: art('cats', 222))),
        const SizedBox(height: 20),
        Text(
          'おつかれさま！',
          style: font(28, color: Palette.chocolate),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          '素敵な時間を過ごせましたか？',
          textAlign: TextAlign.center,
          style: font(16, bold: false),
        ),
        const SizedBox(height: 26),
        Sheet(
          child: Column(
            children: [
              Text('遊んだ質問　${answered + passed}問', style: font(21)),
              Text('回答 $answered問　・　パス $passed問', style: font(16, bold: false)),
              const Divider(height: 32),
              Text('今回のお気に入り', style: font(16, color: Palette.berry)),
              const SizedBox(height: 10),
              if (favorites.isEmpty) const Text('今回はありません'),
              for (final q in favorites)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(q.text, style: font(16)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        PrimaryButton('もう一度遊ぶ', again, icon: Icons.replay_rounded),
        const SizedBox(height: 8),
        TextButton(onPressed: home, child: const Text('ホームに戻る')),
      ],
    ),
  );
}
