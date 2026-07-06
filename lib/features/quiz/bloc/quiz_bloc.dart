import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/quiz_repository.dart';

part 'quiz_event.dart';
part 'quiz_state.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  final QuizRepository _repo;
  final String animalId;

  QuizBloc(this._repo, this.animalId) : super(QuizInitial()) {
    on<QuizLoaded>(_onLoad);
    on<AnswerSelected>(_onAnswer);
    on<NextPressed>(_onNext);
  }

  Future<void> _onLoad(QuizLoaded e, Emitter<QuizState> emit) async {
    emit(QuizLoading());
    final questions = await _repo.questionsForAnimal(animalId);
    if (questions.isEmpty) {
      emit(QuizNoQuiz());
      return;
    }
    emit(QuizInProgress(
      questions: questions,
      currentIndex: 0,
      correctCount: 0,
      selectedIndex: null,
      selectedCorrect: null,
    ));
  }

  void _onAnswer(AnswerSelected e, Emitter<QuizState> emit) {
    if (state is! QuizInProgress) return;
    final s = state as QuizInProgress;
    if (s.selectedIndex != null) return;
    emit(s.copyWith(
      selectedIndex: e.index,
      selectedCorrect: e.correct,
      correctCount: s.correctCount + (e.correct ? 1 : 0),
    ));
  }

  Future<void> _onNext(NextPressed e, Emitter<QuizState> emit) async {
    if (state is! QuizInProgress) return;
    final s = state as QuizInProgress;

    if (s.currentIndex < s.questions.length - 1) {
      emit(s.copyWith(
        currentIndex: s.currentIndex + 1,
        selectedIndex: null,
        selectedCorrect: null,
        clearSelection: true,
      ));
      return;
    }

    final score = (s.correctCount / s.questions.length * 100).round();
    final passed = score >= 70;
    await _repo.saveAttempt(
      animalId: animalId,
      scorePercent: score,
      passed: passed,
    );
    emit(QuizFinished(
      correct: s.correctCount,
      total: s.questions.length,
      score: score,
      passed: passed,
    ));
  }
}
