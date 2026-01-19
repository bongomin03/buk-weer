# Buk Weer Performance Benchmarks

Comprehensive micro-benchmarks for performance-critical methods in the Buk Weer hymn app using the `benchmark_harness` package.

## Overview

This benchmark suite tests four critical performance areas:

1. **Hymn Search** - Real-time search filtering (runs on every keystroke)
2. **Firebase Search** - Backend query and client-side filtering
3. **Toggle Favorite** - Optimistic UI updates with list operations
4. **Get Categories** - Category extraction from large datasets

## Setup

First, install dependencies:

```bash
flutter pub get
```

This will install the `benchmark_harness` package added to `pubspec.yaml`.

## Running Benchmarks

### Run All Benchmarks (Recommended)

Execute the comprehensive benchmark suite:

```bash
dart run benchmark/run_all_benchmarks.dart
```

This generates a formatted report with all benchmarks and optimization recommendations.

### Run Individual Benchmarks

Execute specific benchmarks:

```bash
# Hymn search benchmark
dart run benchmark/hymn_search_benchmark.dart

# Firebase search benchmark
dart run benchmark/firebase_search_benchmark.dart

# Toggle favorite benchmark
dart run benchmark/toggle_favorite_benchmark.dart

# Get categories benchmark
dart run benchmark/get_categories_benchmark.dart
```

## Benchmark Details

### 1. Hymn Search Benchmark

**File**: `hymn_search_benchmark.dart`

**Tests**: `HymnBloc._onSearchHymns()` method

**Scenarios**:
- **Current Implementation**: O(n) linear search with `where()` and string operations
- **Optimized Implementation**: O(1) indexed lookup using HashMap

**Data Scale**: 10,000 hymns

**Key Metrics**:
- Search query: "Amazing"
- Measures time per search operation
- Critical because it runs on every keystroke

**Expected Results**:
- Current: ~2-5ms per search (depends on hardware)
- Optimized: ~0.1-0.5ms per search
- **Improvement**: 10-50x faster

---

### 2. Firebase Search Benchmark

**File**: `firebase_search_benchmark.dart`

**Tests**: `FirebaseHymnDataSource.searchHymns()` method

**Scenarios**:
- **Current Implementation**: Downloads ALL documents, filters client-side
- **Optimized Implementation**: Server-side filtering with search index

**Data Scale**: 10,000 Firestore documents

**Key Metrics**:
- Search query: "grace"
- Includes lyrics search across verses
- Simulates `_populateFavoriteStatus()` mapping

**Expected Results**:
- Current: ~5-15ms per search (client-side filtering)
- Optimized: ~0.2-1ms per search (indexed lookup)
- **Improvement**: 25-75x faster

---

### 3. Toggle Favorite Benchmark

**File**: `toggle_favorite_benchmark.dart`

**Tests**: `HymnBloc._onToggleFavorite()` method

**Scenarios**:
- **Current Implementation**: Multiple O(n) `.map()` operations + linear searches
- **Optimized Implementation**: HashMap for O(1) lookups

**Data Scale**:
- 10,000 total hymns
- 5,000 filtered hymns
- 2,000 favorites

**Key Metrics**:
- Measures optimistic update performance
- Tests adding/removing favorites
- Multiple list transformations

**Expected Results**:
- Current: ~8-20ms per toggle
- Optimized: ~0.5-2ms per toggle
- **Improvement**: 10-40x faster

---

### 4. Get Categories Benchmark

**File**: `get_categories_benchmark.dart`

**Tests**: `FirebaseHymnDataSource.getCategories()` method

**Scenarios**:
- **Current Implementation**: Downloads all 10,000 docs to extract categories
- **Cached Optimized**: O(1) read from maintained categories list
- **Query Optimized**: Uses Firestore index for extraction

**Data Scale**: 10,000 documents with 10 unique categories

**Key Metrics**:
- Document processing overhead
- Set creation and sorting
- Memory usage for full document fetch

**Expected Results**:
- Current: ~10-30ms
- Cached: ~0.01-0.1ms
- Query Optimized: ~1-3ms
- **Improvement**: 100-3000x faster (cached)

---

## Understanding Benchmark Output

Benchmark results are reported in **microseconds per operation** (µs/op):

```
HymnSearch - Current Implementation(RunTime): 2543.5 us.
HymnSearch - Optimized (Pre-indexed)(RunTime): 125.3 us.
```

This means:
- Current implementation: 2.54 milliseconds per search
- Optimized implementation: 0.13 milliseconds per search
- **20x performance improvement**

### Performance Categories

- **< 1ms** ✅ Excellent - Imperceptible to users
- **1-5ms** ✔️ Good - Acceptable for most operations
- **5-16ms** ⚠️ Warning - May cause UI jank (< 60 FPS)
- **> 16ms** ❌ Critical - Causes dropped frames

---

## Optimization Recommendations

### Critical Priority 🔥

1. **Implement indexed search for real-time filtering**
   - Use HashMap/Map for O(1) lookups
   - Pre-build search indexes on data load
   - Consider Trie data structure for prefix search

