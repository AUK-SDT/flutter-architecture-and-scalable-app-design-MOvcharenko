import '../../../../core/usecases/usecase.dart';
import '../entities/breed.dart';
import '../repositories/breed_repository.dart';

/// Use case for fetching all dog breeds
/// 
/// This use case encapsulates the business logic for retrieving
/// all available dog breeds. It coordinates with the repository
/// to fetch data and can add additional business rules if needed.
class GetAllBreeds extends UseCase<List<Breed>, NoParams> {
  final BreedRepository repository;
  
  GetAllBreeds(this.repository);
  
  @override
  Future<List<Breed>> call(NoParams params) async {
    // Fetch breeds from repository
    final breeds = await repository.getAllBreeds();
    
    // Additional business logic can be added here, such as:
    // - Sorting breeds alphabetically
    // - Filtering out certain breeds
    // - Adding computed properties
    
    // Sort breeds alphabetically by name
    breeds.sort((a, b) => a.name.compareTo(b.name));
    
    return breeds;
  }
}
