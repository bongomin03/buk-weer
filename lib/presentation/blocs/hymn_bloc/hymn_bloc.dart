import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/services/sync_manager.dart';
import '../../../domain/entities/hymn.dart';
import '../../../domain/repositories/hymn_repository.dart';
import 'hymn_event.dart';
import 'hymn_state.dart';

class HymnBloc extends Bloc<HymnEvent, HymnState> {
  HymnBloc(this._repository, {SyncManager? syncManager})
      : _syncManager = syncManager ?? SyncManager(),
        super(const HymnInitial()) {
    on<FetchHymns>(_onFetchHymns);
    on<FetchFavoriteHymns>(_onFetchFavoriteHymns);
    on<SearchHymns>(_onSearchHymns);
    on<FilterHymnsByCategory>(_onFilterByCategory);
    on<ToggleFavorite>(_onToggleFavorite);
    on<WatchHymns>(_onWatchHymns);
    on<HymnsUpdated>(_onHymnsUpdated);
    on<WatchFavoriteHymns>(_onWatchFavoriteHymns);
    on<FavoritesUpdated>(_onFavoritesUpdated);

    // NEW CRUD event handlers
    on<AddHymn>(_onAddHymn);
    on<UpdateHymn>(_onUpdateHymn);
    on<DeleteHymn>(_onDeleteHymn);

    // Sync event handlers
    on<SyncStatusChanged>(_onSyncStatusChanged);
    on<PendingCountChanged>(_onPendingCountChanged);

    // Listen to sync status changes
    _syncStatusSubscription = _syncManager.syncStatusStream.listen((status) {
      add(SyncStatusChanged(status));
    });

    // Listen to pending operations count changes
    _pendingCountSubscription = _syncManager.pendingCountStream.listen((count) {
      add(PendingCountChanged(count));
    });
  }

  final HymnRepository _repository;
  final SyncManager _syncManager;
  StreamSubscription<List<Hymn>>? _hymnsSubscription;
  StreamSubscription<List<Hymn>>? _favoritesSubscription;
  StreamSubscription<SyncStatus>? _syncStatusSubscription;
  StreamSubscription<int>? _pendingCountSubscription;

  // ========== READ OPERATIONS ==========

  Future<void> _onFetchHymns(
    FetchHymns event,
    Emitter<HymnState> emit,
  ) async {
    emit(const HymnLoading());
    try {
      final hymns = await _repository.getAllHymns();
      if (state is HymnLoaded) {
        final currentState = state as HymnLoaded;
        // Preserve favorite hymns if they exist
        emit(currentState.copyWith(
          hymns: hymns,
        ));
      } else {
        emit(HymnLoaded(hymns: hymns));
      }
    } catch (e) {
      emit(HymnError(e.toString()));
    }
  }

  Future<void> _onFetchFavoriteHymns(
    FetchFavoriteHymns event,
    Emitter<HymnState> emit,
  ) async {
    // Only show loading if we have no data at all (preserves existing state)
    final shouldShowLoading = state is! HymnLoaded;
    if (shouldShowLoading) {
      emit(const HymnLoading());
    }
    try {
      final favorites = await _repository.getFavoriteHymns();
      if (state is HymnLoaded) {
        final currentState = state as HymnLoaded;
        // Preserve regular hymns if they exist
        emit(currentState.copyWith(
          favoriteHymns: favorites,
          filteredFavoriteHymns: favorites,
        ));
      } else {
        emit(HymnLoaded(
          hymns: const [],
          favoriteHymns: favorites,
          filteredFavoriteHymns: favorites,
        ));
      }
    } catch (e) {
      // Only emit error if we have no existing data
      if (state is! HymnLoaded) {
        emit(HymnError(e.toString()));
      }
    }
  }

  Future<void> _onSearchHymns(
    SearchHymns event,
    Emitter<HymnState> emit,
  ) async {
    if (state is HymnLoaded) {
      final currentState = state as HymnLoaded;

      if (event.query.isEmpty) {
        // Clear search for the specific source
        if (event.source == HymnTab.favorites) {
          emit(currentState.copyWith(
            filteredFavoriteHymns: currentState.favoriteHymns,
            clearFavoritesSearch: true,
          ));
        } else {
          emit(currentState.copyWith(
            filteredHymns: currentState.hymns,
            clearHomeSearch: true,
          ));
        }
        return;
      }

      try {
        if (event.source == HymnTab.favorites) {
          // Search within favorite hymns
          final results = currentState.favoriteHymns
              .where((hymn) =>
                  hymn.title
                      .toLowerCase()
                      .contains(event.query.toLowerCase()) ||
                  hymn.number.toString().contains(event.query))
              .toList();

          emit(currentState.copyWith(
            filteredFavoriteHymns: results,
            favoritesSearchQuery: event.query,
          ));
        } else {
          // Search within all hymns
          final results = currentState.hymns
              .where((hymn) =>
                  hymn.title
                      .toLowerCase()
                      .contains(event.query.toLowerCase()) ||
                  hymn.number.toString().contains(event.query))
              .toList();

          emit(currentState.copyWith(
            filteredHymns: results,
            homeSearchQuery: event.query,
          ));
        }
      } catch (e) {
        emit(HymnError(e.toString()));
      }
    }
  }

