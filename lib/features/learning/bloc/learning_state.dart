part of 'learning_bloc.dart';

sealed class LearningState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LearningInitial extends LearningState {}

class LearningLoading extends LearningState {}

class LearningReady extends LearningState {
  final Animal animal;
  LearningReady(this.animal);
  @override
  List<Object?> get props => [animal];
}

class LearningNotFound extends LearningState {}

class LearningError extends LearningState {
  final String message;
  LearningError(this.message);
  @override
  List<Object?> get props => [message];
}
