part of 'quiz_tab_bloc.dart';

sealed class QuizTabState extends Equatable {
  @override
  List<Object?> get props => [];
}

class QuizTabInitial extends QuizTabState {}

class QuizTabLoading extends QuizTabState {}

class QuizTabReady extends QuizTabState {
  final List<QuizTabEntry> entries;
  QuizTabReady(this.entries);
  @override
  List<Object?> get props => [entries];
}

class QuizTabError extends QuizTabState {
  final String message;
  QuizTabError(this.message);
  @override
  List<Object?> get props => [message];
}
