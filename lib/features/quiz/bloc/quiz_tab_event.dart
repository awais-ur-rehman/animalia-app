part of 'quiz_tab_bloc.dart';

sealed class QuizTabEvent extends Equatable {
  const QuizTabEvent();
  @override
  List<Object?> get props => [];
}

class QuizTabLoaded extends QuizTabEvent {
  const QuizTabLoaded();
}
