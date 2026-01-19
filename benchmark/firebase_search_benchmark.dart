import 'package:benchmark_harness/benchmark_harness.dart';
import 'package:buk_weer/domain/entities/hymn.dart';

/// Mock HymnModel for benchmark testing (simulates Firestore documents)
class MockHymnModel {
  MockHymnModel({
    required this.id,
    required this.number,
    required this.title,
    required this.author,
    required this.category,
    required this.lyrics,
    this.isFavorite = false,
  });

  final String id;
  final int number;
  final String title;
  final String author;
  final String category;
  final List<String> lyrics;
  final bool isFavorite;

  Hymn toHymn() {
    return Hymn(
      id: id,
      number: number,
      title: title,
      author: author,
      category: category,
      lyrics: lyrics,
      isFavorite: isFavorite,
    );
  }
}

/// Benchmark for FirebaseHymnDataSource.searchHymns() method
/// Tests the performance of client-side search filtering
/// after fetching all documents from Firebase
class FirebaseSearchBenchmark extends BenchmarkBase {
  late List<MockHymnModel> allHymns;
  late String searchQuery;

  FirebaseSearchBenchmark() : super('FirebaseSearch - Current Implementation');

  @override
  void setup() {
    // Simulate 10,000 Firestore documents
    allHymns = List.generate(
      10000,
      (index) => MockHymnModel(
        id: 'hymn_$index',
        number: index + 1,
        title: _generateTitle(index),
        author: _generateAuthor(index),
        category: _generateCategory(index),
        lyrics: _generateLyrics(index),
        isFavorite: index % 5 == 0,
      ),
    );

    searchQuery = 'grace';
  }

  @override
  void run() {
    // Simulate the search logic from FirebaseHymnDataSource.searchHymns()
    final lowerQuery = searchQuery.toLowerCase();
    final number = int.tryParse(searchQuery);

    final filteredHymns = allHymns.where((hymn) {
      if (number != null && hymn.number == number) return true;
      return hymn.title.toLowerCase().contains(lowerQuery) ||
          hymn.author.toLowerCase().contains(lowerQuery) ||
          hymn.lyrics.any((verse) => verse.toLowerCase().contains(lowerQuery));
    }).toList();

    // Convert to Hymn entities (simulating _populateFavoriteStatus)
    final results = filteredHymns.map((model) => model.toHymn()).toList();

    // Prevent optimization by accessing the result
    if (results.isEmpty) {
      throw StateError('No results found');
    }
  }

  @override
  void teardown() {
    allHymns.clear();
  }

  String _generateTitle(int index) {
    final titles = [
      'Amazing Grace',
      'How Great Thou Art',
      'Blessed Assurance',
      'Holy Holy Holy',
      'Great Is Thy Faithfulness',
      'It Is Well With My Soul',
      'To God Be The Glory',
      'All Hail The Power',
      'Come Thou Fount',
      'Praise To The Lord',
    ];
    return '${titles[index % titles.length]} $index';
  }

  String _generateAuthor(int index) {
    final authors = [
      'John Newton',
      'Charles Wesley',
      'Fanny Crosby',
      'Isaac Watts',
      'William Cowper',
    ];
    return authors[index % authors.length];
  }

  String _generateCategory(int index) {
    final categories = ['Worship', 'Praise', 'Prayer', 'Thanksgiving', 'Faith'];
    return categories[index % categories.length];
  }

  List<String> _generateLyrics(int index) {
    return [
      'Verse 1: Amazing grace how sweet the sound',
      'That saved a wretch like me',
      'I once was lost but now am found',
      'Was blind but now I see',
      'Verse 2: Through many dangers toils and snares',
      'I have already come',
    ];
  }
}

/// Optimized version using server-side filtering (comparison benchmark)
/// This simulates what could be achieved with Firebase full-text search
/// or Algolia integration
class FirebaseSearchOptimizedBenchmark extends BenchmarkBase {
  late List<MockHymnModel> allHymns;
  late Map<String, List<MockHymnModel>> searchIndex;
  late String searchQuery;

