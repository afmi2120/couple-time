import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../controllers/settings_controller.dart';
import '../models/question.dart';
import '../models/game_settings.dart';
import '../core/theme.dart';
import '../widgets/common.dart';
import '../widgets/favorite_button.dart';
import '../widgets/mode_card.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';
import 'game_setup_screen.dart';
import 'game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _midnight;
  late final AppLifecycleListener _lifecycle;
  @override
  void initState() {
    super.initState();
    _schedule();
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
      _schedule();
    }
  }

  void _schedule() {
    _midnight?.cancel();
    final now = DateTime.now();
    _midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      _refresh,
    );
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final daily = state.questions.daily(DateTime.now());
    final size = MediaQuery.sizeOf(context);
    final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final wide = size.width >= 900 && scale < 1.2;
    final compact = size.width < 600;
    final tall = size.height >= 816;
    final single = scale > 1.22 || size.width < 335;
    final modes = Mode.values
        .map(
          (mode) => ModeCard(
            mode,
            vertical: !wide,
            onTap: () {
              state.feedback();
              open(context, GameSetupScreen(mode: mode));
            },
          ),
        )
        .toList();
    final controls = Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Sheet(
          pad: 0,
          onTap: () => open(context, const FavoritesScreen()),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.favorite_border_rounded,
                  color: Palette.rose,
                  size: 23,
                ),
                if (!single) ...[
                  const SizedBox(width: 6),
                  Text('お気に入り', style: font(14)),
                ] else
                  Semantics(label: 'お気に入り'),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Sheet(
          pad: 0,
          child: IconButton(
            tooltip: '設定',
            icon: const Icon(Icons.settings_outlined, size: 24),
            onPressed: () => open(context, const SettingsScreen()),
          ),
        ),
      ],
    );
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Backdrop())),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                child: Container(
                  constraints: BoxConstraints(maxWidth: wide ? 968 : 600),
                  padding: EdgeInsets.fromLTRB(
                    compact ? 16 : 28,
                    compact
                        ? 12
                        : tall
                        ? 44
                        : 24,
                    compact ? 16 : 28,
                    28,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          Padding(
                            padding: EdgeInsets.only(top: !wide ? 58 : 0),
                            child: Column(
                              children: [
                                art(
                                  'cats',
                                  compact
                                      ? 186
                                      : tall
                                      ? 260
                                      : 218,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 12),
                                  child: Text(
                                    'ふたりの時間。',
                                    textAlign: TextAlign.center,
                                    style: font(
                                      compact ? 32 : 44,
                                      color: Palette.chocolate,
                                      space: compact ? 1.8 : 3.8,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'ふたりを、もう少し知る時間。',
                                  textAlign: TextAlign.center,
                                  style: font(
                                    compact ? 14 : 16,
                                    space: 1.25,
                                    bold: false,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          controls,
                        ],
                      ),
                      SizedBox(height: wide ? (tall ? 43 : 30) : 28),
                      if (single)
                        for (final card in modes) ...[
                          card,
                          const SizedBox(height: 12),
                        ]
                      else
                        for (final row in [0, 2]) ...[
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: modes[row]),
                                SizedBox(width: wide ? 22 : 12),
                                Expanded(child: modes[row + 1]),
                              ],
                            ),
                          ),
                          SizedBox(height: wide ? 20 : 13),
                        ],
                      SizedBox(height: wide ? 9 : 6),
                      Sheet(
                        pad: 0,
                        onTap: () => open(
                          context,
                          GameScreen(
                            pool: [daily],
                            settings: GameSettings(
                              mode: daily.mode,
                              limit: 0,
                              seconds: state.seconds,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: compact ? 16 : 20,
                            horizontal: compact ? 12 : 28,
                          ),
                          child: Row(
                            children: [
                              if (!single) ...[
                                art('letter', compact ? 62 : 90),
                                SizedBox(width: compact ? 10 : 24),
                              ],
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '今日のおすすめ質問',
                                      style: font(
                                        compact ? 13 : 15,
                                        color: Palette.berry,
                                        space: 1.2,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      daily.text,
                                      style: font(
                                        compact ? 16 : 20,
                                        color: Palette.chocolate,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              FavoriteButton(daily.id),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 背景の小さな花と星。狭い画面ではカードの読みやすさを優先する。
class _Backdrop extends CustomPainter {
  const _Backdrop();
  @override
  void paint(Canvas canvas, Size s) {
    final paint = Paint();
    paint.shader = const RadialGradient(
      colors: [Palette.paper, Color(0xFFFFF0E3)],
      radius: .85,
    ).createShader(Offset.zero & s);
    canvas.drawRect(Offset.zero & s, paint);
    paint.shader = null;
    void glint(double x, double y, double r, Color color) {
      final p = Path()
        ..moveTo(x, y - r)
        ..quadraticBezierTo(x + 1, y - 1, x + .76 * r, y)
        ..quadraticBezierTo(x + 1, y + 1, x, y + r)
        ..quadraticBezierTo(x - 1, y + 1, x - .76 * r, y)
        ..quadraticBezierTo(x - 1, y - 1, x, y - r);
      canvas.drawPath(p, paint..color = color);
    }

    final middle = s.width / 2;
    final narrow = s.width < 900;
    final top = narrow ? 150.0 : 130.0;
    final offset =
        (s.height - (narrow ? 730 : 780)).clamp(0, double.infinity) / 2;
    final dx = narrow ? s.width * .36 : 218.0;
    for (final side in [-1, 1]) {
      final x = middle + side * dx;
      glint(x, top + offset + side * 16, 9, const Color(0xffedbc78));
      glint(x + side * 20, top + offset - 20 + side * 16, 5, Palette.blush);
      canvas.drawCircle(
        Offset(x - side * 12, top + offset - 33 + side * 16),
        3,
        paint..color = Palette.blush,
      );
    }
  }

  @override
  bool shouldRepaint(_Backdrop oldDelegate) => false;
}
