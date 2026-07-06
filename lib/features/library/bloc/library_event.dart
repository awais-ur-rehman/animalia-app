part of 'library_bloc.dart';

sealed class LibraryEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class LibraryLoaded extends LibraryEvent {}

class LibraryCategoryFiltered extends LibraryEvent {
  final String? category;
  LibraryCategoryFiltered(this.category);
  @override
  List<Object?> get props => [category];
}
