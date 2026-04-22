import 'package:equatable/equatable.dart';

/// Events for BreedBloc
/// 
/// These events represent user actions or system events that
/// trigger state changes in the BreedBloc.

/// Base class for all breed events
sealed class BreedEvent extends Equatable {
  const BreedEvent();

  @override
  List<Object?> get props => [];
}

/// Event: Load all breeds from API
class LoadBreeds extends BreedEvent {
  const LoadBreeds();
}

/// Event: Search/filter breeds by query
class SearchBreeds extends BreedEvent {
  final String query;

  const SearchBreeds(this.query);

  @override
  List<Object?> get props => [query];
}

/// Event: Retry loading breeds (after error)
class RetryLoadBreeds extends BreedEvent {
  const RetryLoadBreeds();
}
