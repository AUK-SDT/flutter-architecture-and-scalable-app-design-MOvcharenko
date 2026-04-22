import 'package:equatable/equatable.dart';
import '../../domain/entities/favorite_breed.dart';

/// States for FavoritesBloc

sealed class FavoriteState extends Equatable {
  const FavoriteState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class FavoriteInitial extends FavoriteState {
  const FavoriteInitial();
}

/// Loading favorites
class FavoriteLoading extends FavoriteState {
  const FavoriteLoading();
}

/// Favorites loaded successfully
class FavoriteLoaded extends FavoriteState {
  final List<FavoriteBreed> favorites;
  final Set<String> favoriteIds; // Quick lookup

  const FavoriteLoaded({
    required this.favorites,
    required this.favoriteIds,
  });

  /// Check if a breed is favorited (O(1) lookup)
  bool isFavorite(String breedId) => favoriteIds.contains(breedId);

  @override
  List<Object?> get props => [favorites, favoriteIds];
}

/// Error state
class FavoriteError extends FavoriteState {
  final String message;

  const FavoriteError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Action completed (e.g., favorite toggled, all cleared)
class FavoriteActionComplete extends FavoriteState {
  final String message;
  final List<FavoriteBreed> favorites;
  final Set<String> favoriteIds;

  const FavoriteActionComplete({
    required this.message,
    required this.favorites,
    required this.favoriteIds,
  });

  @override
  List<Object?> get props => [message, favorites, favoriteIds];
}
