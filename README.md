# Buk Weer - High-End Hymn Book App

A premium Flutter hymn book application featuring a sleek dark neon aesthetic, built with Clean Architecture and modern state management.

## 🎨 Design Philosophy

Buk Weer combines spiritual content with cutting-edge mobile UI/UX design:
- **Dark Neon Aesthetic**: Deep navy backgrounds with electric blue and neon pink accents
- **Premium Feel**: Smooth animations, subtle glow effects, and polished transitions
- **Responsive**: Optimized for all screen sizes using flutter_screenutil
- **Accessible**: High contrast, readable fonts (Orbitron for titles, Poppins for body)

## 🏗️ Architecture

This project follows **Clean Architecture** principles with three distinct layers:

### Domain Layer
- `entities/`: Core business objects (Hymn)
- `repositories/`: Abstract repository interfaces
- Contains pure Dart code with no framework dependencies

### Data Layer
- `models/`: Data transfer objects with serialization logic
- `datasources/`: Firebase Firestore integration
- `repositories/`: Implementation of domain repositories

### Presentation Layer
- `blocs/`: BLoC pattern for state management
- `screens/`: Feature-based screen organization
- `widgets/`: Reusable UI components

## 📦 Tech Stack

### Core
- **Flutter SDK**: >=3.0.0
- **State Management**: flutter_bloc + equatable
- **Routing**: go_router with deep-linking support

### Backend
- **Firebase Core**: App initialization
- **Firebase Auth**: User authentication and sync
- **Cloud Firestore**: Hymn library database

### UI/UX
- **google_fonts**: Orbitron & Poppins fonts
- **flutter_screenutil**: Responsive sizing
- **flutter_animate**: Smooth transitions and animations

### Storage
- **flutter_secure_storage**: Secure local preferences
- **shared_preferences**: App settings persistence

### Utilities
- **share_plus**: Native sharing functionality
- **url_launcher**: External link handling
- **intl**: Internationalization support

## 🚀 Getting Started

### Prerequisites
```bash
Flutter SDK 3.0.0 or higher
Dart SDK 3.0.0 or higher
Firebase project configured
```

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd buk_weer
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Configure Firebase**
   - Create a Firebase project at https://console.firebase.google.com
   - Add your Android/iOS apps
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place them in their respective platform folders

4. **Initialize Firestore**
   - Enable Firestore in Firebase Console
   - Create a collection named `hymns`
   - (Optional) Seed with sample data from `lib/core/utils/sample_data.dart`

5. **Run the app**
```bash
flutter run
```

## 📁 Project Structure

```
lib/
├── core/
│   ├── theme/
│   │   └── app_theme.dart          # Theme configuration with neon glow effects
│   ├── constants/
│   ├── utils/
│   │   └── sample_data.dart        # Sample hymn data for testing
│   └── di/
│       └── dependency_injection.dart # DI setup
├── data/
│   ├── models/
│   │   └── hymn_model.dart         # Hymn data model with Firestore serialization
│   ├── datasources/
│   │   └── firebase_hymn_datasource.dart # Firebase integration
│   └── repositories/
│       └── hymn_repository_impl.dart # Repository implementation
├── domain/
│   ├── entities/
│   │   └── hymn.dart               # Hymn entity
│   └── repositories/
│       └── hymn_repository.dart    # Repository interface
├── presentation/
│   ├── blocs/
│   │   └── hymn_bloc/
│   │       ├── hymn_bloc.dart      # BLoC implementation
│   │       ├── hymn_event.dart     # BLoC events
│   │       └── hymn_state.dart     # BLoC states
│   ├── screens/
│   │   ├── home/
│   │   │   └── home_screen.dart    # Main song list screen
│   │   ├── favorites/
│   │   │   └── favorites_screen.dart # Favorites screen
│   │   ├── settings/
│   │   │   └── settings_screen.dart  # Settings/More screen
│   │   ├── hymn_detail/
│   │   │   └── hymn_detail_screen.dart # Hymn lyrics view
│   │   └── navigation/
│   │       └── main_navigation_screen.dart # Bottom nav controller
│   └── widgets/
│       └── song_card.dart          # Reusable song card component
└── main.dart                       # App entry point
```

