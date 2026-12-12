import 'dart:convert';

import 'package:flutter/widgets.dart';

import '../core/feedback.dart'
    if (dart.library.js_interop) '../core/feedback_web.dart';
import '../models/game_settings.dart';
import '../models/question.dart';
import '../repositories/question_repository.dart';
import '../repositories/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this.questions, this._repository);
  final QuestionRepository questions;
  final SettingsRepository _repository;
  String first = '', second = '';
  String get player1 => first.isEmpty ? 'あなた' : first;
  String get player2 => second.isEmpty ? 'パートナー' : second;
  bool animations = true, vibration = true, sound = false;
  int seconds = 3;
  final favorites = <String>{};
  final _presets = <String, GameSettings>{};
  bool saveFailed = false;
  bool _retryClear = false;
  void retry() => save(clear: _retryClear);
  Future<void> _writes = Future.value();
  GameSettings preset(Mode? mode) =>
      _presets[mode?.name ?? 'favorites'] ??
      GameSettings(mode: mode, limit: mode == null ? 0 : 5);

  Future<void> load() async {
    final raw = await _repository.read();
    if (raw == null) return;
    final data = jsonDecode(raw) as Map<String, dynamic>;
    first = data['first'];
    second = data['second'];
    animations = data['animations'];
    vibration = data['vibration'];
    sound = data['sound'];
    if (countdowns.contains(data['seconds'])) seconds = data['seconds'];
    final ids = (data['favorites'] as List).cast<String>().toSet();
    favorites.addAll(questions.all.map((q) => q.id).where(ids.contains));
    for (final entry in (data['presets'] as Map<String, dynamic>).entries) {
      final p = entry.value as Map<String, dynamic>;
      _presets[entry.key] = GameSettings(
        mode: Mode.values.where((m) => m.name == entry.key).firstOrNull,
        limit: limits.contains(p['limit']) ? p['limit'] : 5,
        categories: Category.values
            .where((c) => (p['categories'] as List).contains(c.name))
            .toSet(),
        mood: Mood.values.where((m) => m.name == p['mood']).firstOrNull,
        shuffle: p['shuffle'],
        secret: p['secret'],
      );
    }
  }

  // 保存対象を列挙する。回答やセッションをシリアライズしない。
  String _encode() => jsonEncode({
    'first': first,
    'second': second,
    'animations': animations,
    'vibration': vibration,
    'sound': sound,
    'seconds': seconds,
    'favorites': favorites.toList(),
    'presets': {
      for (final e in _presets.entries)
        e.key: {
          'limit': e.value.limit,
          'shuffle': e.value.shuffle,
          'secret': e.value.secret,
          'mood': e.value.mood?.name,
          'categories': e.value.categories.map((c) => c.name).toList(),
        },
    },
  });
  bool _closed = false;
  // 連打しても古い保存結果が後から上書きしないように直列化する。
  Future<void> save({bool clear = false}) {
    final snapshot = clear ? null : _encode();
    notifyListeners();
    _writes = _writes.then((_) async {
      try {
        await _repository.write(snapshot);
        if (saveFailed && !_closed) {
          saveFailed = false;
          notifyListeners();
        }
      } catch (_) {
        // 記録した名前をエラーログに含めず、画面で失敗を知らせる。
        if (!_closed) {
          _retryClear = clear;
          saveFailed = true;
          notifyListeners();
        }
      }
    });
    return _writes;
  }

  void remember(GameSettings s) {
    _presets[s.mode?.name ?? 'favorites'] = s;
    seconds = s.seconds;
    save();
  }

  void toggle(String id) {
    if (!favorites.remove(id)) favorites.add(id);
    feedback();
    save();
  }

  Future<void> reset() {
    first = second = '';
    animations = vibration = true;
    sound = false;
    seconds = 3;
    _presets.clear();
    favorites.clear();
    return save(clear: true);
  }

  void feedback() => playFeedback(sound, vibration);
  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<SettingsController> {
  const AppScope({
    super.key,
    required SettingsController settings,
    required super.child,
  }) : super(notifier: settings);
  static SettingsController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
