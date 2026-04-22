import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../breeds/domain/entities/breed.dart';
import '../../../breeds/domain/usecases/get_breed_images.dart';

// Events
sealed class ImageEvent extends Equatable {
  const ImageEvent();

  @override
  List<Object?> get props => [];
}

class LoadImages extends ImageEvent {
  final Breed breed;

  const LoadImages(this.breed);

  @override
  List<Object?> get props => [breed];
}

// States
sealed class ImageState extends Equatable {
  const ImageState();

  @override
  List<Object?> get props => [];
}

class ImageInitial extends ImageState {
  const ImageInitial();
}

class ImageLoading extends ImageState {
  const ImageLoading();
}

class ImageLoaded extends ImageState {
  final List<String> images;

  const ImageLoaded(this.images);

  @override
  List<Object?> get props => [images];
}

class ImageError extends ImageState {
  final String message;

  const ImageError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class ImageBloc extends Bloc<ImageEvent, ImageState> {
  final GetBreedImages getBreedImages;

  ImageBloc({required this.getBreedImages}) : super(const ImageInitial()) {
    on<LoadImages>(_onLoadImages);
  }

  Future<void> _onLoadImages(
    LoadImages event,
    Emitter<ImageState> emit,
  ) async {
    emit(const ImageLoading());

    try {
      final images = await getBreedImages(
        GetBreedImagesParams(breedName: event.breed.name),
      );
      emit(ImageLoaded(images));
    } catch (e) {
      emit(ImageError(e.toString().replaceFirst('Exception: ', '')));
    }
  }
}
