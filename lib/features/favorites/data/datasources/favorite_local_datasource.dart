import '../models/favorite_breed_model.dart';

/// Interface for local data source (SharedPreferences)
/// 
/// Defines the contract for persisting favorites locally.
abstract class FavoriteLocalDataSource {
  /// Gets all favorites from local storage
  Future<List<FavoriteBreedModel>> getFavorites();
  
  /// Saves favorites to local storage
  Future<void> saveFavorites(List<FavoriteBreedModel> favorites);
  
  /// Clears all favorites from local storage
  Future<void> clearFavorites();
}
