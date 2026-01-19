# Benchmark Quick Start Guide

Get started with benchmarking in 5 minutes!

## 📦 Installation

The `benchmark_harness` package is already added to `pubspec.yaml`. Just run:

```bash
flutter pub get
```

## 🚀 Run Your First Benchmark

### Option 1: Run All Benchmarks (Recommended for first-time)

```bash
dart run benchmark/run_all_benchmarks.dart
```

You'll see a comprehensive report like this:

```
╔════════════════════════════════════════════════════════════════╗
║          BUK WEER - COMPREHENSIVE PERFORMANCE BENCHMARKS       ║
╚════════════════════════════════════════════════════════════════╝

┌────────────────────────────────────────────────────────────────┐
│ BENCHMARK 1: HYMN SEARCH (Client-side filtering)
└────────────────────────────────────────────────────────────────┘

HymnSearch - Current Implementation(RunTime): 2345.6 us.
HymnSearch - Optimized (Pre-indexed)(RunTime): 123.4 us.

📊 Analysis:
   - Current: O(n) linear search with string operations
   - Optimized: O(1) indexed lookup
   - Impact: Critical - runs on every keystroke

...
```

### Option 2: Run Individual Benchmarks

Test specific methods:

```bash
# Test search performance
dart run benchmark/hymn_search_benchmark.dart

# Test Firebase queries
dart run benchmark/firebase_search_benchmark.dart

# Test favorite toggle
dart run benchmark/toggle_favorite_benchmark.dart

# Test category extraction
dart run benchmark/get_categories_benchmark.dart
```

## 📊 Understanding Results

Results are shown in **microseconds (µs)**:

```
HymnSearch - Current Implementation(RunTime): 2543.5 us.
```

**Translation**: 2543.5 µs = 2.54 milliseconds

### Performance Guide

| Time | Rating | Impact |
|------|--------|--------|
| < 1ms (1000 µs) | ✅ Excellent | Imperceptible |
| 1-5ms | ✔️ Good | Acceptable |
| 5-16ms | ⚠️ Warning | May drop frames |
| > 16ms | ❌ Critical | UI jank |

**Why 16ms?** Apps need to render at 60 FPS = 16.67ms per frame.

## 🎯 What Each Benchmark Tests

### 1. Hymn Search (`hymn_search_benchmark.dart`)

**Method**: `HymnBloc._onSearchHymns()`

**Location**: [lib/presentation/blocs/hymn_bloc/hymn_bloc.dart:86-143](../lib/presentation/blocs/hymn_bloc/hymn_bloc.dart)

**What it does**: Filters hymns in real-time as you type

**Why it matters**: Runs on EVERY keystroke in the search bar

**Current issue**: O(n) linear search through entire hymn list

**Optimization**: Use HashMap for O(1) indexed lookups

---

### 2. Firebase Search (`firebase_search_benchmark.dart`)

**Method**: `FirebaseHymnDataSource.searchHymns()`

**Location**: [lib/data/datasources/firebase_hymn_datasource.dart:85-105](../lib/data/datasources/firebase_hymn_datasource.dart)

**What it does**: Searches hymns in Firestore database

**Why it matters**: Downloads ALL documents then filters client-side

**Current issue**: Wasteful data transfer, slow for large datasets

**Optimization**: Server-side full-text search (Algolia, Firebase Extensions)

---

### 3. Toggle Favorite (`toggle_favorite_benchmark.dart`)

**Method**: `HymnBloc._onToggleFavorite()`

**Location**: [lib/presentation/blocs/hymn_bloc/hymn_bloc.dart:172-275](../lib/presentation/blocs/hymn_bloc/hymn_bloc.dart)

**What it does**: Adds/removes hymns from favorites (optimistic update)

**Why it matters**: Users toggle favorites frequently

**Current issue**: Multiple O(n) list operations + linear searches

**Optimization**: HashMap for O(1) lookups

---

### 4. Get Categories (`get_categories_benchmark.dart`)

**Method**: `FirebaseHymnDataSource.getCategories()`

**Location**: [lib/data/datasources/firebase_hymn_datasource.dart:247-261](../lib/data/datasources/firebase_hymn_datasource.dart)

