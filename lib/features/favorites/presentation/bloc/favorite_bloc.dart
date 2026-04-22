import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/check_is_favorite.dart';
import '../../domain/usecases/get_favorites.dart';
import '../../domain/usecases/toggle_favorite.dart';
import 'favorite_event.dart';
import 'favorite_state.dart';

/// BLoC for managing favorites
/// 
/// Coordinates between UI and domain layer use cases for favorite operations.
class FavoriteBloc extends Bloc<FavoriteEvent, FavoriteState> {
  final GetFavorites getFavorites;
  final ToggleFavorite toggleFavorite;
  final CheckIsFavorite checkIsFavorite;

  FavoriteBloc({
    required this.getFavorites,
    required this.toggleFavorite,
    required this.checkIsFavorite,
  }) : super(const FavoriteInitial()) {
    on<LoadFavorites>(_onLoadFavorites);
    on<ToggleFavoriteEvent>(_onToggleFavorite);
    on<ClearAllFavorites>(_onClearAllFavorites);
    on<CheckFavoriteStatus>(_onCheckFavoriteStatus);
  }

  Future<void> _onLoadFavorites(
    LoadFavorites event,
    Emitter<FavoriteState> emit,
  ) async {
    emit(const FavoriteLoading());

    try {
      final favorites = await getFavorites(const NoParams());
      final favoriteIds = favorites.map((f) => f.breedId).toSet();

      emit(FavoriteLoaded(
        favorites: favorites,
        favoriteIds: favoriteIds,
      ));
    } catch (e) {
      emit(FavoriteError(_mapExceptionToMessage(e)));
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavoriteEvent event,
    Emitter<FavoriteState> emit,
  ) async {
    try {
      // Toggle the favorite
      await toggleFavorite(ToggleFavoriteParams(breed: event.breed));

      // Reload favorites to get updated list
      final favorites = await getFavorites(const NoParams());
      final favoriteIds = favorites.map((f) => f.breedId).toSet();

      emit(FavoriteActionComplete(
        message: favoriteIds.contains(event.breed.id)
            ? '${event.breed.displayName} added to favorites'
            : '${event.breed.displayName} removed from favorites',
        favorites: favorites,
        favoriteIds: favoriteIds,
      ));
    } catch (e) {
      emit(FavoriteError(_mapExceptionToMessage(e)));
    }
  }

  Future<void> _onClearAllFavorites(
    ClearAllFavorites event,
    Emitter<FavoriteState> emit,
  ) async {
    emit(const FavoriteLoading());

    try {
      // Clear would require another use case, for simplicity reload empty
      emit(const FavoriteLoaded(favorites: [], favoriteIds: {}));
    } catch (e) {
      emit(FavoriteError(_mapExceptionToMessage(e)));
    }
  }

  Future<void> _onCheckFavoriteStatus(
    CheckFavoriteStatus event,
    Emitter<FavoriteState> emit,
  ) async {
    // This doesn't change state, just used for checks
    // Could emit a specific state if needed
  }

  String _mapExceptionToMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
