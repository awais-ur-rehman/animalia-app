part of 'child_profile_bloc.dart';

sealed class ChildProfileEvent extends Equatable {
  const ChildProfileEvent();
  @override
  List<Object?> get props => [];
}

class NameChanged extends ChildProfileEvent {
  final String name;
  const NameChanged(this.name);
  @override
  List<Object?> get props => [name];
}

class AvatarChanged extends ChildProfileEvent {
  final String avatar;
  const AvatarChanged(this.avatar);
  @override
  List<Object?> get props => [avatar];
}

class AgeBandChanged extends ChildProfileEvent {
  final String band;
  const AgeBandChanged(this.band);
  @override
  List<Object?> get props => [band];
}

class SaveRequested extends ChildProfileEvent {
  const SaveRequested();
}
