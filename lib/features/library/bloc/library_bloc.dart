import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../shared/models/animal.dart';
import '../data/animal_repository.dart';

part 'library_event.dart';
part 'library_state.dart';

class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  final AnimalRepository _repo;

  LibraryBloc(this._repo) : super(LibraryInitial()) {
    on<LibraryLoaded>(_onLoad);
    on<LibraryCategoryFiltered>(_onFilter);
  }

  Future<void> _onLoad(LibraryLoaded e, Emitter<LibraryState> emit) async {
    emit(LibraryLoading());
    try {
      final all = await _repo.getAll();
      final unlocked = await _repo.unlockedIds();
      emit(LibraryReady(animals: all, unlockedIds: unlocked, category: null));
    } catch (_) {
      emit(LibraryError('Could not load animals. Please restart the app.'));
    }
  }

  Future<void> _onFilter(LibraryCategoryFiltered e, Emitter<LibraryState> emit) async {
    if (state is! LibraryReady) return;
    final current = state as LibraryReady;
    final all = await _repo.getAll();
    final filtered = e.category == null ? all : all.where((a) => a.category == e.category).toList();
    emit(LibraryReady(animals: filtered, unlockedIds: current.unlockedIds, category: e.category));
  }
}
