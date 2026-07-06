part of 'profile_bloc.dart';

sealed class ProfileState extends Equatable {
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileReady extends ProfileState {
  final ProfileStats stats;
  final bool deleting;
  ProfileReady(this.stats, {this.deleting = false});

  ProfileReady copyWith({ProfileStats? stats, bool? deleting}) {
    return ProfileReady(stats ?? this.stats, deleting: deleting ?? this.deleting);
  }

  @override
  List<Object?> get props => [stats, deleting];
}

class ProfileSignedOut extends ProfileState {}

class ProfileDeleted extends ProfileState {}

class ProfileError extends ProfileState {
  final String message;
  ProfileError(this.message);
  @override
  List<Object?> get props => [message];
}
