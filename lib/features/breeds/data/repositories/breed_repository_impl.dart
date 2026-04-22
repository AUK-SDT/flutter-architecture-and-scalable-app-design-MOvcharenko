import '../../domain/entities/breed.dart';
import '../../domain/repositories/breed_repository.dart';
import '../datasources/breed_remote_datasource.dart';

/// Implementation of BreedRepository
/// 
/// This class implements the repository interface defined in the domain layer.
/// It coordinates between data sources (remote API, local cache, etc.) and
/// converts data models to domain entities.
/// 
/// In a more complex app, this would also handle:
/// - Caching strategies
/// - Network connectivity checks
/// - Data synchronization
class BreedRepositoryImpl implements BreedRepository {
  final BreedRemoteDataSource remoteDataSource;
  
  BreedRepositoryImpl({
    required this.remoteDataSource,
  });
  
  @override
  Future<List<Breed>> getAllBreeds() async {
    // Fetch data from remote source
    final breedModels = await remoteDataSource.getAllBreeds();
    
    // Convert models to entities
    return breedModels.map((model) => model.toEntity()).toList();
  }
  
  @override
  Future<List<String>> getBreedImages(String breedName, {int limit = 12}) async {
    // Fetch images from remote source
    return await remoteDataSource.getBreedImages(breedName, limit);
  }
}
