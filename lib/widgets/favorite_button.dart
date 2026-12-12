import 'package:material_ui/material_ui.dart';

import '../controllers/settings_controller.dart';
import '../core/theme.dart';
import 'common.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.id, {super.key, this.onChanged});
  final String id;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final liked = state.favorites.contains(id);
    return IconButton(
      tooltip: liked ? 'お気に入りから外す' : 'お気に入りに追加',
      onPressed: () {
        state.toggle(id);
        onChanged?.call(!liked);
      },
      color: liked ? Palette.berry : Palette.rose,
      iconSize: 29,
      icon: TweenAnimationBuilder<double>(
        key: ValueKey(liked),
        duration: motion(context, 340),
        curve: Curves.easeOutBack,
        tween: Tween(begin: liked ? 0.6 : 1, end: 1),
        builder: (_, s, child) => Transform.scale(scale: s, child: child),
        child: Icon(
          liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        ),
      ),
    );
  }
}
