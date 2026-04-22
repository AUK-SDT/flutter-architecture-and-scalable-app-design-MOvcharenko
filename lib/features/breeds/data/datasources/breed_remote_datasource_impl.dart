import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../models/breed_model.dart';
import 'breed_remote_datasource.dart';

/// Implementation of remote data source using http package
/// 
/// This class handles all HTTP communication with the Dog CEO API.
/// It's responsible for making network requests, parsing responses,
/// and converting JSON to data models.
class BreedRemoteDataSourceImpl implements BreedRemoteDataSource {
  final http.Client client;
  
  BreedRemoteDataSourceImpl({required this.client});
  
  @override
  Future<List<BreedModel>> getAllBreeds() async {
    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.breedsEndpoint}');
    
    try {
      final response = await client.get(url);
      
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        
        // Check API status
        if (json[ApiConstants.statusKey] != ApiConstants.successStatus) {
          throw const ServerFailure('API returned error status');
        }
        
        // Parse breeds from message field
        final breedsMap = json[ApiConstants.messageKey] as Map<String, dynamic>;
        
        return breedsMap.entries
            .map((entry) => BreedModel.fromMapEntry(entry))
            .toList();
      } else if (response.statusCode == 404) {
        throw const ServerFailure('Breeds not found');
      } else {
        throw ServerFailure('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw const NetworkFailure('No internet connection');
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }
  
  @override
  Future<List<String>> getBreedImages(String breedName, int limit) async {
    final endpoint = ApiConstants.breedImagesEndpoint(breedName);
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    
    try {
      final response = await client.get(url);
      
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        
        if (json[ApiConstants.statusKey] != ApiConstants.successStatus) {
          throw const ServerFailure('API returned error status');
        }
        
        final images = json[ApiConstants.messageKey] as List<dynamic>;
        
        // Take only the specified limit
        return images
            .take(limit)
            .map((img) => img.toString())
            .toList();
      } else if (response.statusCode == 404) {
        throw ServerFailure('Images not found for breed: $breedName');
      } else {
        throw ServerFailure('Server error: ${response.statusCode}');
      }
    } on http.ClientException {
      throw const NetworkFailure('No internet connection');
    } catch (e) {
      if (e is Failure) rethrow;
      throw ServerFailure('Unexpected error: ${e.toString()}');
    }
  }
}