  Future<void> _onFilterByCategory(
    FilterHymnsByCategory event,
    Emitter<HymnState> emit,
  ) async {
    if (state is HymnLoaded) {
      final currentState = state as HymnLoaded;

      try {
        final filtered = await _repository.getHymnsByCategory(event.category);

        if (event.source == HymnTab.favorites) {
          emit(currentState.copyWith(
            favoriteHymns: filtered,
            favoritesSelectedCategory: event.category,
          ));
        } else {
          emit(currentState.copyWith(
            filteredHymns: filtered,
            homeSelectedCategory: event.category,
          ));
        }
      } catch (e) {
        emit(HymnError(e.toString()));
      }
    }
  }

  Future<void> _onToggleFavorite(
    ToggleFavorite event,
    Emitter<HymnState> emit,
  ) async {
    if (state is HymnLoaded) {
      final currentState = state as HymnLoaded;

      // OPTIMISTIC UPDATE: Update UI immediately before Firebase operation
      // Update the hymn in both lists
      final updatedHymns = currentState.hymns.map((hymn) {
        if (hymn.id == event.hymnId) {
          return hymn.copyWith(isFavorite: event.isFavorite);
        }
        return hymn;
      }).toList();

      final updatedFilteredHymns = currentState.filteredHymns.map((hymn) {
        if (hymn.id == event.hymnId) {
          return hymn.copyWith(isFavorite: event.isFavorite);
        }
        return hymn;
      }).toList();

      // Handle favorites list updates
      List<Hymn> finalFavoriteHymns;
      List<Hymn> finalFilteredFavoriteHymns;

      if (event.isFavorite) {
        // Add to favorites - try to find hymn in all lists
        Hymn? hymnToAdd;
        for (final h in updatedHymns) {
          if (h.id == event.hymnId) {
            hymnToAdd = h;
            break;
          }
        }
        // Fallback: search in current favorites
        hymnToAdd ??= currentState.favoriteHymns.cast<Hymn?>().firstWhere(
              (h) => h?.id == event.hymnId,
              orElse: () => null,
            );
        // Fallback: search in filtered favorites
        hymnToAdd ??=
            currentState.filteredFavoriteHymns.cast<Hymn?>().firstWhere(
                  (h) => h?.id == event.hymnId,
                  orElse: () => null,
                );

        if (hymnToAdd == null) {
          // Hymn not found locally - still proceed with Firebase update
          // but don't update local state (Firebase will sync it later)
          finalFavoriteHymns = currentState.favoriteHymns;
          finalFilteredFavoriteHymns = currentState.filteredFavoriteHymns;
        } else {
          final favoriteHymn = hymnToAdd.copyWith(isFavorite: true);
          finalFavoriteHymns = [...currentState.favoriteHymns, favoriteHymn];
          if (!currentState.filteredFavoriteHymns
              .any((h) => h.id == event.hymnId)) {
            finalFilteredFavoriteHymns = [
              ...currentState.filteredFavoriteHymns,
              favoriteHymn
            ];
          } else {
            finalFilteredFavoriteHymns =
                currentState.filteredFavoriteHymns.map((hymn) {
              if (hymn.id == event.hymnId) {
                return hymn.copyWith(isFavorite: true);
              }
              return hymn;
            }).toList();
          }
        }
      } else {
        // Remove from favorites
        finalFavoriteHymns = currentState.favoriteHymns
            .where((hymn) => hymn.id != event.hymnId)
            .toList();
        finalFilteredFavoriteHymns = currentState.filteredFavoriteHymns
            .where((hymn) => hymn.id != event.hymnId)
            .toList();
      }

      // Emit updated state immediately (optimistic update)
      emit(currentState.copyWith(
        hymns: updatedHymns,
        filteredHymns: updatedFilteredHymns,
        favoriteHymns: finalFavoriteHymns,
        filteredFavoriteHymns: finalFilteredFavoriteHymns,
      ));

      // Then perform Firebase operation in background
      // If it fails, we could revert (but Firebase offline persistence handles this)
      try {
        await _repository.toggleFavorite(event.hymnId, event.isFavorite);
      } catch (e) {
        // Firebase offline persistence will retry when online
        // Only show error if it's a critical issue (not a network error)
        if (!e.toString().contains('network') &&
            !e.toString().contains('offline')) {
          emit(HymnError(e.toString()));
        }
      }
    }
  }

