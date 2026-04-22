import '../../../breeds/domain/entities/breed.dart';
import '../../domain/entities/favorite_breed.dart';
import '../../domain/repositories/favorite_repository.dart';
import '../datasources/favorite_local_datasource.dart';
import '../models/favorite_breed_model.dart';
import '../../../breeds/data/models/breed_model.dart';

/// Implementation of FavoriteRepository
/// 
/// This repository manages favorite breeds using local storage.
/// It handles the business logic for adding, removing, and querying favorites.
class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteLocalDataSource localDataSource;
  
  FavoriteRepositoryImpl({required this.localDataSource});
  
  @override
  Future<List<FavoriteBreed>> getFavorites() async {
    final models = await localDataSource.getFavorites();
    return models.map((model) => model.toEntity()).toList();
  }
  
  @override
  Future<FavoriteBreed> addFavorite(Breed breed) async {
    // Get current favorites
    final favorites = await localDataSource.getFavorites();
    
    // Check if already favorited
    final existingIndex = favorites.indexWhere(
      (f) => f.breed.name == breed.name,
    );
    
    if (existingIndex != -1) {
      // Already favorited, return existing
      return favorites[existingIndex].toEntity();
    }
    
    // Create new favorite with current timestamp
    final newFavorite = FavoriteBreedModel(
      breed: BreedModel.fromEntity(breed),
      favoritedAt: DateTime.now(),
    );
    
    // Add to list and save
    favorites.add(newFavorite);
    await localDataSource.saveFavorites(favorites);
    
    return newFavorite.toEntity();
  }
  
  @override
  Future<bool> removeFavorite(String breedId) async {
    // Get current favorites
    final favorites = await localDataSource.getFavorites();
    
    // Find and remove
    final initialLength = favorites.length;
    favorites.removeWhere((f) => f.breed.name == breedId);
    
    if (favorites.length < initialLength) {
      // Something was removed
      await localDataSource.saveFavorites(favorites);
      return true;
    }
    
    return false;
  }
  
  @override
  Future<bool> isFavorite(String breedId) async {
    final favorites = await localDataSource.getFavorites();
    return favorites.any((f) => f.breed.name == breedId);
  }
  
  @override
  Future<int> clearAllFavorites() async {
    final favorites = await localDataSource.getFavorites();
    final count = favorites.length;
    await localDataSource.clearFavorites();
    return count;
  }
}
