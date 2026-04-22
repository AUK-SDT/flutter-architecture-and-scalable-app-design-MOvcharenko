# Architecture Documentation

## Overview

This project follows **Clean Architecture** principles with a **layered architecture** pattern, organized by features.

## Architecture Layers

### 1. Presentation Layer
**Purpose**: User interface and user interaction handling

**Components**:
- **BLoC (Business Logic Component)**: Manages UI state
- **Screens**: Full-page widgets
- **Widgets**: Reusable UI components
- **Events**: User actions
- **States**: UI states

**Responsibilities**:
- Display data to users
- Capture user input
- Dispatch events to BLoC
- React to state changes
- Navigation

**Dependencies**: Can depend on Domain layer (use cases)

**Example**:
```dart
// Presentation layer dispatches events and reacts to states
BlocBuilder<BreedBloc, BreedState>(
  builder: (context, state) {
    if (state is BreedLoading) return LoadingWidget();
    if (state is BreedLoaded) return BreedList(state.breeds);
    if (state is BreedError) return ErrorWidget(state.message);
  },
)
```

### 2. Domain Layer
**Purpose**: Business logic and business rules

**Components**:
- **Entities**: Core business objects (pure Dart classes)
- **Repository Interfaces**: Contracts for data operations
- **Use Cases**: Single business operations

**Responsibilities**:
- Define business entities
- Define business rules
- Define repository contracts
- Implement business operations

**Dependencies**: NO dependencies on other layers (pure Dart)

**Example**:
```dart
// Domain layer contains pure business logic
class GetAllBreeds extends UseCase<List<Breed>, NoParams> {
  @override
  Future<List<Breed>> call(NoParams params) async {
    final breeds = await repository.getAllBreeds();
    
    // Business rule: Sort alphabetically
    breeds.sort((a, b) => a.name.compareTo(b.name));
    
    return breeds;
  }
}
```

### 3. Data Layer
**Purpose**: Data access and persistence

**Components**:
- **Repository Implementations**: Implement domain repository interfaces
- **Data Sources**: Abstract data access (Remote/Local)
- **Models (DTOs)**: Data Transfer Objects for serialization

**Responsibilities**:
- Fetch data from APIs
- Store/retrieve data locally
- Convert between DTOs and Entities
- Handle network/storage errors

**Dependencies**: Depends on Domain layer (repository interfaces)

**Example**:
```dart
// Data layer implements repository and handles data access
class BreedRepositoryImpl implements BreedRepository {
  final BreedRemoteDataSource remoteDataSource;
  
  @override
  Future<List<Breed>> getAllBreeds() async {
    // Fetch DTOs from API
    final models = await remoteDataSource.getAllBreeds();
    
    // Convert DTOs to Entities
    return models.map((model) => model.toEntity()).toList();
  }
}
```

## Dependency Rule

**Dependencies point inward** (toward domain layer):
```
Presentation → Domain ← Data
```

- Presentation layer depends on Domain layer
- Data layer depends on Domain layer
- Domain layer has NO dependencies

This ensures:
- Domain layer is framework-agnostic
- Business logic is independent of UI
- Business logic is independent of data sources
- Easy to test each layer in isolation

## Data Flow

### Request Flow (User Action → Data)
```
1. User Action (Tap button)
   ↓
2. Presentation Layer (UI)
   Dispatches event to BLoC
   ↓
3. BLoC (Presentation)
   Calls use case
   ↓
4. Use Case (Domain)
   Calls repository
   ↓
5. Repository (Data)
   Calls data source
   ↓
6. Data Source (Data)
   Makes API call / reads local storage
```

### Response Flow (Data → User)
```
6. Data Source
   Returns DTO
   ↓
5. Repository
   Converts DTO → Entity
   ↓
4. Use Case
   Applies business rules
   ↓
3. BLoC
   Emits new state
   ↓
2. Presentation
   UI rebuilds
   ↓
1. User sees result
```

## Feature Organization

Each feature follows the same structure:

```
features/
└── feature_name/
    ├── data/
    │   ├── datasources/
    │   ├── models/
    │   └── repositories/
    ├── domain/
    │   ├── entities/
    │   ├── repositories/
    │   └── usecases/
    └── presentation/
        ├── bloc/
        ├── screens/
        └── widgets/
```

### Example: Breeds Feature

```
breeds/
├── data/
│   ├── datasources/
│   │   ├── breed_remote_datasource.dart          # Interface
│   │   └── breed_remote_datasource_impl.dart     # HTTP implementation
│   ├── models/
│   │   └── breed_model.dart                      # DTO
│   └── repositories/
│       └── breed_repository_impl.dart            # Implementation
├── domain/
│   ├── entities/
│   │   └── breed.dart                            # Entity
│   ├── repositories/
│   │   └── breed_repository.dart                 # Interface
│   └── usecases/
│       ├── get_all_breeds.dart                   # Use case
│       └── get_breed_images.dart                 # Use case
└── presentation/
    ├── bloc/
    │   ├── breed_event.dart
    │   ├── breed_state.dart
    │   └── breed_bloc.dart
    ├── screens/
    │   ├── breeds_list_screen.dart
    │   └── breed_detail_screen.dart
    └── widgets/
        ├── breed_card.dart
        └── common_widgets.dart
```

## Core Module

Shared code across features:

```
core/
├── constants/        # App-wide constants
├── error/           # Error types
├── usecases/        # Base use case interface
└── di/              # Dependency injection
```

