import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:dio/dio.dart';
import '../data/profile_repository.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _repo;

  ProfileBloc(this._repo) : super(ProfileInitial()) {
    on<ProfileLoaded>(_onLoad);
    on<LogoutRequested>(_onLogout);
    on<DeleteAccountRequested>(_onDelete);
  }

  Future<void> _onLoad(ProfileLoaded e, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());
    try {
      final stats = await _repo.loadStats();
      emit(ProfileReady(stats));
    } catch (_) {
      emit(ProfileError('Could not load profile.'));
    }
  }

  Future<void> _onLogout(LogoutRequested e, Emitter<ProfileState> emit) async {
    await _repo.logout();
    emit(ProfileSignedOut());
  }

  Future<void> _onDelete(DeleteAccountRequested e, Emitter<ProfileState> emit) async {
    final current = state;
    if (current is ProfileReady) {
      emit(current.copyWith(deleting: true));
    }
    try {
      await _repo.deleteAccount();
      emit(ProfileDeleted());
    } on DioException {
      emit(ProfileError('Could not delete account. Check your connection and try again.'));
      if (current is ProfileReady) emit(current);
    } catch (_) {
      emit(ProfileError('Something went wrong.'));
      if (current is ProfileReady) emit(current);
    }
  }
}
