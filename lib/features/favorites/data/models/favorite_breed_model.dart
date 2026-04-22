import 'dart:convert';
import '../../../breeds/data/models/breed_model.dart';
import '../../../breeds/domain/entities/breed.dart';
import '../../domain/entities/favorite_breed.dart';

/// Data model for FavoriteBreed
/// 
/// Handles serialization/deserialization for local storage.
class FavoriteBreedModel {
  final BreedModel breed;
  final DateTime favoritedAt;
  
  const FavoriteBreedModel({
    required this.breed,
    required this.favoritedAt,
  });
  
  /// Converts to domain entity
  FavoriteBreed toEntity() {
    return FavoriteBreed(
      breed: breed.toEntity(),
      favoritedAt: favoritedAt,
    );
  }
  
  /// Creates from domain entity
  factory FavoriteBreedModel.fromEntity(FavoriteBreed favorite) {
    return FavoriteBreedModel(
      breed: BreedModel.fromEntity(favorite.breed),
      favoritedAt: favorite.favoritedAt,
    );
  }
  
  /// Converts to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'breed': breed.toJson(),
      'favoritedAt': favoritedAt.toIso8601String(),
    };
  }
  
  /// Creates from JSON from storage
  factory FavoriteBreedModel.fromJson(Map<String, dynamic> json) {
    return FavoriteBreedModel(
      breed: BreedModel.fromJson(json['breed'] as Map<String, dynamic>),
      favoritedAt: DateTime.parse(json['favoritedAt'] as String),
    );
  }
  
  /// Encodes a list of favorites to JSON string for storage
  static String encodeList(List<FavoriteBreedModel> favorites) {
    return jsonEncode(favorites.map((f) => f.toJson()).toList());
  }
  
  /// Decodes JSON string to list of favorites from storage
  static List<FavoriteBreedModel> decodeList(String jsonString) {
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList
        .map((json) => FavoriteBreedModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
