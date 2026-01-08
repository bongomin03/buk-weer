import '../entities/hymn.dart';

abstract class HymnRepository {
  // Read operations
  Future<List<Hymn>> getAllHymns();
  Future<List<Hymn>> getFavoriteHymns();
  Future<List<Hymn>> searchHymns(String query);
  Future<List<Hymn>> getHymnsByCategory(String category);
  Future<Hymn?> getHymnById(String id);
  Future<Hymn?> getHymnByNumber(int number);

  // Write operations
  Future<String> addHymn(Hymn hymn);
  Future<void> updateHymn(String hymnId, Hymn hymn);
  Future<void> deleteHymn(String hymnId);

  // Favorite operations
  Future<void> toggleFavorite(String hymnId, bool isFavorite);

  // Stream operations
  Stream<List<Hymn>> getHymns();
  Stream<List<Hymn>> watchAllHymns();
  Stream<List<Hymn>> watchFavoriteHymns();

  // Utility operations
  Future<int> getHymnCount();
  Future<List<String>> getCategories();
}
