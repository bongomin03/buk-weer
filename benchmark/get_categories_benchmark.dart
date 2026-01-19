import 'package:benchmark_harness/benchmark_harness.dart';

/// Mock Firestore document for benchmark testing
class MockFirestoreDocument {
  MockFirestoreDocument(this.data);

  final Map<String, dynamic> data;
}

/// Benchmark for FirebaseHymnDataSource.getCategories() method
/// Tests the performance of category extraction from all Firestore documents
/// Current implementation downloads ALL hymns just to extract unique categories
class GetCategoriesBenchmark extends BenchmarkBase {
  late List<MockFirestoreDocument> allDocuments;

  GetCategoriesBenchmark() : super('GetCategories - Current Implementation');

  @override
  void setup() {
    // Simulate 10,000 Firestore documents
    allDocuments = List.generate(
      10000,
      (index) => MockFirestoreDocument({
        'id': 'hymn_$index',
        'number': index + 1,
        'title': 'Hymn $index',
        'author': 'Author ${index % 100}',
        'category': _generateCategory(index),
        'lyrics': ['Verse 1', 'Verse 2'],
      }),
    );
  }

  @override
  void run() {
    // Simulate the logic from FirebaseHymnDataSource.getCategories()
    // Step 1: Get all documents (expensive!)
    final documents = allDocuments;

    // Step 2: Extract category field from each document
    final categories = documents
        .map((doc) => doc.data['category'] as String?)
        .where((category) => category != null)
        .toSet()
        .toList()
      ..sort();

    // Prevent optimization by accessing result
    if (categories.isEmpty) {
      throw StateError('No categories found');
    }
  }

  @override
  void teardown() {
    allDocuments.clear();
  }

  String _generateCategory(int index) {
    final categories = [
      'Worship',
      'Praise',
      'Prayer',
      'Thanksgiving',
      'Faith',
      'Hope',
      'Love',
      'Grace',
      'Mercy',
      'Salvation',
    ];
    return categories[index % categories.length];
  }
}

/// Optimized version using a dedicated categories collection
/// or cached category list (comparison benchmark)
class GetCategoriesOptimizedBenchmark extends BenchmarkBase {
  late List<String> cachedCategories;

  GetCategoriesOptimizedBenchmark()
      : super('GetCategories - Optimized (Cached/Dedicated collection)');

  @override
  void setup() {
    // Simulate a pre-built categories collection or cache
    // In practice, this could be:
    // 1. A separate Firestore collection with just categories
    // 2. A cached list updated when hymns are added/modified
    // 3. Cloud Function that maintains a categories document

    cachedCategories = [
      'Faith',
      'Grace',
      'Hope',
      'Love',
      'Mercy',
      'Praise',
      'Prayer',
      'Salvation',
      'Thanksgiving',
      'Worship',
    ];
  }

  @override
  void run() {
    // Optimized: Direct access to cached categories (O(1) read)
    // No need to fetch and process 10,000 documents!
    final categories = List<String>.from(cachedCategories);

    // Prevent optimization by accessing result
    if (categories.isEmpty) {
      throw StateError('No categories found');
    }
  }

  @override
  void teardown() {
    cachedCategories.clear();
  }
}

/// Alternative optimization: Use Firestore query aggregation
/// This simulates using Firestore's distinct() or group by functionality
class GetCategoriesQueryOptimizedBenchmark extends BenchmarkBase {
  late List<MockFirestoreDocument> allDocuments;
  late Set<String> categoryIndex;

  GetCategoriesQueryOptimizedBenchmark()
      : super('GetCategories - Query Optimized (Index-based)');

  @override
  void setup() {
    // Simulate documents with indexed category field
    allDocuments = List.generate(
      10000,
      (index) => MockFirestoreDocument({
        'category': _generateCategory(index),
      }),
    );

    // Pre-build category index (simulating Firestore composite index)
    categoryIndex = {};
    for (final doc in allDocuments) {
      final category = doc.data['category'] as String?;
      if (category != null) {
        categoryIndex.add(category);
      }
    }
  }

  @override
  void run() {
    // Optimized: Use pre-built index instead of full document scan
    final categories = categoryIndex.toList()..sort();

    // Prevent optimization
    if (categories.isEmpty) {
      throw StateError('No categories found');
    }
  }

  @override
  void teardown() {
    allDocuments.clear();
    categoryIndex.clear();
  }

  String _generateCategory(int index) {
    final categories = [
      'Worship',
      'Praise',
      'Prayer',
      'Thanksgiving',
      'Faith',
      'Hope',
      'Love',
      'Grace',
      'Mercy',
      'Salvation',
    ];
    return categories[index % categories.length];
  }
}

void main() {
  // ignore: avoid_print
  print('=== Get Categories Performance Benchmark ===\n');

  // Run current implementation
  GetCategoriesBenchmark().report();

  // ignore: avoid_print
  print('');

  // Run optimized cached version
  GetCategoriesOptimizedBenchmark().report();

  // ignore: avoid_print
  print('');

  // Run query-optimized version
  GetCategoriesQueryOptimizedBenchmark().report();

  // ignore: avoid_print
  print('\n=== Analysis ===');
  // ignore: avoid_print
  print('Current: Downloads ALL 10,000 hymn documents just to extract categories.');
  // ignore: avoid_print
  print('Optimized (Cached): O(1) read from cached categories list.');
  // ignore: avoid_print
  print('Query Optimized: Uses Firestore index for efficient category extraction.');
  // ignore: avoid_print
  print('\nRecommendations:');
  // ignore: avoid_print
  print('1. Create a separate "categories" Firestore document');
  // ignore: avoid_print
  print('2. Update categories list via Cloud Function on hymn add/update');
  // ignore: avoid_print
  print('3. Cache categories locally with SharedPreferences');
}
