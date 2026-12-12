import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/game_session.dart';

/// 時間と操作間隔の管理は画面の外に置く。進行ルールは GameSession が持つ。
class GameController extends ChangeNotifier {
  GameController(this.session);
  final GameSession session;
  bool paused = false;
  Timer? _timer, _guard;
  void act(void Function() action) {
    if (paused || session.finished || _guard != null) return;
    action();
    _guard = Timer(const Duration(milliseconds: 350), () => _guard = null);
    _startClock();
    notifyListeners();
  }

  void _startClock() {
    _timer?.cancel();
    if (session.stage == Stage.counting && !paused) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        session.tick();
        if (session.stage != Stage.counting) timer.cancel();
        notifyListeners();
      });
    }
  }

  void pause() {
    if (paused || session.finished) return;
    paused = true;
    _timer?.cancel();
    notifyListeners();
  }

  void resume() {
    paused = false;
    _startClock();
    notifyListeners();
  }

  void end() {
    _timer?.cancel();
    _guard?.cancel();
    session.finish();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _guard?.cancel();
    session.finish();
    super.dispose();
  }
}
