import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../shared/models/animal.dart';
import '../../library/data/animal_repository.dart';
import '../data/quiz_repository.dart';

part 'quiz_tab_event.dart';
part 'quiz_tab_state.dart';

class QuizTabEntry extends Equatable {
  final Animal animal;
  final int? bestScore;
  const QuizTabEntry({required this.animal, this.bestScore});

  @override
  List<Object?> get props => [animal, bestScore];
}

class QuizTabBloc extends Bloc<QuizTabEvent, QuizTabState> {
  final AnimalRepository _animalRepo;
  final QuizRepository _quizRepo;

  QuizTabBloc(this._animalRepo, this._quizRepo) : super(QuizTabInitial()) {
    on<QuizTabLoaded>(_onLoad);
  }

  Future<void> _onLoad(QuizTabLoaded e, Emitter<QuizTabState> emit) async {
    if (state is QuizTabInitial) emit(QuizTabLoading());
    try {
      final all = await _animalRepo.getAll();
      final unlocked = await _animalRepo.unlockedIds();
      final unlockedAnimals = all.where((a) => unlocked.contains(a.id)).toList();

      final entries = <QuizTabEntry>[];
      for (final a in unlockedAnimals) {
        final attempts = await _quizRepo.attemptsForAnimal(a.id);
        final best = attempts.isEmpty
            ? null
            : attempts.map((e) => e.scorePercent).reduce((a, b) => a > b ? a : b);
        entries.add(QuizTabEntry(animal: a, bestScore: best));
      }

      emit(QuizTabReady(entries));
    } catch (_) {
      emit(QuizTabError('Could not load quizzes.'));
    }
  }
}
