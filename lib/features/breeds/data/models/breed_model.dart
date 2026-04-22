import '../../domain/entities/breed.dart';

/// Data Transfer Object for Breed
/// 
/// This model is responsible for converting between JSON (from API)
/// and domain entities. It belongs to the data layer and knows about
/// the API structure, while the domain layer remains clean.
class BreedModel {
  final String name;
  final List<String> subBreeds;
  
  const BreedModel({
    required this.name,
    required this.subBreeds,
  });
  
  /// Creates a BreedModel from a JSON map entry
  /// 
  /// The Dog CEO API returns breeds as a map where:
  /// - Key: breed name
  /// - Value: list of sub-breeds
  factory BreedModel.fromMapEntry(MapEntry<String, dynamic> entry) {
    return BreedModel(
      name: entry.key,
      subBreeds: List<String>.from(entry.value as List),
    );
  }
  
  /// Converts this model to a domain entity
  /// 
  /// This method transforms the data layer model into a domain
  /// layer entity, maintaining clean architecture boundaries.
  Breed toEntity() {
    return Breed(
      id: name, // Using name as ID for simplicity
      name: name,
      subBreeds: subBreeds,
    );
  }
  
  /// Creates a BreedModel from a domain entity
  /// 
  /// Used when we need to convert domain entities back to DTOs,
  /// for example when caching data locally.
  factory BreedModel.fromEntity(Breed breed) {
    return BreedModel(
      name: breed.name,
      subBreeds: breed.subBreeds,
    );
  }
  
  /// Converts to JSON for caching
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'subBreeds': subBreeds,
    };
  }
  
  /// Creates from JSON for caching
  factory BreedModel.fromJson(Map<String, dynamic> json) {
    return BreedModel(
      name: json['name'] as String,
      subBreeds: List<String>.from(json['subBreeds'] as List),
    );
  }
}
