import '../../domain/entities/hymn.dart';
import '../../domain/repositories/hymn_repository.dart';
import '../datasources/firebase_hymn_datasource.dart';
import '../models/hymn_model.dart';

class HymnRepositoryImpl implements HymnRepository {
  HymnRepositoryImpl(this._dataSource);
  final FirebaseHymnDataSource _dataSource;

  @override
  Future<List<Hymn>> getAllHymns() async {
    return _dataSource.getAllHymns();
  }

  @override
  Future<List<Hymn>> getFavoriteHymns() async {
    return _dataSource.getFavoriteHymns();
  }

  @override
  Future<List<Hymn>> searchHymns(String query) async {
    return _dataSource.searchHymns(query);
  }

  @override
  Future<List<Hymn>> getHymnsByCategory(String category) async {
    return _dataSource.getHymnsByCategory(category);
  }

  @override
  Future<Hymn?> getHymnById(String id) async {
    return _dataSource.getHymnById(id);
  }

  @override
  Future<Hymn?> getHymnByNumber(int number) async {
    return _dataSource.getHymnByNumber(number);
  }

  @override
  Future<void> toggleFavorite(String hymnId, bool isFavorite) async {
    await _dataSource.toggleFavorite(hymnId, isFavorite);
  }

  @override
  Stream<List<Hymn>> getHymns() {
    return _dataSource.watchAllHymns();
  }

  @override
  Stream<List<Hymn>> watchAllHymns() {
    return _dataSource.watchAllHymns();
  }

  @override
  Stream<List<Hymn>> watchFavoriteHymns() {
    return _dataSource.watchFavoriteHymns();
  }

  // ========== NEW CRUD METHODS ==========

  @override
  Future<String> addHymn(Hymn hymn) async {
    final model = HymnModel.fromEntity(hymn);
    return _dataSource.addHymn(model);
  }

  @override
  Future<void> updateHymn(String hymnId, Hymn hymn) async {
    final model = HymnModel.fromEntity(hymn);
    await _dataSource.updateHymn(hymnId, model);
  }

  @override
  Future<void> deleteHymn(String hymnId) async {
    await _dataSource.deleteHymn(hymnId);
  }

  @override
  Future<int> getHymnCount() async {
    return _dataSource.getHymnCount();
  }

  @override
  Future<List<String>> getCategories() async {
    final categories = await _dataSource.getCategories();
    return categories.whereType<String>().toList();
  }
}
