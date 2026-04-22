# Dog Breed Explorer - Clean Architecture

A Flutter application demonstrating **Clean Architecture** with **layered architecture pattern**, featuring dog breed browsing and a favorites system.

## 📱 What This App Does

The Dog Breed Explorer allows users to:
- **Browse** 100+ dog breeds from the Dog CEO API
- **Search** breeds by name or sub-breed
- **View** beautiful images of each breed
- **Favorite** breeds to save them locally
- **Manage** a personalized list of favorite breeds

### New Features (vs. Previous Version)
✨ **Favorites System** - A complete new feature with:
- Add/remove breeds to favorites
- Persistent local storage
- Dedicated favorites screen
- Real-time favorite status indicators

## 🚀 How to Run

### Prerequisites
- Flutter SDK (3.0.0 or higher)
- No API key needed (Dog CEO API is free and open)

### Steps
```bash
# 1. Navigate to project directory
cd dog_app_clean

# 2. Install dependencies
flutter pub get

# 3. Run the app (Chrome recommended for testing)
flutter run -d chrome

# Or for mobile
flutter run
```

That's it! No configuration needed.

## 🌐 API Information

**API Used**: [Dog CEO API](https://dog.ceo/dog-api/)

**Endpoints**:
- `GET /breeds/list/all` - Fetch all breeds
- `GET /breed/{breed}/images` - Fetch breed images

**Why Dog CEO API?**
- ✅ Completely free
- ✅ No API key required
- ✅ No rate limits
- ✅ CORS-enabled (works in browsers)
- ✅ High-quality dog images

## 🏗️ Project Structure (Clean Architecture)

```
lib/
├── main.dart                          # App entry point
│
├── core/                              # Shared across features
│   ├── constants/
│   │   └── api_constants.dart         # API endpoints, storage keys
│   ├── error/
│   │   └── failures.dart              # Failure types
│   ├── usecases/
│   │   └── usecase.dart               # Base use case interface
│   └── di/
│       └── injection.dart             # Dependency injection (GetIt)
│
└── features/                          # Feature modules
    │
    ├── breeds/                        # Breeds feature
    │   ├── data/                      # DATA LAYER
    │   │   ├── datasources/
    │   │   │   ├── breed_remote_datasource.dart         # Interface
    │   │   │   └── breed_remote_datasource_impl.dart    # HTTP implementation
    │   │   ├── models/
    │   │   │   └── breed_model.dart                     # DTO (JSON ↔ Entity)
    │   │   └── repositories/
    │   │       └── breed_repository_impl.dart           # Repository implementation
    │   │
    │   ├── domain/                    # DOMAIN LAYER (Business Logic)
    │   │   ├── entities/
    │   │   │   └── breed.dart                           # Business object
    │   │   ├── repositories/
    │   │   │   └── breed_repository.dart                # Repository interface
    │   │   └── usecases/
    │   │       ├── get_all_breeds.dart                  # Use case: Fetch breeds
    │   │       └── get_breed_images.dart                # Use case: Fetch images
    │   │
    │   └── presentation/              # PRESENTATION LAYER (UI)
    │       ├── bloc/
    │       │   ├── breed_event.dart
    │       │   ├── breed_state.dart
    │       │   ├── breed_bloc.dart
    │       │   └── image_bloc.dart
    │       ├── screens/
    │       │   ├── breeds_list_screen.dart              # Main breed list
    │       │   └── breed_detail_screen.dart             # Breed details + images
    │       └── widgets/
    │           ├── common_widgets.dart                  # Loading, error, empty states
    │           └── breed_card.dart                      # Reusable breed card
    │
    └── favorites/                     # NEW FEATURE - Favorites
        ├── data/                      # DATA LAYER
        │   ├── datasources/
        │   │   ├── favorite_local_datasource.dart       # Interface
        │   │   └── favorite_local_datasource_impl.dart  # SharedPreferences implementation
        │   ├── models/
        │   │   └── favorite_breed_model.dart            # DTO for local storage
        │   └── repositories/
        │       └── favorite_repository_impl.dart        # Repository implementation
        │
        ├── domain/                    # DOMAIN LAYER (Business Logic)
        │   ├── entities/
        │   │   └── favorite_breed.dart                  # Business object
        │   ├── repositories/
        │   │   └── favorite_repository.dart             # Repository interface
        │   └── usecases/
        │       ├── get_favorites.dart                   # Use case: Get all favorites
        │       ├── toggle_favorite.dart                 # Use case: Add/remove favorite
        │       └── check_is_favorite.dart               # Use case: Check if favorited
        │
        └── presentation/              # PRESENTATION LAYER (UI)
            ├── bloc/
            │   ├── favorite_event.dart
            │   ├── favorite_state.dart
            │   └── favorite_bloc.dart
            └── screens/
                └── favorites_screen.dart                # Favorites list screen
```

## 📐 Architecture Explanation

### Layer Responsibilities

#### 1. **Presentation Layer** (UI)
**Location**: `features/*/presentation/`

**Responsibilities**:
- Display UI
- Handle user interactions
- Dispatch events to BLoC
- React to state changes

**Example**:
```dart
// UI dispatches event
context.read<BreedBloc>().add(LoadBreeds());

// UI reacts to state
BlocBuilder<BreedBloc, BreedState>(
  builder: (context, state) {
    if (state is BreedLoading) return LoadingWidget();
    if (state is BreedLoaded) return BreedList(state.breeds);
    return ErrorWidget();
  },
)
```

#### 2. **Domain Layer** (Business Logic)
**Location**: `features/*/domain/`

**Responsibilities**:
- Define business entities
- Define repository interfaces
- Implement use cases (business operations)
- **NO dependencies** on Flutter or external libraries

**Key Concepts**:
- **Entities**: Pure business objects (e.g., `Breed`, `FavoriteBreed`)
- **Repositories**: Interfaces (contracts) for data operations
- **Use Cases**: Single business operations (e.g., `GetAllBreeds`, `ToggleFavorite`)

**Example**:
```dart
// Use case with business logic
class GetAllBreeds extends UseCase<List<Breed>, NoParams> {
  @override
  Future<List<Breed>> call(NoParams params) async {
    final breeds = await repository.getAllBreeds();
    breeds.sort((a, b) => a.name.compareTo(b.name)); // Business rule
    return breeds;
  }
}
```

#### 3. **Data Layer** (Data Access)
**Location**: `features/*/data/`

**Responsibilities**:
- Implement repository interfaces
- Handle API calls / local storage
- Convert between DTOs and entities
- Manage data sources

**Key Concepts**:
- **Data Sources**: Abstract data access (remote API, local DB)
- **Models**: DTOs for JSON serialization
- **Repository Implementation**: Implements domain repository interface

**Example**:
```dart
// Repository implementation
class BreedRepositoryImpl implements BreedRepository {
  @override
  Future<List<Breed>> getAllBreeds() async {
    final models = await remoteDataSource.getAllBreeds();
    return models.map((m) => m.toEntity()).toList(); // DTO → Entity
  }
}
```

### Dependency Flow

```
Presentation → Domain ← Data
     ↓           ↑        ↑
   BLoC    Use Cases   Repository
              ↑            ↑
          Interface    Data Sources
```

**Key Principle**: Dependencies point inward
- Presentation depends on Domain
- Data depends on Domain
- Domain depends on nothing

## 💼 Business Logic Location

### Main Business Logic (Domain Layer)

1. **Get All Breeds** (`features/breeds/domain/usecases/get_all_breeds.dart`)
   - Fetches breeds from repository
   - Sorts breeds alphabetically
   - Returns sorted list

2. **Get Breed Images** (`features/breeds/domain/usecases/get_breed_images.dart`)
   - Validates breed name
   - Validates image limit
   - Fetches images from repository

3. **Toggle Favorite** (`features/favorites/domain/usecases/toggle_favorite.dart`)
   - Checks if breed is already favorited
   - Adds if not favorited
   - Removes if already favorited
   - Returns new state

4. **Get Favorites** (`features/favorites/domain/usecases/get_favorites.dart`)
   - Fetches all favorites
   - Sorts by most recent first
   - Returns sorted list

### State Management Logic (Presentation Layer)

**BLoCs** orchestrate between UI and domain:
- `BreedBloc` - Manages breed list and search
- `ImageBloc` - Manages breed images loading
- `FavoriteBloc` - Manages favorite operations

## 🔄 Data Flow Example

### Example: User Favorites a Breed

1. **User taps heart icon** (Presentation)
   ```dart
   context.read<FavoriteBloc>().add(ToggleFavoriteEvent(breed));
   ```

2. **BLoC receives event** (Presentation)
   ```dart
   void _onToggleFavorite(event, emit) async {
     await toggleFavorite(ToggleFavoriteParams(breed: event.breed));
   }
   ```

3. **Use case executes** (Domain)
   ```dart
   Future<FavoriteBreed?> call(params) async {
     final isFavorited = await repository.isFavorite(params.breed.id);
     if (isFavorited) {
       await repository.removeFavorite(params.breed.id);
     } else {
       return await repository.addFavorite(params.breed);
     }
   }
   ```

4. **Repository handles persistence** (Data)
   ```dart
   Future<FavoriteBreed> addFavorite(Breed breed) async {
     final favorites = await localDataSource.getFavorites();
     favorites.add(newFavorite);
     await localDataSource.saveFavorites(favorites);
   }
   ```

5. **Local storage saves** (Data)
   ```dart
   Future<void> saveFavorites(favorites) async {
     final json = FavoriteBreedModel.encodeList(favorites);
     await sharedPreferences.setString(key, json);
   }
   ```

6. **BLoC emits new state** (Presentation)
   ```dart
   emit(FavoriteActionComplete(favorites: updatedFavorites));
   ```

7. **UI rebuilds** (Presentation)
   ```dart
   // Heart icon changes color
   // Snackbar shows confirmation
   ```

## 🧪 Testing Strategy

### Unit Tests
- **Domain Layer**: Test use cases in isolation
- **Data Layer**: Test repositories with mocked data sources
- **Presentation Layer**: Test BLoCs with mocked use cases

### Integration Tests
- Test complete feature flows
- Test data persistence
- Test navigation

### Widget Tests
- Test individual screens
- Test widget interactions
- Test BLoC state changes

## 🎯 Design Patterns Used

1. **Clean Architecture** - Layered separation of concerns
2. **Repository Pattern** - Abstract data access
3. **BLoC Pattern** - State management
4. **Dependency Injection** - Loose coupling (GetIt)
5. **Use Case Pattern** - Single responsibility operations
6. **DTO Pattern** - Data transfer objects
7. **Factory Pattern** - Model creation from JSON

## 🔧 Dependencies

```yaml
dependencies:
  flutter_bloc: ^8.1.3      # State management
  equatable: ^2.0.5         # Value equality
  http: ^1.1.0              # HTTP client
  shared_preferences: ^2.2.2 # Local storage
  get_it: ^7.6.4            # Dependency injection
```

### Why These Dependencies?

- **flutter_bloc**: Industry standard for state management
- **equatable**: Simplifies state comparison
- **http**: Official Dart HTTP client
- **shared_preferences**: Simple local storage
- **get_it**: Service locator for dependency injection

## 📊 Key Improvements Over Previous Version

| Aspect | Before (BLoC) | After (Clean Architecture) |
|--------|--------------|---------------------------|
| **Structure** | Feature-based | Layered + Feature-based |
| **Business Logic** | In BLoC | Separate use cases |
| **Data Access** | Direct in BLoC | Repository pattern |
| **Testing** | Hard to test BLoC | Easy to test each layer |
| **Dependencies** | Tightly coupled | Loosely coupled (DI) |
| **Scalability** | Limited | Highly scalable |
| **New Features** | None | Favorites system |

## 🚀 Adding New Features

To add a new feature following this architecture:

1. **Create feature folder** under `lib/features/`
2. **Domain layer**: Define entities, repository interface, use cases
3. **Data layer**: Implement repository, create data sources and models
4. **Presentation layer**: Create BLoC, screens, and widgets
5. **Register in DI**: Add dependencies in `injection.dart`

Example: Adding a "Breed Comparison" feature would follow the same structure.

## 📝 Code Documentation

- All classes have doc comments explaining their purpose
- Complex logic has inline comments
- Repository interfaces document contracts
- Use cases document business rules

## 🐛 Error Handling

- **Domain layer**: Throws exceptions with business-friendly messages
- **BLoC layer**: Catches exceptions and emits error states
- **UI layer**: Displays user-friendly error messages with retry

## 🎨 UI/UX Features

- **Loading states**: Spinner with helpful message
- **Error states**: Clear error message with retry button
- **Empty states**: Friendly message when no data
- **Search**: Real-time filtering
- **Favorites**: Persistent across app restarts
- **Navigation**: Bottom navigation between screens

## 🔐 Data Persistence

Favorites are stored using SharedPreferences:
- **Format**: JSON string
- **Location**: Device local storage
- **Persistence**: Survives app restarts
- **Privacy**: Only stored locally (not synced)

## 🌟 Best Practices Demonstrated

1. ✅ **Separation of Concerns** - Each layer has clear responsibility
2. ✅ **Dependency Inversion** - High-level modules don't depend on low-level
3. ✅ **Single Responsibility** - Each class does one thing
4. ✅ **Open/Closed Principle** - Open for extension, closed for modification
5. ✅ **Testability** - Each layer can be tested independently
6. ✅ **Maintainability** - Easy to modify and extend
7. ✅ **Documentation** - Well-documented code
8. ✅ **Error Handling** - Comprehensive error management

## 📚 Learning Resources

- [Clean Architecture by Robert C. Martin](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [Flutter BLoC Documentation](https://bloclibrary.dev/)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)

## 🤝 Contributing

This is an educational project demonstrating clean architecture principles in Flutter.

## 📄 License

Educational project - free to use and modify.

---

**Built with ❤️ using Flutter and Clean Architecture principles**
