import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/di/injection.dart';
import 'features/breeds/presentation/bloc/breed_bloc.dart';
import 'features/breeds/presentation/bloc/breed_event.dart';
import 'features/breeds/presentation/screens/breeds_list_screen.dart';
import 'features/favorites/presentation/bloc/favorite_bloc.dart';
import 'features/favorites/presentation/bloc/favorite_event.dart';
import 'features/favorites/presentation/screens/favorites_screen.dart';

void main() async {
  // Ensure Flutter is initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize dependency injection
  await initializeDependencies();
  
  runApp(const DogApp());
}

/// Main application widget
/// 
/// Sets up:
/// - BLoC providers for state management
/// - App theme
/// - Bottom navigation between screens
class DogApp extends StatelessWidget {
  const DogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Breed BLoC - loads breeds on startup
        BlocProvider(
          create: (context) => sl<BreedBloc>()..add(const LoadBreeds()),
        ),
        // Favorite BLoC - loads favorites on startup
        BlocProvider(
          create: (context) => sl<FavoriteBloc>()..add(const LoadFavorites()),
        ),
      ],
      child: MaterialApp(
        title: 'Dog Breed Explorer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.brown,
            primary: Colors.brown,
          ),
          useMaterial3: true,
        ),
        home: const MainNavigation(),
      ),
    );
  }
}

/// Main navigation widget with bottom navigation bar
/// 
/// Allows switching between: Breeds, Favorites
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  // Screens to navigate between
  final List<Widget> _screens = const [
    BreedsListScreen(),
    FavoritesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        selectedItemColor: Colors.brown[700],
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.pets),
            label: 'Breeds',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
