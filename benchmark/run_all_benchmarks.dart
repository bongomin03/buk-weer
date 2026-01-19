/// Main benchmark runner script
/// Executes all performance benchmarks and generates a comprehensive report
///
/// Usage:
///   dart run benchmark/run_all_benchmarks.dart
///
/// Individual benchmarks can be run separately:
///   dart run benchmark/hymn_search_benchmark.dart
///   dart run benchmark/firebase_search_benchmark.dart
///   dart run benchmark/toggle_favorite_benchmark.dart
///   dart run benchmark/get_categories_benchmark.dart

import 'hymn_search_benchmark.dart';
import 'firebase_search_benchmark.dart';
import 'toggle_favorite_benchmark.dart';
import 'get_categories_benchmark.dart';

void main() {
  // ignore: avoid_print
  print('╔════════════════════════════════════════════════════════════════╗');
  // ignore: avoid_print
  print('║          BUK WEER - COMPREHENSIVE PERFORMANCE BENCHMARKS       ║');
  // ignore: avoid_print
  print('╚════════════════════════════════════════════════════════════════╝');
  // ignore: avoid_print
  print('');

  _printSectionHeader('BENCHMARK 1: HYMN SEARCH (Client-side filtering)');
  _runHymnSearchBenchmarks();

  // ignore: avoid_print
  print('\n${"=" * 68}\n');

  _printSectionHeader('BENCHMARK 2: FIREBASE SEARCH (Backend query + filtering)');
  _runFirebaseSearchBenchmarks();

  // ignore: avoid_print
  print('\n${"=" * 68}\n');

  _printSectionHeader('BENCHMARK 3: TOGGLE FAVORITE (Optimistic updates)');
  _runToggleFavoriteBenchmarks();

  // ignore: avoid_print
  print('\n${"=" * 68}\n');

  _printSectionHeader('BENCHMARK 4: GET CATEGORIES (Data aggregation)');
  _runGetCategoriesBenchmarks();

  // ignore: avoid_print
  print('\n${"=" * 68}\n');

  _printFinalSummary();
}

void _runHymnSearchBenchmarks() {
  // ignore: avoid_print
  print('Testing real-time search performance (runs on every keystroke)\n');

  // Current implementation
  HymnSearchBenchmark().report();

  // ignore: avoid_print
  print('');

  // Optimized implementation
  HymnSearchOptimizedBenchmark().report();

  // ignore: avoid_print
  print('\n📊 Analysis:');
  // ignore: avoid_print
  print('   - Current: O(n) linear search with string operations');
  // ignore: avoid_print
  print('   - Optimized: O(1) indexed lookup');
  // ignore: avoid_print
  print('   - Impact: Critical - runs on every keystroke');
}

void _runFirebaseSearchBenchmarks() {
  // ignore: avoid_print
  print('Testing Firebase search query performance\n');

  // Current implementation
  FirebaseSearchBenchmark().report();

  // ignore: avoid_print
  print('');

  // Optimized implementation
  FirebaseSearchOptimizedBenchmark().report();

  // ignore: avoid_print
  print('\n📊 Analysis:');
  // ignore: avoid_print
  print('   - Current: Downloads ALL documents, filters client-side');
  // ignore: avoid_print
  print('   - Optimized: Server-side filtering (Algolia/Firebase Extensions)');
  // ignore: avoid_print
  print('   - Impact: High - reduces bandwidth and latency');
}

void _runToggleFavoriteBenchmarks() {
  // ignore: avoid_print
  print('Testing favorite toggle performance (optimistic UI updates)\n');

  // Current implementation
  ToggleFavoriteBenchmark().report();

  // ignore: avoid_print
  print('');

  // Optimized implementation
  ToggleFavoriteOptimizedBenchmark().report();

  // ignore: avoid_print
  print('\n📊 Analysis:');
  // ignore: avoid_print
  print('   - Current: Multiple O(n) map operations + linear searches');
  // ignore: avoid_print
  print('   - Optimized: HashMap provides O(1) lookups');
  // ignore: avoid_print
  print('   - Impact: Medium-high - called frequently by users');
}

void _runGetCategoriesBenchmarks() {
  // ignore: avoid_print
  print('Testing category extraction performance\n');

  // Current implementation
  GetCategoriesBenchmark().report();

  // ignore: avoid_print
  print('');

  // Optimized cached version
  GetCategoriesOptimizedBenchmark().report();

  // ignore: avoid_print
  print('');

  // Query-optimized version
  GetCategoriesQueryOptimizedBenchmark().report();

  // ignore: avoid_print
  print('\n📊 Analysis:');
  // ignore: avoid_print
  print('   - Current: Downloads 10,000+ docs just for categories');
  // ignore: avoid_print
  print('   - Cached: O(1) read from maintained categories list');
  // ignore: avoid_print
  print('   - Query Optimized: Uses Firestore index');
  // ignore: avoid_print
  print('   - Impact: High - wasteful data transfer');
}

void _printSectionHeader(String title) {
  // ignore: avoid_print
  print('┌────────────────────────────────────────────────────────────────┐');
  // ignore: avoid_print
  print('│ $title');
  // ignore: avoid_print
  print('└────────────────────────────────────────────────────────────────┘');
}

void _printFinalSummary() {
  // ignore: avoid_print
  print('╔════════════════════════════════════════════════════════════════╗');
  // ignore: avoid_print
  print('║                    OPTIMIZATION RECOMMENDATIONS                 ║');
  // ignore: avoid_print
  print('╚════════════════════════════════════════════════════════════════╝');
  // ignore: avoid_print
  print('');
  // ignore: avoid_print
  print('🔥 CRITICAL (Immediate action required):');
  // ignore: avoid_print
  print('   1. Implement indexed search for HymnBloc._onSearchHymns()');
  // ignore: avoid_print
  print('   2. Add server-side search (Algolia or Firebase Full-Text Search)');
  // ignore: avoid_print
  print('   3. Create dedicated categories collection/cache');
  // ignore: avoid_print
  print('');
  // ignore: avoid_print
  print('⚡ HIGH PRIORITY:');
  // ignore: avoid_print
  print('   4. Use HashMap for favorite toggle operations');
  // ignore: avoid_print
  print('   5. Implement data pagination for large lists');
  // ignore: avoid_print
  print('   6. Add memoization for frequently computed values');
  // ignore: avoid_print
  print('');
  // ignore: avoid_print
  print('💡 RECOMMENDATIONS:');
  // ignore: avoid_print
  print('   - Use flutter_bloc freezed for immutable state');
  // ignore: avoid_print
  print('   - Consider implementing a local SQLite cache');
  // ignore: avoid_print
  print('   - Add debouncing to search input (300ms delay)');
  // ignore: avoid_print
  print('   - Profile UI rendering with DevTools');
  // ignore: avoid_print
  print('');
  // ignore: avoid_print
  print('📖 RESOURCES:');
  // ignore: avoid_print
  print('   - Firebase Full-Text Search: https://firebase.google.com/docs/firestore/solutions/search');
  // ignore: avoid_print
  print('   - Algolia Flutter: https://pub.dev/packages/algolia');
  // ignore: avoid_print
  print('   - Flutter Performance: https://docs.flutter.dev/perf/best-practices');
  // ignore: avoid_print
  print('');
  // ignore: avoid_print
  print('═══════════════════════════════════════════════════════════════');
  // ignore: avoid_print
  print('Benchmarks completed. Use these results to guide optimizations.');
  // ignore: avoid_print
  print('═══════════════════════════════════════════════════════════════');
}