2. **Add server-side full-text search**
   - Integrate [Algolia](https://pub.dev/packages/algolia) for Flutter
   - Use Firebase Extensions: Full Text Search
   - Consider Typesense or Meilisearch

3. **Create dedicated categories collection**
   - Store categories in separate Firestore document
   - Update via Cloud Functions on hymn add/modify
   - Cache locally with `shared_preferences`

### High Priority ⚡

4. **Use HashMap for favorite operations**
   - Replace linear searches with Map lookups
   - Maintain `Map<String, Hymn>` alongside `List<Hymn>`
   - Update both on state changes

5. **Implement data pagination**
   - Load hymns in batches (50-100 per page)
   - Use Firestore `limit()` and `startAfter()`
   - Implement infinite scroll

6. **Add memoization**
   - Cache computed values (filtered results, categories)
   - Use `flutter_bloc` with `Equatable` for state comparison
   - Clear cache on data mutations

### Additional Optimizations 💡

7. **Debounce search input**
   - Add 300ms delay before triggering search
   - Use `rxdart` or custom debouncer
   - Reduces unnecessary computations

8. **Profile with DevTools**
   - Use Flutter DevTools performance tab
   - Identify rendering bottlenecks
   - Analyze frame rendering times

9. **Consider local database**
   - Use `sqflite` or `hive` for local caching
   - Sync with Firebase in background
   - Faster queries, offline support

---

## Benchmark Data Generation

All benchmarks use realistic data:

### Hymn Structure
```dart
Hymn(
  id: 'hymn_1234',
  number: 1234,
  title: 'Amazing Grace 1234',
  author: 'Author 34',
  category: 'Worship',
  lyrics: ['Verse 1...', 'Verse 2...'],
  isFavorite: false,
)
```

### Data Distribution
- **10,000 hymns total** (realistic large dataset)
- **10 categories** distributed evenly
- **20% favorites** (every 5th hymn)
- **Multiple verses per hymn** (lyrics arrays)

---

## Interpreting Results

### Example Output

```
=== Hymn Search Performance Benchmark ===

HymnSearch - Current Implementation(RunTime): 2345.6 us.
HymnSearch - Optimized (Pre-indexed)(RunTime): 123.4 us.

📊 Analysis:
   - Current: O(n) linear search with string operations
   - Optimized: O(1) indexed lookup
   - Impact: Critical - runs on every keystroke
```

### What to Look For

1. **Large differences** (10x+) indicate major optimization opportunities
2. **Small improvements** (< 2x) may not be worth code complexity
3. **Consistency** - Run benchmarks multiple times for reliable results

### Hardware Variability

Benchmark results vary by hardware:
- **Development machine**: Fast CPU, plenty of RAM
- **Mobile device**: Slower, constrained resources
- **Low-end devices**: 2-5x slower than high-end phones

Always test on **target devices** (Android/iOS).

---

## Best Practices

### Before Optimizing

1. **Profile first** - Use DevTools to identify actual bottlenecks
2. **Measure baseline** - Run benchmarks on current implementation
3. **Set targets** - Define acceptable performance thresholds

### During Optimization

1. **Optimize one thing at a time** - Isolate changes
2. **Re-run benchmarks** - Verify improvements
3. **Test on devices** - Desktop != Mobile performance

### After Optimization

1. **Compare results** - Document improvements
2. **Update tests** - Ensure functionality unchanged
3. **Monitor production** - Use Firebase Performance Monitoring

---

## Continuous Benchmarking

### CI/CD Integration

Add to GitHub Actions or CI pipeline:

```yaml
# .github/workflows/benchmark.yml
name: Benchmarks
on: [push, pull_request]
jobs:
  benchmark:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - uses: subosito/flutter-action@v2
      - run: flutter pub get
      - run: dart run benchmark/run_all_benchmarks.dart
```

### Performance Regression Testing

Create threshold checks:

```dart
// Assert performance meets targets
final result = HymnSearchBenchmark().measure();
assert(result < 5000, 'Search too slow: ${result}µs');
```

---

## Troubleshooting

### Issue: Benchmarks run too fast (< 1µs)

**Solution**: Increase data size or operation complexity.

### Issue: Results inconsistent

**Solution**:
- Close other applications
- Run benchmarks multiple times
- Use `--enable-asserts` flag for consistent VM behavior

### Issue: Out of memory

**Solution**: Reduce dataset size in `setup()` method.

---

## Resources

- [benchmark_harness package](https://pub.dev/packages/benchmark_harness)
- [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices)
- [Firebase Performance Monitoring](https://firebase.google.com/docs/perf-mon)
- [Algolia Flutter Integration](https://www.algolia.com/doc/guides/getting-started/quick-start/flutter/)
- [Flutter DevTools](https://docs.flutter.dev/tools/devtools)

---

## Contributing

When adding new benchmarks:

1. Extend `BenchmarkBase` class
2. Implement `setup()`, `run()`, `teardown()` methods
3. Test current vs. optimized implementations
4. Add to `run_all_benchmarks.dart`
5. Document in this README

---

## License

These benchmarks are part of the Buk Weer project.

---

**Generated for**: Buk Weer Hymn App
**Date**: 2026-01-12
**Dart SDK**: >= 3.0.0
**benchmark_harness**: ^2.2.2
