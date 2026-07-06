part of 'child_profile_bloc.dart';

class ChildProfileState extends Equatable {
  final String name;
  final String avatar;
  final String band;
  final bool saving;
  final String? error;
  final bool? savedSynced;

  const ChildProfileState({
    this.name = '',
    this.avatar = 'avatar_bee',
    this.band = '7-9',
    this.saving = false,
    this.error,
    this.savedSynced,
  });

  ChildProfileState copyWith({
    String? name,
    String? avatar,
    String? band,
    bool? saving,
    String? error,
    bool clearError = false,
    bool? savedSynced,
  }) {
    return ChildProfileState(
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      band: band ?? this.band,
      saving: saving ?? this.saving,
      error: clearError ? null : (error ?? this.error),
      savedSynced: savedSynced ?? this.savedSynced,
    );
  }

  @override
  List<Object?> get props => [name, avatar, band, saving, error, savedSynced];
}
