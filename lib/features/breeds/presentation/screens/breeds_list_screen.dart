import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/breed_bloc.dart';
import '../bloc/breed_event.dart';
import '../bloc/breed_state.dart';
import '../widgets/common_widgets.dart';
import '../widgets/breed_card.dart';
import 'breed_detail_screen.dart';

/// Main screen displaying list of dog breeds
/// 
/// Features:
/// - Search functionality
/// - Breed count display
/// - Navigation to detail screen
/// - Integration with BreedBloc for state management
class BreedsListScreen extends StatelessWidget {
  const BreedsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dog Breeds'),
        backgroundColor: Colors.brown[700],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          const _SearchBar(),
          Expanded(
            child: BlocBuilder<BreedBloc, BreedState>(
              builder: (context, state) {
                if (state is BreedLoading) {
                  return const LoadingWidget(message: 'Fetching dog breeds...');
                }

                if (state is BreedError) {
                  return ErrorDisplay(
                    errorMessage: state.message,
                    onRetry: () {
                      context.read<BreedBloc>().add(const RetryLoadBreeds());
                    },
                  );
                }

                if (state is BreedLoaded) {
                  return _BreedList(state: state);
                }

                return const EmptyState(
                  icon: Icons.pets,
                  message: 'No breeds available',
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Search bar widget
class _SearchBar extends StatefulWidget {
  const _SearchBar();

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.brown[700],
      child: TextField(
        controller: _controller,
        decoration: InputDecoration(
          hintText: 'Search breeds...',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _controller.clear();
              context.read<BreedBloc>().add(const SearchBreeds(''));
            },
          ),
        ),
        onChanged: (query) {
          context.read<BreedBloc>().add(SearchBreeds(query));
        },
      ),
    );
  }
}

/// Breed list widget
class _BreedList extends StatelessWidget {
  final BreedLoaded state;

  const _BreedList({required this.state});

  @override
  Widget build(BuildContext context) {
    final filteredBreeds = state.filteredBreeds;

    if (filteredBreeds.isEmpty && state.searchQuery.isNotEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        message: 'No breeds found for "${state.searchQuery}"',
      );
    }

    return Column(
      children: [
        // Breed count
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.pets, color: Colors.brown[700]),
              const SizedBox(width: 8),
              Text(
                '${filteredBreeds.length} breed${filteredBreeds.length != 1 ? 's' : ''} found',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown[700],
                ),
              ),
            ],
          ),
        ),
        
        // Breeds list
        Expanded(
          child: ListView.builder(
            itemCount: filteredBreeds.length,
            itemBuilder: (context, index) {
              final breed = filteredBreeds[index];
              return BreedCard(
                breed: breed,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BreedDetailScreen(breed: breed),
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
}