  // ========== WRITE OPERATIONS (NEW) ==========

  Future<void> _onAddHymn(
    AddHymn event,
    Emitter<HymnState> emit,
  ) async {
    if (state is HymnLoaded) {
      final currentState = state as HymnLoaded;

      // OPTIMISTIC UPDATE: Add to local state immediately
      final updatedHymns = [...currentState.hymns, event.hymn]
        ..sort((a, b) => a.number.compareTo(b.number));

      final updatedFilteredHymns = currentState.filteredHymns.isEmpty
          ? updatedHymns
          : [...currentState.filteredHymns, event.hymn]
        ..sort((a, b) => a.number.compareTo(b.number));

      emit(currentState.copyWith(
        hymns: updatedHymns,
        filteredHymns: updatedFilteredHymns,
      ));

      // Then perform Firebase operation in background
      try {
        await _repository.addHymn(event.hymn);
      } catch (e) {
        // Firebase offline persistence will sync when online
        if (!e.toString().contains('network') &&
            !e.toString().contains('offline')) {
          emit(HymnError(e.toString()));
        }
      }
    } else {
      try {
        await _repository.addHymn(event.hymn);
        final hymns = await _repository.getAllHymns();
        emit(HymnLoaded(hymns: hymns));
      } catch (e) {
        emit(HymnError(e.toString()));
      }
    }
  }

  Future<void> _onUpdateHymn(
    UpdateHymn event,
    Emitter<HymnState> emit,
  ) async {
    if (state is HymnLoaded) {
      final currentState = state as HymnLoaded;

      // OPTIMISTIC UPDATE: Update in local state immediately
      final updatedHymns = currentState.hymns.map((hymn) {
        if (hymn.id == event.hymnId) {
          return event.hymn;
        }
        return hymn;
      }).toList()
        ..sort((a, b) => a.number.compareTo(b.number));

      final updatedFilteredHymns = currentState.filteredHymns.map((hymn) {
        if (hymn.id == event.hymnId) {
          return event.hymn;
        }
        return hymn;
      }).toList()
        ..sort((a, b) => a.number.compareTo(b.number));

      final updatedFavoriteHymns = currentState.favoriteHymns.map((hymn) {
        if (hymn.id == event.hymnId) {
          return event.hymn;
        }
        return hymn;
      }).toList();

      final updatedFilteredFavoriteHymns =
          currentState.filteredFavoriteHymns.map((hymn) {
        if (hymn.id == event.hymnId) {
          return event.hymn;
        }
        return hymn;
      }).toList();

      emit(currentState.copyWith(
        hymns: updatedHymns,
        filteredHymns: updatedFilteredHymns,
        favoriteHymns: updatedFavoriteHymns,
        filteredFavoriteHymns: updatedFilteredFavoriteHymns,
      ));

      // Then perform Firebase operation in background
      try {
        await _repository.updateHymn(event.hymnId, event.hymn);
      } catch (e) {
        // Firebase offline persistence will sync when online
        if (!e.toString().contains('network') &&
            !e.toString().contains('offline')) {
          emit(HymnError(e.toString()));
        }
      }
    } else {
      try {
        await _repository.updateHymn(event.hymnId, event.hymn);
        final hymns = await _repository.getAllHymns();
        emit(HymnLoaded(hymns: hymns));
      } catch (e) {
        emit(HymnError(e.toString()));
      }
    }
  }

  Future<void> _onDeleteHymn(
    DeleteHymn event,
    Emitter<HymnState> emit,
  ) async {
    if (state is HymnLoaded) {
      final currentState = state as HymnLoaded;

      // OPTIMISTIC UPDATE: Remove from local state immediately
      final updatedHymns =
          currentState.hymns.where((hymn) => hymn.id != event.hymnId).toList();

      final updatedFilteredHymns = currentState.filteredHymns
          .where((hymn) => hymn.id != event.hymnId)
          .toList();

      final updatedFavoriteHymns = currentState.favoriteHymns
          .where((hymn) => hymn.id != event.hymnId)
          .toList();

      final updatedFilteredFavoriteHymns = currentState.filteredFavoriteHymns
          .where((hymn) => hymn.id != event.hymnId)
          .toList();

      emit(currentState.copyWith(
        hymns: updatedHymns,
        filteredHymns: updatedFilteredHymns,
        favoriteHymns: updatedFavoriteHymns,
        filteredFavoriteHymns: updatedFilteredFavoriteHymns,
      ));

      // Then perform Firebase operation in background
      try {
        await _repository.deleteHymn(event.hymnId);
      } catch (e) {
        // Firebase offline persistence will sync when online
        if (!e.toString().contains('network') &&
            !e.toString().contains('offline')) {
          emit(HymnError(e.toString()));
        }
      }
    }
  }

