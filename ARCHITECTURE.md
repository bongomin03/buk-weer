# Buk Weer Architecture Documentation

## 🏛️ Architecture Overview

Buk Weer follows **Clean Architecture** principles, ensuring separation of concerns, testability, and maintainability.

## 📐 Architecture Layers

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                        │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Screens    │  │    Widgets   │  │     BLoC     │      │
│  │              │  │              │  │              │      │
│  │  - Home      │  │  - SongCard  │  │  - HymnBloc  │      │
│  │  - Favorites │  │  - Custom UI │  │  - Events    │      │
│  │  - Settings  │  │  - Layouts   │  │  - States    │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                          ↕
┌─────────────────────────────────────────────────────────────┐
│                      Domain Layer                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │   Entities   │  │ Repositories │  │  Use Cases   │      │
│  │              │  │  (Abstract)  │  │  (Optional)  │      │
│  │  - Hymn      │  │  - Interface │  │              │      │
│  │              │  │              │  │              │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                          ↕
┌─────────────────────────────────────────────────────────────┐
│                       Data Layer                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │    Models    │  │ Repositories │  │ Data Sources │      │
│  │              │  │ (Implement)  │  │              │      │
│  │  - HymnModel │  │  - HymnRepo  │  │  - Firebase  │      │
│  │              │  │    Impl      │  │  - Local DB  │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
└─────────────────────────────────────────────────────────────┘
                          ↕
┌─────────────────────────────────────────────────────────────┐
│                   External Services                          │
│              Firebase • Storage • APIs                       │
└─────────────────────────────────────────────────────────────┘
```

## 🔄 Data Flow

```
User Interaction
      ↓
   Screen
      ↓
  BLoC Event ──→ BLoC (Business Logic)
                    ↓
                Repository (Domain Interface)
                    ↓
                Repository Implementation
                    ↓
                Data Source
                    ↓
                Firebase/Local DB
                    ↓
                Data Model
                    ↓
                Entity
                    ↓
                BLoC State
                    ↓
                  Screen
                    ↓
                UI Update
```

## 📦 Layer Responsibilities

### 1. Presentation Layer

**Purpose**: Handle UI logic and user interactions

**Components**:

- **Screens**: Full-page views
  - `HomeScreen`: Main hymn list
  - `FavoritesScreen`: User's favorite hymns
  - `SettingsScreen`: App configuration
  - `HymnDetailScreen`: Individual hymn view
  - `MainNavigationScreen`: Bottom navigation controller

- **Widgets**: Reusable UI components
  - `SongCard`: Displays hymn information
  - Custom buttons, inputs, etc.

- **BLoC (State Management)**:
  - `HymnBloc`: Manages hymn-related state
  - Events: User actions (fetch, search, toggle favorite)
  - States: UI states (loading, loaded, error)

**Key Principles**:
- No business logic
- No direct data access
- Only UI concerns
- Depends on Domain layer

### 2. Domain Layer

**Purpose**: Core business logic and rules

**Components**:

- **Entities**: Pure business objects
  ```dart
  class Hymn extends Equatable {
    final String id;
    final int number;
    final String title;
    final String author;
    final String category;
    final List<String> lyrics;
    final bool isFavorite;
    // ...
  }
  ```

- **Repository Interfaces**: Abstract contracts
  ```dart
  abstract class HymnRepository {
    Future<List<Hymn>> getAllHymns();
    Future<List<Hymn>> getFavoriteHymns();
    Future<void> toggleFavorite(String hymnId, bool isFavorite);
    // ...
  }
  ```

- **Use Cases** (Optional): Single-purpose operations
  - Could be implemented for complex business rules
  - Currently embedded in BLoC for simplicity

**Key Principles**:
- Framework-independent
- Pure Dart code
- No external dependencies
- Defines contracts

### 3. Data Layer

**Purpose**: Implement data operations and transformations

**Components**:

- **Models**: Data transfer objects with serialization
  ```dart
  class HymnModel extends Hymn {
    // Firestore serialization
    factory HymnModel.fromFirestore(DocumentSnapshot doc);
    Map<String, dynamic> toFirestore();
    
    // JSON serialization
    factory HymnModel.fromJson(Map<String, dynamic> json);
    Map<String, dynamic> toJson();
  }
  ```

- **Repository Implementations**: Concrete implementations
  ```dart
  class HymnRepositoryImpl implements HymnRepository {
    final FirebaseHymnDataSource _dataSource;
    
    @override
    Future<List<Hymn>> getAllHymns() async {
      return await _dataSource.getAllHymns();
    }
    // ...
  }
  ```

- **Data Sources**: External data access
  ```dart
  class FirebaseHymnDataSource {
    final FirebaseFirestore _firestore;
    final FirebaseAuth _auth;
    
    Future<List<HymnModel>> getAllHymns() async {
      // Firestore queries
    }
  }
  ```

**Key Principles**:
- Implements Domain interfaces
- Handles data transformation
- Manages external services
- Caching and persistence

## 🎯 BLoC Pattern Implementation

### Event-Driven Architecture

```
User Action → Event → BLoC → Repository → Data Source
                ↓
            New State → UI Updates
```

### Event Examples

```dart
// Fetch all hymns
context.read<HymnBloc>().add(const FetchHymns());

// Search hymns
context.read<HymnBloc>().add(SearchHymns('Amazing Grace'));