  FirebaseSearchOptimizedBenchmark()
      : super('FirebaseSearch - Optimized (Server-side filtering)');

  @override
  void setup() {
    // Simulate 10,000 Firestore documents
    allHymns = List.generate(
      10000,
      (index) => MockHymnModel(
        id: 'hymn_$index',
        number: index + 1,
        title: _generateTitle(index),
        author: _generateAuthor(index),
        category: _generateCategory(index),
        lyrics: _generateLyrics(index),
        isFavorite: index % 5 == 0,
      ),
    );

    // Build a search index (simulating server-side full-text search)
    searchIndex = {};
    for (final hymn in allHymns) {
      final words = [
        ...hymn.title.toLowerCase().split(' '),
        ...hymn.author.toLowerCase().split(' '),
        ...hymn.lyrics.expand((verse) => verse.toLowerCase().split(' ')),
      ];

      for (final word in words) {
        searchIndex.putIfAbsent(word, () => []).add(hymn);
      }
    }

    searchQuery = 'grace';
  }

  @override
  void run() {
    // Simulate server-side filtering using the index
    final lowerQuery = searchQuery.toLowerCase();
    final number = int.tryParse(searchQuery);

    List<MockHymnModel> filteredHymns;

    if (number != null) {
      // Direct number lookup
      filteredHymns =
          allHymns.where((hymn) => hymn.number == number).toList();
    } else {
      // Use search index for O(1) word lookup
      final candidates = searchIndex[lowerQuery] ?? [];
      filteredHymns = candidates.toSet().toList(); // Remove duplicates
    }

    // Convert to Hymn entities
    final results = filteredHymns.map((model) => model.toHymn()).toList();

    // Prevent optimization by accessing the result
    if (results.isEmpty && searchQuery != 'nonexistent') {
      throw StateError('No results found');
    }
  }

  @override
  void teardown() {
    allHymns.clear();
    searchIndex.clear();
  }

  String _generateTitle(int index) {
    final titles = [
      'Amazing Grace',
      'How Great Thou Art',
      'Blessed Assurance',
      'Holy Holy Holy',
      'Great Is Thy Faithfulness',
      'It Is Well With My Soul',
      'To God Be The Glory',
      'All Hail The Power',
      'Come Thou Fount',
      'Praise To The Lord',
    ];
    return '${titles[index % titles.length]} $index';
  }

  String _generateAuthor(int index) {
    final authors = [
      'John Newton',
      'Charles Wesley',
      'Fanny Crosby',
      'Isaac Watts',
      'William Cowper',
    ];
    return authors[index % authors.length];
  }

  String _generateCategory(int index) {
    final categories = ['Worship', 'Praise', 'Prayer', 'Thanksgiving', 'Faith'];
    return categories[index % categories.length];
  }

  List<String> _generateLyrics(int index) {
    return [
      'Verse 1: Amazing grace how sweet the sound',
      'That saved a wretch like me',
      'I once was lost but now am found',
      'Was blind but now I see',
      'Verse 2: Through many dangers toils and snares',
      'I have already come',
    ];
  }
}

void main() {
  // ignore: avoid_print
  print('=== Firebase Search Performance Benchmark ===\n');

  // Run current implementation
  FirebaseSearchBenchmark().report();

  // ignore: avoid_print
  print('');

  // Run optimized implementation for comparison
  FirebaseSearchOptimizedBenchmark().report();

  // ignore: avoid_print
  print('\n=== Analysis ===');
  // ignore: avoid_print
  print('Current: Downloads ALL Firestore documents then filters client-side.');
  // ignore: avoid_print
  print(
      'Optimized: Simulates server-side filtering (like Algolia or Firebase Extensions).');
  // ignore: avoid_print
  print('Recommendation: Integrate Firebase Full-Text Search or Algolia.');
}
