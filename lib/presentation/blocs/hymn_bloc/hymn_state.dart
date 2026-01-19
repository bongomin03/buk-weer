import 'package:equatable/equatable.dart';
import '../../../data/services/sync_manager.dart';
import '../../../domain/entities/hymn.dart';

abstract class HymnState extends Equatable {
  const HymnState();

  @override
  List<Object?> get props => [];
}

class HymnInitial extends HymnState {
  const HymnInitial();
}

class HymnLoading extends HymnState {
  const HymnLoading();
}

class HymnLoaded extends HymnState {
  // NEW: Track if this is favorites view

  const HymnLoaded({
    required this.hymns,
    this.filteredHymns = const [],
    this.favoriteHymns = const [],
    this.filteredFavoriteHymns = const [],
    this.homeSearchQuery,
    this.favoritesSearchQuery,
    this.homeSelectedCategory,
    this.favoritesSelectedCategory,
    this.syncStatus = SyncStatus.idle,
    this.pendingOperationsCount = 0,
  });

  final List<Hymn> hymns;
  final List<Hymn> filteredHymns;
  final List<Hymn> favoriteHymns;
  final List<Hymn> filteredFavoriteHymns;
  final String? homeSearchQuery;
  final String? favoritesSearchQuery;
  final String? homeSelectedCategory;
  final String? favoritesSelectedCategory;
  final SyncStatus syncStatus;
  final int pendingOperationsCount;

  List<Hymn> get homeDisplayHymns {
    return filteredHymns.isEmpty &&
            (homeSearchQuery == null || homeSearchQuery!.isEmpty)
        ? hymns
        : filteredHymns;
  }

  List<Hymn> get favoriteDisplayHymns {
    return filteredFavoriteHymns.isEmpty &&
            (favoritesSearchQuery == null || favoritesSearchQuery!.isEmpty)
        ? favoriteHymns
        : filteredFavoriteHymns;
  }

  HymnLoaded copyWith({
    List<Hymn>? hymns,
    List<Hymn>? filteredHymns,
    List<Hymn>? favoriteHymns,
    List<Hymn>? filteredFavoriteHymns,
    String? homeSearchQuery,
    String? favoritesSearchQuery,
    String? homeSelectedCategory,
    String? favoritesSelectedCategory,
    SyncStatus? syncStatus,
    int? pendingOperationsCount,
    bool clearHomeSearch = false,
    bool clearFavoritesSearch = false,
  }) {
    return HymnLoaded(
      hymns: hymns ?? this.hymns,
      filteredHymns: clearHomeSearch
          ? (hymns ?? this.hymns)
          : (filteredHymns ?? this.filteredHymns),
      favoriteHymns: favoriteHymns ?? this.favoriteHymns,
      filteredFavoriteHymns: clearFavoritesSearch
          ? (favoriteHymns ?? this.favoriteHymns)
          : (filteredFavoriteHymns ?? this.filteredFavoriteHymns),
      homeSearchQuery:
          clearHomeSearch ? null : (homeSearchQuery ?? this.homeSearchQuery),
      favoritesSearchQuery: clearFavoritesSearch
          ? null
          : (favoritesSearchQuery ?? this.favoritesSearchQuery),
      homeSelectedCategory: homeSelectedCategory ?? this.homeSelectedCategory,
      favoritesSelectedCategory:
          favoritesSelectedCategory ?? this.favoritesSelectedCategory,
      syncStatus: syncStatus ?? this.syncStatus,
      pendingOperationsCount: pendingOperationsCount ?? this.pendingOperationsCount,
    );
  }

  @override
  List<Object?> get props => [
        hymns,
        filteredHymns,
        favoriteHymns,
        filteredFavoriteHymns,
        homeSearchQuery,
        favoritesSearchQuery,
        homeSelectedCategory,
        favoritesSelectedCategory,
        syncStatus,
        pendingOperationsCount,
      ];
}

class HymnError extends HymnState {
  const HymnError(this.message);
  final String message;

  @override
  List<Object?> get props => [message];
}
