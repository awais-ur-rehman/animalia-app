part of 'library_bloc.dart';

sealed class LibraryState extends Equatable {
  @override
  List<Object?> get props => [];
}

class LibraryInitial extends LibraryState {}

class LibraryLoading extends LibraryState {}

class LibraryReady extends LibraryState {
  final List<Animal> animals;
  final Set<String> unlockedIds;
  final String? category;

  LibraryReady({required this.animals, required this.unlockedIds, this.category});

  @override
  List<Object?> get props => [animals, unlockedIds, category];
}

class LibraryError extends LibraryState {
  final String message;
  LibraryError(this.message);
  @override
  List<Object?> get props => [message];
}
