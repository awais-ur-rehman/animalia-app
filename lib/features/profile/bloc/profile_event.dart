part of 'profile_bloc.dart';

sealed class ProfileEvent extends Equatable {
  const ProfileEvent();
  @override
  List<Object?> get props => [];
}

class ProfileLoaded extends ProfileEvent {
  const ProfileLoaded();
}

class LogoutRequested extends ProfileEvent {
  const LogoutRequested();
}

class DeleteAccountRequested extends ProfileEvent {
  const DeleteAccountRequested();
}
