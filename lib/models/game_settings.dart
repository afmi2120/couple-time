import 'question.dart';

const countdowns = [3, 5, 10, 0];
const limits = [5, 10, 20, 0];

/// mode が null のときは、お気に入りのように複数モードを混ぜる。
class GameSettings {
  const GameSettings({
    this.mode,
    this.categories = const {},
    this.mood,
    this.limit = 5,
    this.seconds = 3,
    this.secret = false,
    this.shuffle = true,
  });
  final Mode? mode;
  final Set<Category> categories;
  final Mood? mood;
  final int limit, seconds;
  final bool secret, shuffle;

  bool matches(Question q) =>
      (mode == null || q.mode == mode) &&
      (categories.isEmpty || categories.contains(q.category)) &&
      (mood == null || q.mood == mood);
}
