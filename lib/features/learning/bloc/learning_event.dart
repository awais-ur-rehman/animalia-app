part of 'learning_bloc.dart';

sealed class LearningEvent extends Equatable {
  const LearningEvent();
  @override
  List<Object?> get props => [];
}

class LearningLoaded extends LearningEvent {
  final String animalId;
  const LearningLoaded(this.animalId);
  @override
  List<Object?> get props => [animalId];
}
