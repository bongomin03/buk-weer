import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/hymn_model.dart';
import '../models/pending_operation.dart';
import '../services/sync_manager.dart';

class FirebaseHymnDataSource {
  FirebaseHymnDataSource({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    SyncManager? syncManager,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _syncManager = syncManager ?? SyncManager();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final SyncManager _syncManager;

  CollectionReference get _hymnsCollection => _firestore.collection('hymns');

  CollectionReference? get _userFavoritesCollection {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return null;
    return _firestore.collection('users').doc(userId).collection('favorites');
  }

  // ========== HELPER METHODS ==========

  /// Populate isFavorite status for a list of hymns
  Future<List<HymnModel>> _populateFavoriteStatus(
    List<HymnModel> hymns,
  ) async {
    final favCollection = _userFavoritesCollection;
    if (favCollection == null) {
      // Guest user - no favorites
      return hymns;
    }

    try {
      // Get all favorite IDs for current user
      final favSnapshot = await favCollection.get();
      final favoriteIds = favSnapshot.docs.map((doc) => doc.id).toSet();

      // Mark hymns as favorite if they're in the user's favorites
      return hymns.map((hymn) {
        final isFavorite = favoriteIds.contains(hymn.id);
        return hymn.copyWith(isFavorite: isFavorite);
      }).toList();
    } catch (e) {
      // If there's an error fetching favorites, just return hymns as-is
      return hymns;
    }
  }

  // ========== READ OPERATIONS (EXISTING) ==========

  Future<List<HymnModel>> getAllHymns() async {
    try {
      final snapshot = await _hymnsCollection.orderBy('number').get();
      final hymns = snapshot.docs.map(HymnModel.fromFirestore).toList();
      return await _populateFavoriteStatus(hymns);
    } catch (e) {
      throw Exception('Failed to fetch hymns: $e');
    }
  }

  Future<List<HymnModel>> getFavoriteHymns() async {
    try {
      final favCollection = _userFavoritesCollection;
      if (favCollection == null) return [];

      final snapshot = await favCollection.get();
      final hymnIds = snapshot.docs.map((doc) => doc.id).toList();

      if (hymnIds.isEmpty) return [];

      final hymnsSnapshot = await _hymnsCollection
          .where(FieldPath.documentId, whereIn: hymnIds)
          .get();

      return hymnsSnapshot.docs
          .map((doc) => HymnModel.fromFirestore(doc).copyWith(isFavorite: true))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch favorite hymns: $e');
    }
  }

  Future<List<HymnModel>> searchHymns(String query) async {
    try {
      final lowerQuery = query.toLowerCase();
      final number = int.tryParse(query);

      final snapshot = await _hymnsCollection.get();

      final filteredHymns =
          snapshot.docs.map(HymnModel.fromFirestore).where((hymn) {
        if (number != null && hymn.number == number) return true;
        return hymn.title.toLowerCase().contains(lowerQuery) ||
            hymn.author.toLowerCase().contains(lowerQuery) ||
            hymn.lyrics
                .any((verse) => verse.toLowerCase().contains(lowerQuery));
      }).toList();

      return await _populateFavoriteStatus(filteredHymns);
    } catch (e) {
      throw Exception('Failed to search hymns: $e');
    }
  }

  Future<List<HymnModel>> getHymnsByCategory(String category) async {
    try {
      final snapshot = await _hymnsCollection
          .where('category', isEqualTo: category)
          .orderBy('number')
          .get();

      final hymns = snapshot.docs.map(HymnModel.fromFirestore).toList();
      return await _populateFavoriteStatus(hymns);
    } catch (e) {
      throw Exception('Failed to fetch hymns by category: $e');
    }
  }

  Future<HymnModel?> getHymnById(String id) async {
    try {
      final doc = await _hymnsCollection.doc(id).get();
      if (!doc.exists) return null;
      return HymnModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to fetch hymn: $e');
    }
  }

  Future<HymnModel?> getHymnByNumber(int number) async {
    try {
      final snapshot = await _hymnsCollection
          .where('number', isEqualTo: number)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;
      return HymnModel.fromFirestore(snapshot.docs.first);
    } catch (e) {
      throw Exception('Failed to fetch hymn by number: $e');
    }
  }

  // ========== WRITE OPERATIONS (NEW) ==========

  /// Add a new hymn to Firestore (with offline queue support)
  Future<String> addHymn(HymnModel hymn) async {
    // Check if we're online
    final isOnline = await _syncManager.isOnline();

    if (isOnline) {
      // Try to add immediately if online
      try {
        // Check if hymn number already exists
        final existing = await getHymnByNumber(hymn.number);
        if (existing != null) {
          throw Exception('Hymn number ${hymn.number} already exists');
        }

        final docRef = await _hymnsCollection.add(hymn.toFirestore());
        return docRef.id;
      } catch (e) {
        // If online operation fails, queue it
        return await _queueAddHymn(hymn);
      }
    } else {
      // Queue for later if offline
      return await _queueAddHymn(hymn);
    }
  }

  Future<String> _queueAddHymn(HymnModel hymn) async {
    return await _syncManager.queueOperation(
      type: OperationType.addHymn,
      data: {
        'hymn': hymn.toFirestore(),
      },
    );
  }

  /// Update an existing hymn (with offline queue support)
  Future<void> updateHymn(String hymnId, HymnModel hymn) async {
    final isOnline = await _syncManager.isOnline();

    if (isOnline) {
      try {
        await _hymnsCollection.doc(hymnId).update(hymn.toFirestore());
      } catch (e) {
        await _queueUpdateHymn(hymnId, hymn);
      }
    } else {
      await _queueUpdateHymn(hymnId, hymn);
    }
  }

  Future<void> _queueUpdateHymn(String hymnId, HymnModel hymn) async {
    await _syncManager.queueOperation(
      type: OperationType.updateHymn,
      data: {
        'hymnId': hymnId,
        'hymn': hymn.toFirestore(),
      },
    );
  }

  /// Delete a hymn (with offline queue support)
  Future<void> deleteHymn(String hymnId) async {
    final isOnline = await _syncManager.isOnline();

    if (isOnline) {
      try {
        await _hymnsCollection.doc(hymnId).delete();
      } catch (e) {
        await _queueDeleteHymn(hymnId);
      }
    } else {
      await _queueDeleteHymn(hymnId);
    }
  }

  Future<void> _queueDeleteHymn(String hymnId) async {
    await _syncManager.queueOperation(
      type: OperationType.deleteHymn,
      data: {
        'hymnId': hymnId,
      },
    );
  }

  // ========== FAVORITE OPERATIONS (EXISTING) ==========

  Future<void> toggleFavorite(String hymnId, bool isFavorite) async {
    final favCollection = _userFavoritesCollection;
    if (favCollection == null) {
      throw Exception('User must be logged in to save favorites');
    }

    final isOnline = await _syncManager.isOnline();

    if (isOnline) {
      try {
        if (isFavorite) {
          await favCollection.doc(hymnId).set({
            'addedAt': FieldValue.serverTimestamp(),
          });
        } else {
          await favCollection.doc(hymnId).delete();
        }
      } catch (e) {
        await _queueToggleFavorite(hymnId, isFavorite);
      }
    } else {
      await _queueToggleFavorite(hymnId, isFavorite);
    }
  }

  Future<void> _queueToggleFavorite(String hymnId, bool isFavorite) async {
    await _syncManager.queueOperation(
      type: OperationType.toggleFavorite,
      data: {
        'hymnId': hymnId,
        'isFavorite': isFavorite,
      },
    );
  }

  // ========== STREAM OPERATIONS (EXISTING) ==========

  Stream<List<HymnModel>> watchAllHymns() {
    return _hymnsCollection
        .orderBy('number')
        .snapshots()
        .asyncMap((snapshot) async {
      final hymns = snapshot.docs.map(HymnModel.fromFirestore).toList();
      return _populateFavoriteStatus(hymns);
    });
  }

  Stream<List<HymnModel>> watchFavoriteHymns() {
    final favCollection = _userFavoritesCollection;
    if (favCollection == null) {
      return Stream.value([]);
    }

    return favCollection.snapshots().asyncMap((snapshot) async {
      final hymnIds = snapshot.docs.map((doc) => doc.id).toList();
      if (hymnIds.isEmpty) return <HymnModel>[];

      final hymnsSnapshot = await _hymnsCollection
          .where(FieldPath.documentId, whereIn: hymnIds)
          .get();

      return hymnsSnapshot.docs
          .map((doc) => HymnModel.fromFirestore(doc).copyWith(isFavorite: true))
          .toList();
    });
  }

  // ========== SYNC OPERATION EXECUTOR ==========

  /// Execute a pending operation (called by SyncManager)
  Future<void> executePendingOperation(PendingOperation operation) async {
    switch (operation.type) {
      case OperationType.addHymn:
        final hymnData = operation.data['hymn'] as Map<String, dynamic>;
        await _hymnsCollection.add(hymnData);
        break;

      case OperationType.updateHymn:
        final hymnId = operation.data['hymnId'] as String;
        final hymnData = operation.data['hymn'] as Map<String, dynamic>;
        await _hymnsCollection.doc(hymnId).update(hymnData);
        break;

      case OperationType.deleteHymn:
        final hymnId = operation.data['hymnId'] as String;
        await _hymnsCollection.doc(hymnId).delete();
        break;

      case OperationType.toggleFavorite:
        final hymnId = operation.data['hymnId'] as String;
        final isFavorite = operation.data['isFavorite'] as bool;
        final favCollection = _userFavoritesCollection;
        if (favCollection == null) {
          throw Exception('User must be logged in to save favorites');
        }
        if (isFavorite) {
          await favCollection.doc(hymnId).set({
            'addedAt': FieldValue.serverTimestamp(),
          });
        } else {
          await favCollection.doc(hymnId).delete();
        }
        break;
    }
  }

  // ========== UTILITY METHODS (NEW) ==========

  /// Get total hymn count
  Future<int> getHymnCount() async {
    try {
      final snapshot = await _hymnsCollection.count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      throw Exception('Failed to get hymn count: $e');
    }
  }

  /// Get all categories
  Future<List<String?>> getCategories() async {
    try {
      final snapshot = await _hymnsCollection.get();
      final categories = snapshot.docs
          .map((doc) =>
              (doc.data() as Map<String, dynamic>)['category'] as String?)
          .where((category) => category != null)
          .toSet()
          .toList()
        ..sort();
      return categories;
    } catch (e) {
      throw Exception('Failed to get categories: $e');
    }
  }
}
