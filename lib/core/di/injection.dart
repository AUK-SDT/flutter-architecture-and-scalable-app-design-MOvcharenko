import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dog_app_clean/features/breeds/data/datasources/breed_remote_datasource.dart';
import 'package:dog_app_clean/features/breeds/data/datasources/breed_remote_datasource_impl.dart';
import 'package:dog_app_clean/features/breeds/data/repositories/breed_repository_impl.dart';
import 'package:dog_app_clean/features/breeds/domain/repositories/breed_repository.dart';
import 'package:dog_app_clean/features/breeds/domain/usecases/get_all_breeds.dart';
import 'package:dog_app_clean/features/breeds/domain/usecases/get_breed_images.dart';
import 'package:dog_app_clean/features/breeds/presentation/bloc/breed_bloc.dart';
import 'package:dog_app_clean/features/breeds/presentation/bloc/image_bloc.dart';

import 'package:dog_app_clean/features/favorites/data/datasources/favorite_local_datasource.dart';
import 'package:dog_app_clean/features/favorites/data/datasources/favorite_local_datasource_impl.dart';
import 'package:dog_app_clean/features/favorites/data/repositories/favorite_repository_impl.dart';
import 'package:dog_app_clean/features/favorites/domain/repositories/favorite_repository.dart';
import 'package:dog_app_clean/features/favorites/domain/usecases/check_is_favorite.dart';
import 'package:dog_app_clean/features/favorites/domain/usecases/get_favorites.dart';
import 'package:dog_app_clean/features/favorites/domain/usecases/toggle_favorite.dart';
import 'package:dog_app_clean/features/favorites/presentation/bloc/favorite_bloc.dart';

/// Service locator for dependency injection
/// 
/// Uses GetIt to provide dependencies throughout the app.
/// This setup follows the Dependency Inversion Principle:
/// - High-level modules (use cases, BLoCs) depend on abstractions (repositories)
/// - Low-level modules (data sources, repositories) implement those abstractions
final sl = GetIt.instance;

/// Initializes all dependencies
/// 
/// Call this once at app startup before runApp().
Future<void> initializeDependencies() async {
  //! External Dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => http.Client());

  //! ========== BREEDS FEATURE ==========
  
  // Data Sources
  sl.registerLazySingleton<BreedRemoteDataSource>(
    () => BreedRemoteDataSourceImpl(client: sl()),
  );

  // Repositories
  sl.registerLazySingleton<BreedRepository>(
    () => BreedRepositoryImpl(remoteDataSource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetAllBreeds(sl()));
  sl.registerLazySingleton(() => GetBreedImages(sl()));

  // BLoC
  sl.registerFactory(() => BreedBloc(getAllBreeds: sl()));
  sl.registerFactory(() => ImageBloc(getBreedImages: sl()));

  //! ========== FAVORITES FEATURE ==========
  
  // Data Sources
  sl.registerLazySingleton<FavoriteLocalDataSource>(
    () => FavoriteLocalDataSourceImpl(sharedPreferences: sl()),
  );

  // Repositories
  sl.registerLazySingleton<FavoriteRepository>(
    () => FavoriteRepositoryImpl(localDataSource: sl()),
  );

  // Use Cases
  sl.registerLazySingleton(() => GetFavorites(sl()));
  sl.registerLazySingleton(() => ToggleFavorite(sl()));
  sl.registerLazySingleton(() => CheckIsFavorite(sl()));

  // BLoC
  sl.registerFactory(() => FavoriteBloc(
        getFavorites: sl(),
        toggleFavorite: sl(),
        checkIsFavorite: sl(),
      ));
}
