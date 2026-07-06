import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
// ignore: unused_import
import '../../../shared/models/animal.dart';
import '../../library/data/animal_repository.dart';

part 'learning_event.dart';
part 'learning_state.dart';

class LearningBloc extends Bloc<LearningEvent, LearningState> {
  final AnimalRepository _repo;

  LearningBloc(this._repo) : super(LearningInitial()) {
    on<LearningLoaded>(_onLoad);
  }

  Future<void> _onLoad(LearningLoaded e, Emitter<LearningState> emit) async {
    emit(LearningLoading());
    try {
      final animal = await _repo.getById(e.animalId);
      if (animal == null) {
        emit(LearningNotFound());
        return;
      }
      emit(LearningReady(animal));
    } catch (_) {
      emit(LearningError('Could not load animal.'));
    }
  }
}
