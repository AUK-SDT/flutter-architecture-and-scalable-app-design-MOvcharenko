/// Core constants for the application
/// 
/// Contains API endpoints and configuration values that are used
/// throughout the application.
class ApiConstants {
  /// Base URL for Dog CEO API
  /// This is a free, open API that requires no authentication
  static const String baseUrl = 'https://dog.ceo/api';
  
  /// Endpoints
  static const String breedsEndpoint = '/breeds/list/all';
  static String breedImagesEndpoint(String breed) => '/breed/$breed/images';
  
  /// API response keys
  static const String statusKey = 'status';
  static const String messageKey = 'message';
  static const String successStatus = 'success';
}

/// Storage keys for local persistence
class StorageKeys {
  static const String favoriteBreedsKey = 'favorite_breeds';
}
