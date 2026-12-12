enum Mode {
  together('せーので答えよう', '声をそろえて、同時に回答'),
  choice('どっちが好き？', 'ふたつの中から、好きな方を'),
  memories('ふたりの思い出', '出会った頃を振り返ろう'),
  future('これからのふたり', '一緒にしたいことを話そう');

  const Mode(this.label, this.description);
  final String label, description;
}

enum Category {
  daily('日常・好み'),
  date('デート'),
  love('愛情表現'),
  comfort('甘え方'),
  memories('思い出'),
  first('第一印象'),
  moment('ドキドキした瞬間'),
  beliefs('価値観'),
  future('これからしたいこと'),
  shy('少し照れる質問');

  const Category(this.label);
  final String label;
}

enum Mood {
  cozy('ほのぼの'),
  sweet('ちょっと甘め'),
  thrill('ドキドキ');

  const Mood(this.label);
  final String label;
}

class Question {
  const Question({
    required this.id,
    required this.text,
    required this.mode,
    required this.category,
    required this.mood,
    this.choices = const [],
  });
  final String id, text;
  final Mode mode;
  final Category category;
  final Mood mood;
  final List<String> choices;

  factory Question.fromJson(Map<String, dynamic> data) {
    String field(String key) {
      final value = data[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('$key が空です');
      }
      return value.trim();
    }

    T parsed<T extends Enum>(List<T> values, String key) {
      final name = field(key);
      return values.firstWhere(
        (x) => x.name == name,
        orElse: () => throw FormatException('不明な $key: $name'),
      );
    }

    final mode = parsed(Mode.values, 'mode');
    final raw = data.containsKey('choices') ? data['choices'] : [];
    if (raw is! List ||
        raw.length != (mode == Mode.choice ? 2 : 0) ||
        raw.any((x) => x is! String || x.trim().isEmpty)) {
      throw const FormatException('二択には選択肢が2つ必要です。他のモードでは省略します');
    }
    final options = raw.cast<String>().map((s) => s.trim()).toList();
    if (options.toSet().length != options.length) {
      throw const FormatException('選択肢が同じです');
    }
    return Question(
      id: field('id'),
      text: field('text'),
      mode: mode,
      category: parsed(Category.values, 'category'),
      mood: parsed(Mood.values, 'mood'),
      choices: List.unmodifiable(options),
    );
  }
}
