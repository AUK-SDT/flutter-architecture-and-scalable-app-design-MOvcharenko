import '../../../../core/usecases/usecase.dart';
import '../repositories/favorite_repository.dart';

/// Parameters for checking favorite status
class CheckFavoriteParams {
  final String breedId;
  
  const CheckFavoriteParams({required this.breedId});
}

/// Use case for checking if a breed is favorited
/// 
/// This is useful for updating UI elements like favorite buttons.
class CheckIsFavorite extends UseCase<bool, CheckFavoriteParams> {
  final FavoriteRepository repository;
  
  CheckIsFavorite(this.repository);
  
  @override
  Future<bool> call(CheckFavoriteParams params) async {
    return await repository.isFavorite(params.breedId);
  }
}
