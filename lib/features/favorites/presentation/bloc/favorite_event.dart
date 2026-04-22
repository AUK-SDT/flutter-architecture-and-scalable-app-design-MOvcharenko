import 'package:equatable/equatable.dart';
import '../../../breeds/domain/entities/breed.dart';

/// Events for FavoritesBloc
/// 
/// These events represent actions users can take with favorites.

sealed class FavoriteEvent extends Equatable {
  const FavoriteEvent();

  @override
  List<Object?> get props => [];
}

/// Event: Load all favorites
class LoadFavorites extends FavoriteEvent {
  const LoadFavorites();
}

/// Event: Toggle a breed's favorite status
class ToggleFavoriteEvent extends FavoriteEvent {
  final Breed breed;

  const ToggleFavoriteEvent(this.breed);

  @override
  List<Object?> get props => [breed];
}

/// Event: Clear all favorites
class ClearAllFavorites extends FavoriteEvent {
  const ClearAllFavorites();
}

/// Event: Check if a breed is favorited
class CheckFavoriteStatus extends FavoriteEvent {
  final String breedId;

  const CheckFavoriteStatus(this.breedId);

  @override
  List<Object?> get props => [breedId];
}
