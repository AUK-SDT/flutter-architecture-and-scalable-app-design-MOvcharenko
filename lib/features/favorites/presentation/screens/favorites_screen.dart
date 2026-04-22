import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/favorite_bloc.dart';
import '../bloc/favorite_event.dart';
import '../bloc/favorite_state.dart';
import '../../../breeds/presentation/widgets/common_widgets.dart';
import '../../../breeds/presentation/widgets/breed_card.dart';
import '../../../breeds/presentation/screens/breed_detail_screen.dart';

/// NEW FEATURE - Favorites screen
/// 
/// Displays all breeds that have been marked as favorites.
/// Allows users to:
/// - View all favorite breeds
/// - Remove favorites by clicking the heart icon
/// - Navigate to breed details
/// - See when breeds were favorited
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
        backgroundColor: Colors.brown[700],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: BlocConsumer<FavoriteBloc, FavoriteState>(
        listener: (context, state) {
          // Show snackbar on successful actions
          if (state is FavoriteActionComplete) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is FavoriteLoading) {
            return const LoadingWidget(message: 'Loading favorites...');
          }

          if (state is FavoriteError) {
            return ErrorDisplay(
              errorMessage: state.message,
              onRetry: () {
                context.read<FavoriteBloc>().add(const LoadFavorites());
              },
            );
          }

          if (state is FavoriteLoaded || state is FavoriteActionComplete) {
            final favorites = state is FavoriteLoaded 
                ? state.favorites 
                : (state as FavoriteActionComplete).favorites;

            if (favorites.isEmpty) {
              return const EmptyState(
                icon: Icons.favorite_border,
                message: 'No favorites yet.\nTap the heart icon on any breed to add it here!',
              );
            }

            return Column(
              children: [
                // Favorites count
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.favorite, color: Colors.red),
                      const SizedBox(width: 8),
                      Text(
                        '${favorites.length} favorite${favorites.length != 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Favorites list
                Expanded(
                  child: ListView.builder(
                    itemCount: favorites.length,
                    itemBuilder: (context, index) {
                      final favorite = favorites[index];
                      return BreedCard(
                        breed: favorite.breed,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BreedDetailScreen(
                                breed: favorite.breed,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            );
          }

          return const EmptyState(
            icon: Icons.favorite_border,
            message: 'No favorites',
          );
        },
      ),
    );
  }
}