**What it does**: Extracts unique categories from all hymns

**Why it matters**: Called when loading category filter

**Current issue**: Downloads 10,000+ documents just to get categories!

**Optimization**: Maintain separate categories document/cache

---

## 🔍 Example Benchmark Run

Let's run the search benchmark:

```bash
dart run benchmark/hymn_search_benchmark.dart
```

**Output**:
```
=== Hymn Search Performance Benchmark ===

HymnSearch - Current Implementation(RunTime): 2543.5 us.

HymnSearch - Optimized (Pre-indexed)(RunTime): 125.3 us.

=== Analysis ===
The current implementation uses O(n) linear search on every keystroke.
The optimized version uses pre-built indexes for O(1) lookup,
significantly improving search performance for large datasets.
```

**Interpretation**:
- **Current**: 2.54ms per search
- **Optimized**: 0.13ms per search
- **Improvement**: ~20x faster! 🚀

---

## 🛠️ Common Tasks

### Compare Two Implementations

Each benchmark includes both current and optimized versions:

1. **Current**: Your existing code implementation
2. **Optimized**: A proposed improvement using better algorithms/data structures

Run and compare the results to see potential gains.

### Measure After Optimization

After implementing optimizations:

1. Modify the benchmark to use your new implementation
2. Re-run the benchmark
3. Compare against baseline results
4. Verify the improvement

### Add Custom Benchmark

Create a new benchmark file:

```dart
import 'package:benchmark_harness/benchmark_harness.dart';

class MyCustomBenchmark extends BenchmarkBase {
  late List<int> data;

  MyCustomBenchmark() : super('MyMethod - Current');

  @override
  void setup() {
    // Prepare test data
    data = List.generate(10000, (i) => i);
  }

  @override
  void run() {
    // Your method to test
    final result = data.where((n) => n % 2 == 0).toList();
    if (result.isEmpty) throw StateError('Empty result');
  }

  @override
  void teardown() {
    data.clear();
  }
}

void main() {
  MyCustomBenchmark().report();
}
```

---

## 📈 Next Steps

### Immediate Actions

1. **Run all benchmarks** to establish baseline performance
2. **Document results** for comparison after optimizations
3. **Prioritize optimizations** based on impact (see recommendations)

### Optimization Priority

Based on benchmark results, focus on:

1. 🔥 **Critical**: Methods taking > 5ms
2. ⚡ **High**: Methods called frequently (search, favorites)
3. 💡 **Medium**: One-time operations with high cost

### Implementation Guide

For each optimization:

1. **Backup current code** (git branch)
2. **Implement optimization** based on benchmark suggestions
3. **Re-run benchmark** to measure improvement
4. **Test functionality** (unit tests, integration tests)
5. **Profile on device** (Flutter DevTools)
6. **Commit changes** with performance metrics

---

## 🐛 Troubleshooting

### "Package not found" Error

**Solution**:
```bash
flutter pub get
```

### Results Inconsistent

**Causes**:
- Other apps consuming CPU
- Background processes
- Thermal throttling

**Solution**:
- Close other applications
- Run benchmarks multiple times
- Take average of 3-5 runs

### Benchmark Crashes

**Common issues**:
- Out of memory (reduce dataset size)
- Missing dependencies (run `flutter pub get`)
- Syntax errors (check benchmark file)

---

## 📚 Learn More

- [Full Documentation](README.md)
- [benchmark_harness Package](https://pub.dev/packages/benchmark_harness)
- [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices)
- [Big O Notation Explained](https://www.bigocheatsheet.com/)

---

## 💡 Pro Tips

1. **Run benchmarks on target devices** (Android/iOS) - desktop performance != mobile
2. **Benchmark before optimizing** - measure to confirm bottlenecks
3. **Focus on user-facing operations** - optimize what users actually feel
4. **Consider trade-offs** - faster code may use more memory
5. **Profile holistically** - use Flutter DevTools for full picture

---

**Ready to optimize?** Start with `dart run benchmark/run_all_benchmarks.dart` and let the data guide you! 🚀
