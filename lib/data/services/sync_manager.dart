import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';
import '../datasources/local/operation_queue_database.dart';
import '../models/pending_operation.dart';

class SyncManager {
  static final SyncManager _instance = SyncManager._internal();

  factory SyncManager() => _instance;

  SyncManager._internal();

  final OperationQueueDatabase _db = OperationQueueDatabase();
  final Connectivity _connectivity = Connectivity();
  final _uuid = const Uuid();

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _syncTimer;
  bool _isSyncing = false;

  // Stream controller to notify listeners about sync status
  final _syncStatusController = StreamController<SyncStatus>.broadcast();
  Stream<SyncStatus> get syncStatusStream => _syncStatusController.stream;

  // Stream controller to notify about pending operations count
  final _pendingCountController = StreamController<int>.broadcast();
  Stream<int> get pendingCountStream => _pendingCountController.stream;

  // Callback for executing operations
  Future<void> Function(PendingOperation)? _operationExecutor;

  void initialize({
    required Future<void> Function(PendingOperation) operationExecutor,
  }) {
    _operationExecutor = operationExecutor;
    _startConnectivityMonitoring();
    _updatePendingCount();
  }

  void _startConnectivityMonitoring() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (List<ConnectivityResult> results) async {
        final isOnline = results.any((result) =>
          result == ConnectivityResult.mobile ||
          result == ConnectivityResult.wifi ||
          result == ConnectivityResult.ethernet
        );

        if (isOnline && !_isSyncing) {
          await syncPendingOperations();
        }
      },
    );

    // Also check connection status periodically
    _syncTimer = Timer.periodic(const Duration(minutes: 1), (_) async {
      final connectivityResult = await _connectivity.checkConnectivity();
      final isOnline = connectivityResult.any((result) =>
        result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.ethernet
      );

      if (isOnline && !_isSyncing) {
        await syncPendingOperations();
      }
    });
  }

  Future<bool> isOnline() async {
    final connectivityResult = await _connectivity.checkConnectivity();
    return connectivityResult.any((result) =>
      result == ConnectivityResult.mobile ||
      result == ConnectivityResult.wifi ||
      result == ConnectivityResult.ethernet
    );
  }

  Future<String> queueOperation({
    required OperationType type,
    required Map<String, dynamic> data,
  }) async {
    final operation = PendingOperation(
      id: _uuid.v4(),
      type: type,
      status: OperationStatus.pending,
      data: data,
      createdAt: DateTime.now(),
    );

    await _db.insertOperation(operation);
    await _updatePendingCount();

    _syncStatusController.add(SyncStatus.operationQueued);

    // Try to sync immediately if online
    if (await isOnline()) {
      unawaited(syncPendingOperations());
    }

    return operation.id;
  }

  Future<void> syncPendingOperations() async {
    if (_isSyncing || _operationExecutor == null) return;

    _isSyncing = true;
    _syncStatusController.add(SyncStatus.syncing);

    try {
      final pendingOps = await _db.getAllPendingOperations();

      if (pendingOps.isEmpty) {
        _syncStatusController.add(SyncStatus.synced);
        _isSyncing = false;
        return;
      }

      int successCount = 0;
      int failCount = 0;

      for (final operation in pendingOps) {
        try {
          // Update status to syncing
          await _db.updateOperation(
            operation.copyWith(
              status: OperationStatus.syncing,
              lastAttemptAt: DateTime.now(),
            ),
          );

          // Execute the operation
          await _operationExecutor!(operation);

          // Mark as synced
          await _db.updateOperation(
            operation.copyWith(status: OperationStatus.synced),
          );

          // Delete synced operation after a short delay
          await Future.delayed(const Duration(seconds: 2));
          await _db.deleteOperation(operation.id);

          successCount++;
        } catch (e) {
          // Mark as failed and increment retry count
          await _db.updateOperation(
            operation.copyWith(
              status: OperationStatus.failed,
              retryCount: operation.retryCount + 1,
              errorMessage: e.toString(),
            ),
          );

          failCount++;
        }
      }

      await _updatePendingCount();

      if (failCount == 0) {
        _syncStatusController.add(SyncStatus.synced);
      } else {
        _syncStatusController.add(SyncStatus.syncFailed);
      }
    } catch (e) {
      _syncStatusController.add(SyncStatus.syncFailed);
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _updatePendingCount() async {
    final count = await _db.getPendingOperationsCount();
    _pendingCountController.add(count);
  }

  Future<List<PendingOperation>> getPendingOperations() async {
    return await _db.getAllPendingOperations();
  }

  Future<int> getPendingCount() async {
    return await _db.getPendingOperationsCount();
  }

  Future<void> retryFailedOperations() async {
    if (await isOnline()) {
      await syncPendingOperations();
    }
  }

  Future<void> clearSyncedOperations() async {
    await _db.deleteAllSyncedOperations();
    await _updatePendingCount();
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _syncTimer?.cancel();
    _syncStatusController.close();
    _pendingCountController.close();
  }
}

enum SyncStatus {
  idle,
  operationQueued,
  syncing,
  synced,
  syncFailed,
}

// Helper to avoid awaiting futures that we want to run in background
void unawaited(Future<void> future) {}
