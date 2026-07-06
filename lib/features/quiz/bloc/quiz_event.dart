part of 'quiz_bloc.dart';

sealed class QuizEvent extends Equatable {
  const QuizEvent();
  @override
  List<Object?> get props => [];
}

class QuizLoaded extends QuizEvent {
  const QuizLoaded();
}

class AnswerSelected extends QuizEvent {
  final int index;
  final bool correct;
  const AnswerSelected({required this.index, required this.correct});
  @override
  List<Object?> get props => [index, correct];
}

class NextPressed extends QuizEvent {
  const NextPressed();
}
