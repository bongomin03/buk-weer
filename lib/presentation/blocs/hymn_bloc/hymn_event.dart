import 'package:equatable/equatable.dart';
import '../../../data/services/sync_manager.dart';
import '../../../domain/entities/hymn.dart';

abstract class HymnEvent extends Equatable {
  const HymnEvent();

  @override
  List<Object?> get props => [];
}

enum HymnTab { home, favorites }

// ========== READ EVENTS ==========

class FetchHymns extends HymnEvent {
  const FetchHymns();
}

class FetchFavoriteHymns extends HymnEvent {
  const FetchFavoriteHymns();
}

class SearchHymns extends HymnEvent {
  const SearchHymns(this.query, {this.source = HymnTab.home});
  final String query;
  final HymnTab source;

  @override
  List<Object?> get props => [query, source];
}

class FilterHymnsByCategory extends HymnEvent {
  const FilterHymnsByCategory(this.category, {this.source = HymnTab.home});
  final String category;
  final HymnTab source;

  @override
  List<Object?> get props => [category, source];
}

// ========== WRITE EVENTS ==========

class AddHymn extends HymnEvent {
  const AddHymn(this.hymn);
  final Hymn hymn;

  @override
  List<Object?> get props => [hymn];
}

class UpdateHymn extends HymnEvent {
  const UpdateHymn({
    required this.hymnId,
    required this.hymn,
  });
  final String hymnId;
  final Hymn hymn;

  @override
  List<Object?> get props => [hymnId, hymn];
}

class DeleteHymn extends HymnEvent {
  const DeleteHymn(this.hymnId);
  final String hymnId;

  @override
  List<Object?> get props => [hymnId];
}

// ========== FAVORITE EVENTS ==========

class ToggleFavorite extends HymnEvent {
  const ToggleFavorite({
    required this.hymnId,
    required this.isFavorite,
  });
  final String hymnId;
  final bool isFavorite;

  @override
  List<Object?> get props => [hymnId, isFavorite];
}

// ========== STREAM EVENTS ==========

class WatchHymns extends HymnEvent {
  const WatchHymns();
}

class HymnsUpdated extends HymnEvent {
  const HymnsUpdated(this.hymns);
  final List<Hymn> hymns;

  @override
  List<Object?> get props => [hymns];
}

// ========== FAVORITES STREAM EVENTS ==========

class WatchFavoriteHymns extends HymnEvent {
  const WatchFavoriteHymns();
}

class FavoritesUpdated extends HymnEvent {
  const FavoritesUpdated(this.favorites);
  final List<Hymn> favorites;

  @override
  List<Object?> get props => [favorites];
}

// ========== SYNC EVENTS ==========

class SyncStatusChanged extends HymnEvent {
  const SyncStatusChanged(this.status);
  final SyncStatus status;

  @override
  List<Object?> get props => [status];
}

class PendingCountChanged extends HymnEvent {
  const PendingCountChanged(this.count);
  final int count;

  @override
  List<Object?> get props => [count];
}
