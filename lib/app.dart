import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'controllers/settings_controller.dart';
import 'core/theme.dart';
import 'repositories/question_repository.dart';
import 'repositories/settings_repository.dart';
import 'screens/home_screen.dart';
import 'widgets/common.dart';

class CoupleTimeApp extends StatefulWidget {
  const CoupleTimeApp({super.key, this.settings});
  final SettingsController? settings;
  @override
  State<CoupleTimeApp> createState() => _AppState();
}

class _AppState extends State<CoupleTimeApp> {
  SettingsController? settings;
  bool failed = false;
  @override
  void initState() {
    super.initState();
    settings = widget.settings;
    if (settings == null) _load();
  }

  Future<void> _load({bool clear = false}) async {
    setState(() => failed = false);
    try {
      final raw = await rootBundle.loadString(
        'assets/questions/questions_ja.json',
      );
      final repo = SettingsRepository();
      if (clear) await repo.write(null);
      final store = SettingsController(QuestionRepository.parse(raw), repo);
      await store.load();
      if (!mounted) {
        store.dispose();
        return;
      }
      setState(() => settings = store);
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void dispose() {
    settings?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = settings;
    final app = MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ふたりの時間。',
      theme: coupleTheme(),
      locale: const Locale('ja'),
      supportedLocales: const [Locale('ja')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        if (store == null) return child!;
        final state = AppScope.of(context);
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            disableAnimations:
                !state.animations ||
                mq.disableAnimations ||
                mq.accessibleNavigation,
          ),
          child: Column(
            children: [
              if (state.saveFailed)
                Material(
                  color: Palette.cream,
                  child: SafeArea(
                    bottom: false,
                    child: TextButton(
                      onPressed: state.retry,
                      child: const Text('保存できませんでした。タップして再試行'),
                    ),
                  ),
                ),
              Expanded(child: child!),
            ],
          ),
        );
      },
      home: store != null
          ? const HomeScreen()
          : Scaffold(
              body: PageBody(
                center: true,
                children: [
                  Center(child: art('cats', 196)),
                  Text('ふたりの時間。', textAlign: TextAlign.center, style: font(32)),
                  Text(
                    'ふたりを、もう少し知る時間。',
                    textAlign: TextAlign.center,
                    style: font(16),
                  ),
                  if (failed) ...[
                    const SizedBox(height: 30),
                    const Text('質問または端末の設定を読み込めませんでした。保存領域を確認してください。'),
                    PrimaryButton('もう一度読み込む', _load),
                    Builder(
                      builder: (context) => TextButton(
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (c) => AlertDialog(
                              title: const Text('名前・設定・お気に入りを削除しますか？'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(c),
                                  child: const Text('キャンセル'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(c, true),
                                  child: const Text('削除'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true && mounted) _load(clear: true);
                        },
                        child: const Text('保存データを削除して再起動'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
    return store == null ? app : AppScope(settings: store, child: app);
  }
}
