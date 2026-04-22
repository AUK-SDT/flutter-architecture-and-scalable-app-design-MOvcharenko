import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_all_breeds.dart';
import 'breed_event.dart';
import 'breed_state.dart';

/// BLoC for managing breed list state
/// 
/// This BLoC is part of the presentation layer and coordinates
/// between UI events and domain layer use cases. It:
/// - Receives events from the UI
/// - Calls appropriate use cases
/// - Emits new states based on results
/// 
/// Note: All business logic is in the domain layer (use cases),
/// this BLoC only orchestrates the flow.
class BreedBloc extends Bloc<BreedEvent, BreedState> {
  final GetAllBreeds getAllBreeds;

  BreedBloc({
    required this.getAllBreeds,
  }) : super(const BreedInitial()) {
    // Register event handlers
    on<LoadBreeds>(_onLoadBreeds);
    on<SearchBreeds>(_onSearchBreeds);
    on<RetryLoadBreeds>(_onRetryLoadBreeds);
  }

  /// Handles LoadBreeds event
  /// 
  /// Calls the GetAllBreeds use case and emits appropriate states.
  Future<void> _onLoadBreeds(
    LoadBreeds event,
    Emitter<BreedState> emit,
  ) async {
    emit(const BreedLoading());

    try {
      // Call use case to fetch breeds
      final breeds = await getAllBreeds(const NoParams());

      emit(BreedLoaded(
        breeds: breeds,
        searchQuery: '',
      ));
    } catch (e) {
      emit(BreedError(_mapExceptionToMessage(e)));
    }
  }

  /// Handles SearchBreeds event
  /// 
  /// Updates the search query in the state. The actual filtering
  /// is done by the state's filteredBreeds getter.
  void _onSearchBreeds(
    SearchBreeds event,
    Emitter<BreedState> emit,
  ) {
    if (state is BreedLoaded) {
      final currentState = state as BreedLoaded;
      emit(currentState.copyWith(searchQuery: event.query));
    }
  }

  /// Handles RetryLoadBreeds event
  /// 
  /// Simply triggers a new LoadBreeds event.
  void _onRetryLoadBreeds(
    RetryLoadBreeds event,
    Emitter<BreedState> emit,
  ) {
    add(const LoadBreeds());
  }

  /// Maps exceptions to user-friendly error messages
  String _mapExceptionToMessage(Object error) {
    if (error is ArgumentError) {
      return error.message?.toString() ?? 'Invalid argument';
    }
    return error.toString().replaceFirst('Exception: ', '');
  }
}