  // ========== STREAM OPERATIONS ==========

  Future<void> _onWatchHymns(
    WatchHymns event,
    Emitter<HymnState> emit,
  ) async {
    emit(const HymnLoading());

    await _hymnsSubscription?.cancel();
    _hymnsSubscription = _repository.watchAllHymns().listen(
          (hymns) => add(HymnsUpdated(hymns)),
          onError: (error) => add(const HymnsUpdated([])),
        );
  }

  Future<void> _onHymnsUpdated(
    HymnsUpdated event,
    Emitter<HymnState> emit,
  ) async {
    final hymns = event.hymns.cast<Hymn>();
    if (state is HymnLoaded) {
      final currentState = state as HymnLoaded;

      // Reapply search filters if there's an active search query
      final hasHomeSearch = currentState.homeSearchQuery != null &&
          currentState.homeSearchQuery!.isNotEmpty;
      final hasFavoritesSearch = currentState.favoritesSearchQuery != null &&
          currentState.favoritesSearchQuery!.isNotEmpty;

      List<Hymn> updatedFilteredHymns = [];
      if (hasHomeSearch) {
        // Reapply home search to the new hymns list
        updatedFilteredHymns = hymns
            .where((hymn) =>
                hymn.title
                    .toLowerCase()
                    .contains(currentState.homeSearchQuery!.toLowerCase()) ||
                hymn.number.toString().contains(currentState.homeSearchQuery!))
            .toList();
      }

      List<Hymn> updatedFilteredFavoriteHymns = [];
      if (hasFavoritesSearch) {
        // Reapply favorites search
        updatedFilteredFavoriteHymns = currentState.favoriteHymns
            .where((hymn) =>
                hymn.title.toLowerCase().contains(
                    currentState.favoritesSearchQuery!.toLowerCase()) ||
                hymn.number
                    .toString()
                    .contains(currentState.favoritesSearchQuery!))
            .toList();
      }

      // Preserve favorite hymns when updating from stream
      emit(currentState.copyWith(
        hymns: hymns,
        filteredHymns: updatedFilteredHymns,
        filteredFavoriteHymns: updatedFilteredFavoriteHymns,
      ));
    } else {
      emit(HymnLoaded(hymns: hymns));
    }
  }

  // ========== FAVORITES STREAM OPERATIONS ==========

  Future<void> _onWatchFavoriteHymns(
    WatchFavoriteHymns event,
    Emitter<HymnState> emit,
  ) async {
    await _favoritesSubscription?.cancel();
    _favoritesSubscription = _repository.watchFavoriteHymns().listen(
          (favorites) => add(FavoritesUpdated(favorites)),
          onError: (error) => add(const FavoritesUpdated([])),
        );
  }

  Future<void> _onFavoritesUpdated(
    FavoritesUpdated event,
    Emitter<HymnState> emit,
  ) async {
    final favorites = event.favorites.cast<Hymn>();
    if (state is HymnLoaded) {
      final currentState = state as HymnLoaded;
      // Update favorites while preserving other state
      emit(currentState.copyWith(
        favoriteHymns: favorites,
        filteredFavoriteHymns: favorites,
      ));
    } else {
      emit(HymnLoaded(
        hymns: const [],
        favoriteHymns: favorites,
        filteredFavoriteHymns: favorites,
      ));
    }
  }

  // ========== SYNC EVENT HANDLERS ==========

  void _onSyncStatusChanged(
    SyncStatusChanged event,
    Emitter<HymnState> emit,
  ) {
    if (state is HymnLoaded) {
      final currentState = state as HymnLoaded;
      emit(currentState.copyWith(syncStatus: event.status));
    }
  }

  void _onPendingCountChanged(
    PendingCountChanged event,
    Emitter<HymnState> emit,
  ) {
    if (state is HymnLoaded) {
      final currentState = state as HymnLoaded;
      emit(currentState.copyWith(pendingOperationsCount: event.count));
    }
  }

  @override
  Future<void> close() {
    _hymnsSubscription?.cancel();
    _favoritesSubscription?.cancel();
    _syncStatusSubscription?.cancel();
    _pendingCountSubscription?.cancel();
    return super.close();
  }
}
