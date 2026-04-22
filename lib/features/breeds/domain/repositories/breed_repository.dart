import '../entities/breed.dart';

/// Repository interface for breed data operations
/// 
/// This interface defines the contract for breed data access.
/// It belongs to the domain layer and is implemented in the data layer.
/// This inversion of dependency allows the domain layer to remain
/// independent of data sources and implementation details.
abstract class BreedRepository {
  /// Fetches all available dog breeds from the data source
  /// 
  /// Returns a list of [Breed] entities.
  /// Throws exceptions if the operation fails.
  Future<List<Breed>> getAllBreeds();
  
  /// Fetches image URLs for a specific breed
  /// 
  /// Parameters:
  /// - [breedName]: The name of the breed to fetch images for
  /// - [limit]: Maximum number of images to fetch (default: 12)
  /// 
  /// Returns a list of image URL strings.
  /// Throws exceptions if the operation fails.
  Future<List<String>> getBreedImages(String breedName, {int limit = 12});
}
