import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection.dart';
import '../../domain/entities/breed.dart';
import '../bloc/image_bloc.dart';
import '../widgets/common_widgets.dart';
import '../../../favorites/presentation/bloc/favorite_bloc.dart';
import '../../../favorites/presentation/bloc/favorite_event.dart';
import '../../../favorites/presentation/bloc/favorite_state.dart';

/// Detail screen for a specific breed
/// 
/// Shows:
/// - Breed information
/// - Sub-breeds
/// - Image gallery
/// - Favorite button
class BreedDetailScreen extends StatelessWidget {
  final Breed breed;

  const BreedDetailScreen({
    super.key,
    required this.breed,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ImageBloc>()..add(LoadImages(breed)),
      child: Scaffold(
        appBar: AppBar(
          title: Text(breed.displayName),
          backgroundColor: Colors.brown[700],
          foregroundColor: Colors.white,
          actions: [
            // Favorite button in app bar
            BlocBuilder<FavoriteBloc, FavoriteState>(
              builder: (context, state) {
                final isFavorite = switch (state) {
                  FavoriteLoaded(favorites: final favs) => favs.any((f) => f.breed.name == breed.id),
                  FavoriteActionComplete(favorites: final favs) => favs.any((f) => f.breed.name == breed.id),
                  _ => false,
                };
                
                return IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
                  onPressed: () {
                    context.read<FavoriteBloc>().add(ToggleFavoriteEvent(breed));
                  },
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            _BreedHeader(breed: breed),
            Expanded(
              child: BlocBuilder<ImageBloc, ImageState>(
                builder: (context, state) {
                  if (state is ImageLoading) {
                    return const LoadingWidget(message: 'Loading images...');
                  }

                  if (state is ImageError) {
                    return ErrorDisplay(
                      errorMessage: state.message,
                      onRetry: () {
                        context.read<ImageBloc>().add(LoadImages(breed));
                      },
                    );
                  }

                  if (state is ImageLoaded) {
                    return _ImageGallery(images: state.images);
                  }

                  return const EmptyState(
                    icon: Icons.image_not_supported,
                    message: 'No images available',
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Breed header with info
class _BreedHeader extends StatelessWidget {
  final Breed breed;

  const _BreedHeader({required this.breed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Colors.brown[50],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            breed.displayName,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            breed.subBreedInfo,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
            ),
          ),
          if (breed.hasSubBreeds) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: breed.subBreeds.map((sub) {
                return Chip(
                  label: Text(sub),
                  backgroundColor: Colors.brown[100],
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

/// Image gallery grid
class _ImageGallery extends StatelessWidget {
  final List<String> images;

  const _ImageGallery({required this.images});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        return GestureDetector(
          onTap: () => _showImageFullscreen(context, images[index]),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              images[index],
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey[200],
                  child: const Icon(Icons.error, size: 48),
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showImageFullscreen(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.network(imageUrl, fit: BoxFit.contain),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      ),
    );
  }
}
