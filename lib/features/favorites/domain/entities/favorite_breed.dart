import 'package:equatable/equatable.dart';
import '../../../breeds/domain/entities/breed.dart';

/// Domain entity representing a favorited breed
/// 
/// This entity extends the basic Breed concept by adding
/// favorite-specific metadata like when it was favorited.
class FavoriteBreed extends Equatable {
  /// The breed that was favorited
  final Breed breed;
  
  /// When this breed was added to favorites
  final DateTime favoritedAt;
  
  const FavoriteBreed({
    required this.breed,
    required this.favoritedAt,
  });
  
  /// Returns the breed ID for storage purposes
  String get breedId => breed.id;
  
  @override
  List<Object?> get props => [breed, favoritedAt];
  
  @override
  String toString() => 'FavoriteBreed(breed: ${breed.name}, favoritedAt: $favoritedAt)';
}