## 🎯 Key Features

### Implemented
✅ Home Screen with hymn list
✅ Advanced search (by title, number, author, lyrics)
✅ Filter by category (All, Favorites, New, Top Rated)
✅ Favorites management with sync
✅ Hymn detail view with formatted lyrics
✅ Settings screen with personalization options
✅ Share functionality (Link, Lyrics, Image)
✅ Neon glow effects and animations
✅ Responsive design
✅ Bottom navigation
✅ Firebase Firestore integration

### To Be Implemented
⬜ User authentication (Sign In/Sign Up)
⬜ Offline mode with local caching
⬜ Download hymns for offline use
⬜ Recent history tracking
⬜ Custom playlists
⬜ Text size persistence
⬜ Keep screen awake functionality
⬜ Dark/Light mode toggle
⬜ About and Privacy Policy pages
⬜ Issue reporting

## 🎨 Theme Customization

The app uses a carefully crafted neon theme defined in `lib/core/theme/app_theme.dart`:

### Color Palette
- **Background Deep**: `#0B121E` (Navy)
- **Background Card**: `#1A2332` (Slate)
- **Primary Blue**: `#007AFF` (Electric Blue)
- **Neon Pink**: `#FF2D55` (Hot Pink)
- **Text Primary**: `#FFFFFF` (White)
- **Text Secondary**: `#8E8E93` (Gray)

### Glow Effects
```dart
// Blue glow for primary elements
AppTheme.blueGlow

// Pink glow for favorites
AppTheme.pinkGlow

// Subtle glow for cards
AppTheme.subtleGlow
```

## 🔥 Firebase Setup

### Firestore Structure

```
hymns (collection)
├── {hymnId} (document)
│   ├── number: int
│   ├── title: string
│   ├── author: string
│   ├── category: string
│   ├── lyrics: array<string>
│   ├── tune: string (optional)
│   └── yearWritten: int (optional)

users (collection)
├── {userId} (document)
│   └── favorites (subcollection)
│       ├── {hymnId} (document)
│       │   └── addedAt: timestamp
```

### Security Rules Example

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Public read access to hymns
    match /hymns/{hymnId} {
      allow read: if true;
      allow write: if request.auth != null && request.auth.token.admin == true;
    }
    
    // User-specific favorites
    match /users/{userId}/favorites/{hymnId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run widget tests
flutter test test/widget_test

# Run integration tests
flutter test integration_test
```

## 📱 Screens Overview

1. **Home Screen**: Browse all hymns with search and filter capabilities
2. **Favorites Screen**: View and manage favorite hymns
3. **Hymn Detail Screen**: Read formatted lyrics with verse separation
4. **Settings Screen**: Customize text size, theme, and app preferences

## 🎭 State Management

The app uses **BLoC (Business Logic Component)** pattern:

### Events
- `FetchHymns`: Load all hymns
- `FetchFavoriteHymns`: Load user favorites
- `SearchHymns`: Search hymns by query
- `FilterHymnsByCategory`: Filter by category
- `ToggleFavorite`: Add/remove favorite
- `WatchHymns`: Real-time updates

### States
- `HymnInitial`: Initial state
- `HymnLoading`: Loading data
- `HymnLoaded`: Data loaded successfully
- `HymnError`: Error occurred

## 🔐 Security Best Practices

- Firebase Auth for user authentication
- Secure storage for sensitive data
- Firestore security rules for data protection
- No API keys in source code (use environment variables)

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Design inspiration from modern music apps
- Hymn texts from public domain sources
- Flutter and Firebase teams for excellent frameworks

## 📞 Support

For issues, questions, or contributions, please open an issue on the GitHub repository.

---

**Built with ❤️ using Flutter**