// Toggle favorite
context.read<HymnBloc>().add(
  ToggleFavorite(hymnId: '123', isFavorite: true)
);
```

### State Management

```dart
BlocBuilder<HymnBloc, HymnState>(
  builder: (context, state) {
    if (state is HymnLoading) {
      return CircularProgressIndicator();
    }
    
    if (state is HymnLoaded) {
      return ListView.builder(
        itemCount: state.hymns.length,
        itemBuilder: (context, index) {
          return SongCard(hymn: state.hymns[index]);
        },
      );
    }
    
    if (state is HymnError) {
      return ErrorWidget(message: state.message);
    }
    
    return SizedBox.shrink();
  },
)
```

## 🔌 Dependency Injection

### Manual DI Implementation

```dart
class DependencyInjection {
  static HymnRepository get hymnRepository {
    _hymnRepository ??= HymnRepositoryImpl(
      FirebaseHymnDataSource(
        firestore: FirebaseFirestore.instance,
        auth: FirebaseAuth.instance,
      ),
    );
    return _hymnRepository!;
  }
  
  static HymnBloc createHymnBloc() {
    return HymnBloc(hymnRepository);
  }
}
```

### Usage in App

```dart
void main() {
  runApp(
    BlocProvider(
      create: (context) => DependencyInjection.createHymnBloc(),
      child: BukWeerApp(),
    ),
  );
}
```

## 🎨 Theme Architecture

### Centralized Theme Management

```dart
class AppTheme {
  // Colors
  static const Color backgroundDeep = Color(0xFF0B121E);
  static const Color primaryBlue = Color(0xFF007AFF);
  
  // Glow Effects
  static List<BoxShadow> get blueGlow => [ /* ... */ ];
  
  // Theme Data
  static ThemeData get darkTheme => ThemeData(
    colorScheme: ColorScheme.dark(/* ... */),
    textTheme: TextTheme(/* ... */),
    // ...
  );
}
```

### Responsive Design

```dart
ScreenUtilInit(
  designSize: const Size(375, 812), // Base size
  builder: (context, child) {
    return MaterialApp(/* ... */);
  },
);

// Usage
Container(
  width: 100.w,   // Responsive width
  height: 50.h,   // Responsive height
  padding: EdgeInsets.all(16.w),
  child: Text(
    'Hello',
    style: TextStyle(fontSize: 14.sp), // Responsive text
  ),
)
```

## 🔐 Security Architecture

### Firestore Security Rules

```javascript
// Read: Public
// Write: Authenticated users only for their data
match /users/{userId}/favorites/{hymnId} {
  allow read, write: if request.auth.uid == userId;
}
```

### Authentication Flow

```
User → Firebase Auth → Token → Firestore Rules → Data Access
```

## 🧪 Testing Strategy

### Unit Tests

```dart
// Domain layer entities
test('Hymn copyWith creates new instance', () {
  final hymn = Hymn(/* ... */);
  final updated = hymn.copyWith(isFavorite: true);
  expect(updated.isFavorite, true);
});

// Repository
test('Repository fetches hymns', () async {
  final repository = MockHymnRepository();
  final hymns = await repository.getAllHymns();
  expect(hymns, isNotEmpty);
});
```

### Widget Tests

```dart
testWidgets('SongCard displays hymn info', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: SongCard(
        hymn: testHymn,
        onTap: () {},
        onFavoriteTap: () {},
      ),
    ),
  );
  
  expect(find.text('Amazing Grace'), findsOneWidget);
});
```

### BLoC Tests

```dart
blocTest<HymnBloc, HymnState>(
  'emits [HymnLoading, HymnLoaded] when FetchHymns is added',
  build: () => HymnBloc(mockRepository),
  act: (bloc) => bloc.add(const FetchHymns()),
  expect: () => [
    const HymnLoading(),
    isA<HymnLoaded>(),
  ],
);
```

## 📊 Performance Considerations

### Optimization Strategies

1. **Lazy Loading**: Load hymns on demand
2. **Caching**: Store frequently accessed data
3. **Pagination**: Load hymns in batches
4. **Image Optimization**: Compress and cache images
5. **State Management**: Minimize rebuilds with Equatable

### Firebase Optimization

```dart
// Efficient queries
_firestore
  .collection('hymns')
  .where('category', isEqualTo: category)
  .orderBy('number')
  .limit(50)
  .get();

// Real-time listeners
_firestore
  .collection('hymns')
  .snapshots()
  .listen((snapshot) {
    // Update UI
  });
```

## 🔄 Future Enhancements

### Planned Architecture Improvements

1. **Use Cases Layer**: Extract complex business logic
2. **Offline-First**: Local database sync
3. **Multi-language**: i18n architecture
4. **Analytics**: Event tracking layer
5. **Error Handling**: Centralized error management
6. **Logging**: Structured logging system

### Scalability Considerations

- Modular feature architecture
- Repository pattern allows easy data source swapping
- BLoC pattern scales with app complexity
- Clean separation enables team collaboration

## 📚 Resources

- [Clean Architecture by Robert C. Martin](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [BLoC Pattern Documentation](https://bloclibrary.dev)
- [Flutter Architecture Samples](https://github.com/brianegan/flutter_architecture_samples)
- [Effective Dart](https://dart.dev/guides/language/effective-dart)

---

This architecture ensures **maintainability**, **testability**, and **scalability** as Buk Weer grows! 🚀
