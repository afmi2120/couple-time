import 'dart:convert';

import '../models/question.dart';

/// ファイルの読み込みは起動側が担当。ここでは文字列だけを扱う。
class QuestionRepository {
  const QuestionRepository(this.all);
  final List<Question> all;
  factory QuestionRepository.parse(String source) {
    final rows = jsonDecode(source);
    if (rows is! List || rows.isEmpty) throw const FormatException('質問がありません');
    final ids = <String>{}, texts = <String>{}, pairs = <String>{};
    final result = <Question>[];
    for (final (i, row) in rows.indexed) {
      try {
        if (row is! Map<String, dynamic>) {
          throw const FormatException('オブジェクトではありません');
        }
        final q = Question.fromJson(row);
        if (!ids.add(q.id)) throw FormatException('IDが重複しています: ${q.id}');
        if (!texts.add(q.text)) throw const FormatException('質問文が重複しています');
        if (q.choices.isNotEmpty &&
            !pairs.add(jsonEncode(q.choices.toList()..sort()))) {
          throw const FormatException('同じ二択があります');
        }
        result.add(q);
      } on FormatException catch (e) {
        throw FormatException('${i + 1}件目: ${e.message}');
      }
    }
    return QuestionRepository(List.unmodifiable(result));
  }
  Question daily(DateTime local) {
    // 端末の暦日を使い、夏時間でも同じ日に同じ質問を表示する。
    final days = DateTime.utc(
      local.year,
      local.month,
      local.day,
    ).difference(DateTime.utc(2025)).inDays;
    // ホームを開いた直後にも、気軽に話し始められる一問を選ぶ。
    final easy = all
        .where((q) => q.mode != Mode.choice && q.mood != Mood.thrill)
        .toList();
    final candidates = easy.isEmpty ? all : easy;
    return candidates[days % candidates.length];
  }
}
