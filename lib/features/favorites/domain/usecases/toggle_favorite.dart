import '../../../../core/usecases/usecase.dart';
import '../../../breeds/domain/entities/breed.dart';
import '../entities/favorite_breed.dart';
import '../repositories/favorite_repository.dart';

/// Parameters for toggling a favorite
class ToggleFavoriteParams {
  final Breed breed;
  
  const ToggleFavoriteParams({required this.breed});
}

/// Use case for toggling a breed's favorite status
/// 
/// Business logic: If the breed is already favorited, remove it.
/// If it's not favorited, add it. Returns the new state.
class ToggleFavorite extends UseCase<FavoriteBreed?, ToggleFavoriteParams> {
  final FavoriteRepository repository;
  
  ToggleFavorite(this.repository);
  
  @override
  Future<FavoriteBreed?> call(ToggleFavoriteParams params) async {
    final isFavorited = await repository.isFavorite(params.breed.id);
    
    if (isFavorited) {
      // Remove from favorites
      await repository.removeFavorite(params.breed.id);
      return null; // Returning null indicates it was removed
    } else {
      // Add to favorites
      return await repository.addFavorite(params.breed);
    }
  }
}
