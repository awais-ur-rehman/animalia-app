class TrueFalseQuestion {
  final String id;
  final String prompt;
  final bool answer;

  const TrueFalseQuestion({
    required this.id,
    required this.prompt,
    required this.answer,
  });

  factory TrueFalseQuestion.fromJson(Map<String, dynamic> j) => TrueFalseQuestion(
        id: j['id'] as String,
        prompt: j['prompt'] as String,
        answer: j['answer'] as bool,
      );
}

class MultipleChoiceQuestion {
  final String id;
  final String prompt;
  final List<String> options;
  final int answerIndex;

  const MultipleChoiceQuestion({
    required this.id,
    required this.prompt,
    required this.options,
    required this.answerIndex,
  });

  factory MultipleChoiceQuestion.fromJson(Map<String, dynamic> j) => MultipleChoiceQuestion(
        id: j['id'] as String,
        prompt: j['prompt'] as String,
        options: List<String>.from(j['options'] as List),
        answerIndex: j['answerIndex'] as int,
      );
}

class AnimalQuiz {
  final String animalId;
  final List<TrueFalseQuestion> band46;
  final List<MultipleChoiceQuestion> band79;
  final List<MultipleChoiceQuestion> band1012;

  const AnimalQuiz({
    required this.animalId,
    required this.band46,
    required this.band79,
    required this.band1012,
  });

  factory AnimalQuiz.fromJson(Map<String, dynamic> j) {
    final q = j['questions'] as Map<String, dynamic>;
    return AnimalQuiz(
      animalId: j['animalId'] as String,
      band46: (q['4-6'] as List? ?? []).map((e) => TrueFalseQuestion.fromJson(e as Map<String, dynamic>)).toList(),
      band79: (q['7-9'] as List? ?? []).map((e) => MultipleChoiceQuestion.fromJson(e as Map<String, dynamic>)).toList(),
      band1012: (q['10-12'] as List? ?? []).map((e) => MultipleChoiceQuestion.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}
