import '../models/breed_model.dart';

/// Interface for remote data source (API)
/// 
/// Defines the contract for fetching data from the remote API.
/// This abstraction allows us to mock the data source for testing
/// and swap implementations if needed.
abstract class BreedRemoteDataSource {
  /// Fetches all breeds from the Dog CEO API
  /// 
  /// Returns a list of [BreedModel] objects.
  /// Throws exceptions if the network request fails.
  Future<List<BreedModel>> getAllBreeds();
  
  /// Fetches images for a specific breed
  /// 
  /// Parameters:
  /// - [breedName]: Name of the breed
  /// - [limit]: Maximum number of images to return
  /// 
  /// Returns a list of image URL strings.
  /// Throws exceptions if the network request fails.
  Future<List<String>> getBreedImages(String breedName, int limit);
}