## Dependency Injection

Uses **GetIt** for service location:

```dart
// Register dependencies
sl.registerLazySingleton<BreedRepository>(
  () => BreedRepositoryImpl(remoteDataSource: sl()),
);

sl.registerLazySingleton(() => GetAllBreeds(sl()));

sl.registerFactory(() => BreedBloc(getAllBreeds: sl()));

// Use in code
final bloc = sl<BreedBloc>();
```

## State Management

Uses **BLoC pattern**:

### Event → BLoC → State

1. UI dispatches event:
```dart
context.read<BreedBloc>().add(LoadBreeds());
```

2. BLoC handles event:
```dart
on<LoadBreeds>((event, emit) async {
  emit(BreedLoading());
  final breeds = await getAllBreeds(NoParams());
  emit(BreedLoaded(breeds: breeds));
});
```

3. UI reacts to state:
```dart
BlocBuilder<BreedBloc, BreedState>(
  builder: (context, state) => /* build UI based on state */,
)
```

## Testing Strategy

### Unit Tests

**Domain Layer**:
```dart
// Test use cases with mocked repositories
test('GetAllBreeds returns sorted breeds', () async {
  when(mockRepository.getAllBreeds()).thenAnswer((_) async => unsortedBreeds);
  
  final result = await getAllBreeds(NoParams());
  
  expect(result, sortedBreeds);
});
```

**Data Layer**:
```dart
// Test repositories with mocked data sources
test('BreedRepository converts models to entities', () async {
  when(mockDataSource.getAllBreeds()).thenAnswer((_) async => models);
  
  final result = await repository.getAllBreeds();
  
  expect(result, isA<List<Breed>>());
});
```

**Presentation Layer**:
```dart
// Test BLoCs with mocked use cases
blocTest<BreedBloc, BreedState>(
  'emits [Loading, Loaded] when LoadBreeds succeeds',
  build: () => BreedBloc(getAllBreeds: mockGetAllBreeds),
  act: (bloc) => bloc.add(LoadBreeds()),
  expect: () => [BreedLoading(), BreedLoaded(breeds: breeds)],
);
```

### Integration Tests
- Test complete features end-to-end
- Test data persistence
- Test navigation flows

### Widget Tests
- Test screen rendering
- Test user interactions
- Test BLoC integration

## Error Handling

### Error Flow

1. **Data Layer** throws specific exceptions:
```dart
throw ServerFailure('Failed to fetch breeds');
```

2. **BLoC** catches and emits error state:
```dart
try {
  final breeds = await getAllBreeds(NoParams());
  emit(BreedLoaded(breeds: breeds));
} catch (e) {
  emit(BreedError(e.toString()));
}
```

3. **UI** displays error:
```dart
if (state is BreedError) {
  return ErrorWidget(
    message: state.message,
    onRetry: () => context.read<BreedBloc>().add(LoadBreeds()),
  );
}
```

## Benefits of This Architecture

### 1. Testability
Each layer can be tested independently with mocked dependencies.

### 2. Maintainability
Clear separation makes code easier to understand and modify.

### 3. Scalability
Easy to add new features following the same pattern.

### 4. Flexibility
Can swap implementations (e.g., change from REST API to GraphQL) without affecting other layers.

### 5. Reusability
Use cases and entities can be reused across different UI implementations.

### 6. Team Collaboration
Different team members can work on different layers without conflicts.

## Design Patterns Used

1. **Repository Pattern** - Abstract data access
2. **Use Case Pattern** - Single responsibility operations
3. **BLoC Pattern** - Predictable state management
4. **Dependency Injection** - Loose coupling
5. **DTO Pattern** - Data transfer objects
6. **Factory Pattern** - Object creation
7. **Observer Pattern** - State observation (BLoC)

## SOLID Principles

### Single Responsibility Principle
Each class has one reason to change:
- Use cases do one thing
- Data sources handle one type of data access
- BLoCs manage one feature's state

### Open/Closed Principle
Open for extension, closed for modification:
- New features follow existing structure
- Interfaces allow new implementations

### Liskov Substitution Principle
Implementations can replace interfaces:
- Any `BreedRepository` implementation works
- Mock repositories for testing

### Interface Segregation Principle
Clients depend on specific interfaces:
- Separate data sources for remote/local
- Specific use cases for specific operations

### Dependency Inversion Principle
Depend on abstractions, not concretions:
- BLoCs depend on use case interfaces
- Use cases depend on repository interfaces
- Repositories implement interfaces

## Best Practices Followed

1. ✅ Pure domain layer (no Flutter dependencies)
2. ✅ Immutable entities (final fields)
3. ✅ Explicit error handling
4. ✅ Comprehensive documentation
5. ✅ Consistent naming conventions
6. ✅ Single responsibility classes
7. ✅ Dependency injection
8. ✅ Interface-based programming

## Adding New Features

Follow these steps:

1. **Create feature folder** structure
2. **Domain first**: Define entities, repository interface, use cases
3. **Data second**: Implement repository, create data sources, models
4. **Presentation last**: Create BLoC, screens, widgets
5. **Wire up**: Register in dependency injection
6. **Test**: Write tests for each layer

## Conclusion

This architecture provides:
- Clear separation of concerns
- High testability
- Easy maintenance
- Good scalability
- Framework independence in business logic
- Professional, production-ready structure

It demonstrates best practices for building robust, maintainable Flutter applications.
