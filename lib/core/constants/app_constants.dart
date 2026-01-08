class AppConstants {
  // App Info
  static const String appName = 'Buk Weer';
  static const String appVersion = '2.4.0';
  static const String buildNumber = '402';
  static const String tagline = 'Soli Deo Gloria';

  // Firebase Collections
  static const String hymnsCollection = 'hymns';
  static const String usersCollection = 'users';
  static const String favoritesSubcollection = 'favorites';

  // Settings Keys
  static const String textSizeKey = 'lyrics_text_size';
  static const String keepScreenAwakeKey = 'keep_screen_awake';
  static const String darkModeKey = 'dark_mode';
  static const String userIdKey = 'user_id';

  // Default Values
  static const double defaultTextSize = 18;
  static const double minTextSize = 12;
  static const double maxTextSize = 32;

  // Categories
  static const List<String> hymnCategories = [
    'Adoration',
    'Salvation',
    'Faithfulness',
    'Prayer',
    'Peace',
    'Worship',
    'Grace',
    'Assurance',
    'Praise',
    'Thanksgiving',
  ];

  // Filter Options
  static const String filterAll = 'All';
  static const String filterFavorites = 'Favorites';
  static const String filterNew = 'New';
  static const String filterTopRated = 'Top Rated';

  // Sort Options
  static const String sortByNumber = 'Sort by Number';
  static const String sortByRecent = 'Recently Added';
  static const String sortByCategory = 'Category';

  // Animation Durations (milliseconds)
  static const int shortAnimationDuration = 200;
  static const int mediumAnimationDuration = 300;
  static const int longAnimationDuration = 500;

  // API Endpoints (if using external APIs)
  static const String baseUrl = 'https://api.bukweer.com';

  // Error Messages
  static const String networkError = 'Please check your internet connection';
  static const String authError = 'Authentication failed. Please try again.';
  static const String fetchError = 'Failed to load hymns. Please try again.';
  static const String favoriteError =
      'Failed to update favorite. Please try again.';

  // Auth Error Messages
  static const String weakPasswordError =
      'Password is too weak. Please use at least 6 characters.';
  static const String emailInUseError =
      'An account already exists with this email.';
  static const String invalidEmailError = 'Invalid email address.';
  static const String userNotFoundError = 'No account found with this email.';
  static const String wrongPasswordError = 'Incorrect password.';
  static const String userDisabledError = 'This account has been disabled.';
  static const String tooManyRequestsError =
      'Too many attempts. Please try again later.';
  static const String operationNotAllowedError =
      'Email/password sign-in is not enabled.';
  static const String passwordResetSent =
      'Password reset email sent! Check your inbox.';

  // URLs
  static const String privacyPolicyUrl = 'https://bukweer.com/privacy';
  static const String termsOfServiceUrl = 'https://bukweer.com/terms';
  static const String supportEmail = 'support@bukweer.com';
  static const String websiteUrl = 'https://bukweer.com';
}
