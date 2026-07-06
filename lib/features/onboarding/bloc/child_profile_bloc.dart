import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../data/child_repository.dart';

part 'child_profile_event.dart';
part 'child_profile_state.dart';

class ChildProfileBloc extends Bloc<ChildProfileEvent, ChildProfileState> {
  final ChildRepository _repo;

  ChildProfileBloc(this._repo) : super(const ChildProfileState()) {
    on<NameChanged>((e, emit) => emit(state.copyWith(name: e.name, clearError: true)));
    on<AvatarChanged>((e, emit) => emit(state.copyWith(avatar: e.avatar)));
    on<AgeBandChanged>((e, emit) => emit(state.copyWith(band: e.band)));
    on<SaveRequested>(_save);
  }

  Future<void> _save(SaveRequested e, Emitter<ChildProfileState> emit) async {
    if (state.name.trim().isEmpty) {
      emit(state.copyWith(error: "Please enter your child's name."));
      return;
    }
    emit(state.copyWith(saving: true, clearError: true));
    try {
      final synced = await _repo.saveChild(
        name: state.name.trim(),
        avatarKey: state.avatar,
        ageBand: state.band,
      );
      emit(state.copyWith(saving: false, savedSynced: synced));
    } catch (_) {
      emit(state.copyWith(saving: false, error: 'Could not save. Please try again.'));
    }
  }
}
