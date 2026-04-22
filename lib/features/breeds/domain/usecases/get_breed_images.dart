import '../../../../core/usecases/usecase.dart';
import '../repositories/breed_repository.dart';

/// Parameters for getting breed images
class GetBreedImagesParams {
  final String breedName;
  final int limit;
  
  const GetBreedImagesParams({
    required this.breedName,
    this.limit = 12,
  });
}

/// Use case for fetching images of a specific breed
/// 
/// This use case handles the business logic for retrieving
/// images for a given breed with a configurable limit.
class GetBreedImages extends UseCase<List<String>, GetBreedImagesParams> {
  final BreedRepository repository;
  
  GetBreedImages(this.repository);
  
  @override
  Future<List<String>> call(GetBreedImagesParams params) async {
    // Validate parameters
    if (params.breedName.isEmpty) {
      throw ArgumentError('Breed name cannot be empty');
    }
    
    if (params.limit <= 0) {
      throw ArgumentError('Limit must be greater than 0');
    }
    
    // Fetch images from repository
    return await repository.getBreedImages(
      params.breedName,
      limit: params.limit,
    );
  }
}
