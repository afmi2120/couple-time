import 'package:material_ui/material_ui.dart';

import '../controllers/settings_controller.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/favorite_button.dart';
import 'game_setup_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context);
    final items = settings.questions.all
        .where((q) => settings.favorites.contains(q.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('お気に入り')),
      body: items.isEmpty
          ? PageBody(
              center: true,
              children: [
                Center(child: art('letter', 135)),
                Text(
                  'お気に入りはまだありません',
                  textAlign: TextAlign.center,
                  style: font(19),
                ),
                const SizedBox(height: 10),
                const Text(
                  '気になる質問のハートを押すと、\nここに集められます。',
                  textAlign: TextAlign.center,
                ),
              ],
            )
          : SafeArea(
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 13),
                    itemBuilder: (_, i) {
                      final item = items[i];
                      return Sheet(
                        key: ValueKey(item.id),
                        pad: 15,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.mode.label,
                                    style: font(13, color: Palette.berry),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(item.text, style: font(17)),
                                ],
                              ),
                            ),
                            FavoriteButton(item.id),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
      bottomNavigationBar: items.isEmpty
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 580),
                        child: PrimaryButton(
                          'お気に入りで遊ぶ',
                          () =>
                              open(context, const GameSetupScreen(mode: null)),
                          icon: Icons.favorite_rounded,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
