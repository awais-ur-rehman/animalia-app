part of 'quiz_bloc.dart';

sealed class QuizState extends Equatable {
  @override
  List<Object?> get props => [];
}

class QuizInitial extends QuizState {}

class QuizLoading extends QuizState {}

class QuizNoQuiz extends QuizState {}

class QuizInProgress extends QuizState {
  final List<dynamic> questions;
  final int currentIndex;
  final int correctCount;
  final int? selectedIndex;
  final bool? selectedCorrect;

  QuizInProgress({
    required this.questions,
    required this.currentIndex,
    required this.correctCount,
    required this.selectedIndex,
    required this.selectedCorrect,
  });

  dynamic get currentQuestion => questions[currentIndex];
  bool get isLast => currentIndex >= questions.length - 1;

  QuizInProgress copyWith({
    int? currentIndex,
    int? correctCount,
    int? selectedIndex,
    bool? selectedCorrect,
    bool clearSelection = false,
  }) {
    return QuizInProgress(
      questions: questions,
      currentIndex: currentIndex ?? this.currentIndex,
      correctCount: correctCount ?? this.correctCount,
      selectedIndex: clearSelection ? null : (selectedIndex ?? this.selectedIndex),
      selectedCorrect: clearSelection ? null : (selectedCorrect ?? this.selectedCorrect),
    );
  }

  @override
  List<Object?> get props => [questions, currentIndex, correctCount, selectedIndex, selectedCorrect];
}

class QuizFinished extends QuizState {
  final int correct;
  final int total;
  final int score;
  final bool passed;

  QuizFinished({
    required this.correct,
    required this.total,
    required this.score,
    required this.passed,
  });

  @override
  List<Object?> get props => [correct, total, score, passed];
}
