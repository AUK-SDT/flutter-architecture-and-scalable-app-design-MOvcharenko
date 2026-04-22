import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../models/favorite_breed_model.dart';
import 'favorite_local_datasource.dart';

/// Implementation of local data source using SharedPreferences
/// 
/// This class handles persisting favorites to device storage using
/// the shared_preferences package. Favorites are stored as a JSON string.
class FavoriteLocalDataSourceImpl implements FavoriteLocalDataSource {
  final SharedPreferences sharedPreferences;
  
  FavoriteLocalDataSourceImpl({required this.sharedPreferences});
  
  @override
  Future<List<FavoriteBreedModel>> getFavorites() async {
    try {
      final jsonString = sharedPreferences.getString(StorageKeys.favoriteBreedsKey);
      
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      
      return FavoriteBreedModel.decodeList(jsonString);
    } catch (e) {
      throw CacheFailure('Failed to load favorites: ${e.toString()}');
    }
  }
  
  @override
  Future<void> saveFavorites(List<FavoriteBreedModel> favorites) async {
    try {
      final jsonString = FavoriteBreedModel.encodeList(favorites);
      await sharedPreferences.setString(StorageKeys.favoriteBreedsKey, jsonString);
    } catch (e) {
      throw CacheFailure('Failed to save favorites: ${e.toString()}');
    }
  }
  
  @override
  Future<void> clearFavorites() async {
    try {
      await sharedPreferences.remove(StorageKeys.favoriteBreedsKey);
    } catch (e) {
      throw CacheFailure('Failed to clear favorites: ${e.toString()}');
    }
  }
}
