import '../../../../core/usecases/usecase.dart';
import '../entities/favorite_breed.dart';
import '../repositories/favorite_repository.dart';

/// Use case for retrieving all favorite breeds
/// 
/// Business logic: Returns favorites sorted by most recently added first.
class GetFavorites extends UseCase<List<FavoriteBreed>, NoParams> {
  final FavoriteRepository repository;
  
  GetFavorites(this.repository);
  
  @override
  Future<List<FavoriteBreed>> call(NoParams params) async {
    final favorites = await repository.getFavorites();
    
    // Business rule: Sort by most recent first
    favorites.sort((a, b) => b.favoritedAt.compareTo(a.favoritedAt));
    
    return favorites;
  }
}
