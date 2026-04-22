import '../../../breeds/domain/entities/breed.dart';
import '../entities/favorite_breed.dart';

/// Repository interface for managing favorite breeds
/// 
/// This interface defines operations for persisting and retrieving
/// favorite breeds. It abstracts away the storage implementation
/// (could be local database, shared preferences, remote server, etc.)
abstract class FavoriteRepository {
  /// Gets all favorite breeds
  /// 
  /// Returns a list of [FavoriteBreed] sorted by when they were favorited
  /// (most recent first).
  Future<List<FavoriteBreed>> getFavorites();
  
  /// Adds a breed to favorites
  /// 
  /// Parameters:
  /// - [breed]: The breed to add to favorites
  /// 
  /// Returns the created [FavoriteBreed] with timestamp.
  Future<FavoriteBreed> addFavorite(Breed breed);
  
  /// Removes a breed from favorites
  /// 
  /// Parameters:
  /// - [breedId]: The ID of the breed to remove
  /// 
  /// Returns true if the breed was removed, false if it wasn't in favorites.
  Future<bool> removeFavorite(String breedId);
  
  /// Checks if a breed is favorited
  /// 
  /// Parameters:
  /// - [breedId]: The ID of the breed to check
  /// 
  /// Returns true if the breed is in favorites.
  Future<bool> isFavorite(String breedId);
  
  /// Clears all favorites
  /// 
  /// Returns the number of favorites that were cleared.
  Future<int> clearAllFavorites();
}
