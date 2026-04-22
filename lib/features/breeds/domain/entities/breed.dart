import 'package:equatable/equatable.dart';

/// Domain entity representing a dog breed
/// 
/// This is a pure business object that contains no framework-specific code.
/// It represents a dog breed in the domain layer and is independent of
/// data sources or UI frameworks.
class Breed extends Equatable {
  /// Unique identifier for the breed (breed name in lowercase)
  final String id;
  
  /// Display name of the breed
  final String name;
  
  /// List of sub-breeds (variations of this breed)
  final List<String> subBreeds;
  
  const Breed({
    required this.id,
    required this.name,
    required this.subBreeds,
  });
  
  /// Returns formatted display name (capitalized)
  String get displayName {
    return name[0].toUpperCase() + name.substring(1);
  }
  
  /// Checks if breed has sub-breeds
  bool get hasSubBreeds => subBreeds.isNotEmpty;
  
  /// Returns formatted sub-breed information
  String get subBreedInfo {
    if (subBreeds.isEmpty) return 'No sub-breeds';
    return '${subBreeds.length} sub-breed${subBreeds.length > 1 ? 's' : ''}';
  }
  
  @override
  List<Object?> get props => [id, name, subBreeds];
  
  @override
  String toString() => 'Breed(id: $id, name: $name, subBreeds: $subBreeds)';
}
