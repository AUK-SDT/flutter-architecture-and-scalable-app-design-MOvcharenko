import 'package:equatable/equatable.dart';
import '../../domain/entities/breed.dart';

/// States for BreedBloc
/// 
/// These states represent different UI states that the breeds
/// list screen can be in.

/// Base class for all breed states
sealed class BreedState extends Equatable {
  const BreedState();

  @override
  List<Object?> get props => [];
}

/// STATE: Initial state (before any data is loaded)
class BreedInitial extends BreedState {
  const BreedInitial();
}

/// STATE: Loading - Fetching data from API
class BreedLoading extends BreedState {
  const BreedLoading();
}

/// STATE: Loaded - Data successfully fetched and available
class BreedLoaded extends BreedState {
  final List<Breed> breeds;
  final String searchQuery;

  const BreedLoaded({
    required this.breeds,
    this.searchQuery = '',
  });

  /// Computed property: Get filtered breeds based on search query
  /// 
  /// This filtering logic is placed here in the state rather than
  /// in the BLoC to keep the BLoC logic simpler and make the state
  /// more self-contained.
  List<Breed> get filteredBreeds {
    if (searchQuery.isEmpty) {
      return breeds;
    }
    
    final query = searchQuery.trim().toLowerCase();
    return breeds.where((breed) {
      return breed.name.toLowerCase().contains(query) ||
          breed.subBreeds.any((sub) => sub.toLowerCase().contains(query));
    }).toList();
  }

  /// Helper method to create a copy with updated fields
  BreedLoaded copyWith({
    List<Breed>? breeds,
    String? searchQuery,
  }) {
    return BreedLoaded(
      breeds: breeds ?? this.breeds,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [breeds, searchQuery];
}

/// STATE: Error - Something went wrong
class BreedError extends BreedState {
  final String message;

  const BreedError(this.message);

  @override
  List<Object?> get props => [message];
}
