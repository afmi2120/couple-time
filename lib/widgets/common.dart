import 'package:material_ui/material_ui.dart';

import '../core/theme.dart';
import '../models/game_settings.dart';

Duration motion(BuildContext context, [int ms = 280]) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: ms);

Widget art(String id, double width, {double? height}) => Builder(
  builder: (context) => Image.asset(
    'assets/images/$id.png',
    width: width,
    height: height ?? width * (id == 'cats' ? 154 / 360 : 0.8),
    fit: BoxFit.contain,
    excludeFromSemantics: true,
    cacheWidth: (width * MediaQuery.devicePixelRatioOf(context)).round(),
    filterQuality: FilterQuality.medium,
    // WebKit でもデコード直後に描画が更新されるよう、読み込んだ画像だけをフェードインする。
    frameBuilder: (context, child, frame, synchronous) {
      if (synchronous ||
          frame == null ||
          MediaQuery.disableAnimationsOf(context)) {
        return child;
      }
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: motion(context, 180),
        child: child,
        builder: (_, opacity, image) => Opacity(opacity: opacity, child: image),
      );
    },
  ),
);

/// 単に画面を切り替える。回答や名前を経路に入れない。
Future<T?> open<T>(
  BuildContext context,
  Widget screen, {
  bool replace = false,
}) {
  final route = PageRouteBuilder<T>(
    pageBuilder: (_, _, _) => screen,
    transitionDuration: motion(context, 210),
    reverseTransitionDuration: motion(context, 180),
    transitionsBuilder: (_, animation, _, child) =>
        FadeTransition(opacity: animation, child: child),
  );
  return replace
      ? Navigator.pushReplacement(context, route)
      : Navigator.push(context, route);
}

class Sheet extends StatelessWidget {
  const Sheet({
    super.key,
    required this.child,
    this.pad = 20,
    this.color = Palette.white,
    this.onTap,
  });
  final Widget child;
  final double pad;
  final Color color;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: Palette.shadow,
      ),
      child: Material(
        color: color,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          enableFeedback: false,
          child: Padding(padding: EdgeInsets.all(pad), child: child),
        ),
      ),
    );
  }
}

class PageBody extends StatelessWidget {
  const PageBody({
    super.key,
    required this.children,
    this.width = 620,
    this.center = false,
    this.controller,
  });
  final List<Widget> children;
  final double width;
  final bool center;
  final ScrollController? controller;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        controller: controller,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Center(
          child: Container(
            constraints: BoxConstraints(
              maxWidth: width,
              minHeight: box.maxHeight,
            ),
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: center
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.title, this.onTap, {super.key, this.icon});
  final String title;
  final VoidCallback? onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: onTap,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon), const SizedBox(width: 8)],
        Flexible(child: Text(title, textAlign: TextAlign.center)),
      ],
    ),
  );
}

class Field extends StatelessWidget {
  const Field(this.label, this.child, {super.key});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: font(16)),
        const SizedBox(height: 9),
        child,
      ],
    ),
  );
}

class Options<T> extends StatelessWidget {
  const Options(this.items, this.selected, this.onSelect, {super.key});
  final Map<T, String> items;
  final bool Function(T) selected;
  final ValueChanged<T> onSelect;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 6,
    children: [
      for (final MapEntry(:key, :value) in items.entries)
        Semantics(
          selected: selected(key),
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              enableFeedback: false,
              minimumSize: const Size(48, 46),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
              side: BorderSide(
                color: selected(key) ? Palette.rose : Palette.cream,
                width: 1.4,
              ),
              foregroundColor: selected(key) ? Palette.berry : Palette.ink,
              backgroundColor: selected(key)
                  ? Palette.washes.first
                  : Palette.white,
              textStyle: font(15),
            ),
            onPressed: () => onSelect(key),
            child: Text(value),
          ),
        ),
    ],
  );
}

Widget countdownOptions(int seconds, ValueChanged<int> onSelect) =>
    Options<int>(
      {for (final n in countdowns) n: n == 0 ? 'オフ' : '$n秒'},
      (s) => s == seconds,
      onSelect,
    );

/// 古い子を保持しない。秘密回答の受け渡しでは前の画面を一切残さない。
class Entrance extends StatelessWidget {
  const Entrance({super.key, required this.child, this.scale = false});
  final Widget child;
  final bool scale;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    duration: motion(context),
    tween: Tween(begin: 0, end: 1),
    curve: Curves.easeOutCubic,
    builder: (_, t, child) => Opacity(
      opacity: t,
      child: scale
          ? Transform.scale(scale: 0.8 + 0.2 * t, child: child)
          : Transform.translate(offset: Offset(0, (1 - t) * 15), child: child),
    ),
    child: child,
  );
}
