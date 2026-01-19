# Offline Sync Implementation Guide

## Overview
Your Buk Weer app now supports **WhatsApp-style offline functionality**. Users can add, update, and delete songs even when offline, and all changes will automatically sync when they reconnect to the internet.

## How It Works

### 1. **Operation Queuing**
When a user performs a write operation (add/update/delete song, toggle favorite) while offline:
- The operation is saved to a local SQLite database
- The UI updates immediately (optimistic update)
- A sync indicator shows the operation is pending

### 2. **Automatic Syncing**
The app automatically syncs pending operations when:
- The device reconnects to the internet
- Every 1 minute (background check)
- The user opens the app

### 3. **Sync Status Tracking**
The app tracks 5 sync statuses:
- `idle` - No pending operations
- `operationQueued` - New operation added to queue
- `syncing` - Currently syncing with Firebase
- `synced` - All operations successfully synced
- `syncFailed` - Sync attempt failed (will retry)

## Files Added/Modified

### New Files Created

1. **lib/data/models/pending_operation.dart**
   - Defines operation types (addHymn, updateHymn, deleteHymn, toggleFavorite)
   - Defines operation statuses (pending, syncing, synced, failed)
   - Model for storing queued operations

2. **lib/data/datasources/local/operation_queue_database.dart**
   - SQLite database for storing pending operations
   - Methods to insert, update, delete, and query operations
   - Automatically manages operation lifecycle

3. **lib/data/services/sync_manager.dart**
   - Core sync logic - the "brain" of offline functionality
   - Monitors network connectivity
   - Queues operations when offline
   - Syncs operations when online
   - Provides streams for sync status and pending count

4. **lib/presentation/widgets/sync_status_indicator.dart**
   - UI widget to show sync status
   - Displays pending operations count
   - Shows visual feedback (icon, color, text)

### Modified Files

1. **pubspec.yaml**
   - Added: `connectivity_plus` (network monitoring)
   - Added: `sqflite` (local database)
   - Added: `path` (database path helper)
   - Added: `uuid` (unique IDs for operations)

2. **lib/data/models/hymn_model.dart**
   - Added `fromMap()` factory for deserializing queued operations

3. **lib/data/datasources/firebase_hymn_datasource.dart**
   - Updated write operations to use SyncManager
   - Added `executePendingOperation()` method
   - Operations queue when offline, execute immediately when online

4. **lib/main.dart**
   - Initialized SyncManager on app startup
   - Connected SyncManager to Firebase datasource

5. **lib/presentation/blocs/hymn_bloc/hymn_state.dart**
   - Added `syncStatus` field
   - Added `pendingOperationsCount` field

6. **lib/presentation/blocs/hymn_bloc/hymn_event.dart**
   - Added `SyncStatusChanged` event
   - Added `PendingCountChanged` event

7. **lib/presentation/blocs/hymn_bloc/hymn_bloc.dart**
   - Listens to SyncManager streams
   - Updates state when sync status changes
   - Properly disposes subscriptions

## Usage in UI

### Adding the Sync Status Indicator

To show sync status in your UI, import and use the widget:

```dart
import 'package:buk_weer/presentation/widgets/sync_status_indicator.dart';

// In your build method:
AppBar(
  title: Text('Hymns'),
  actions: [
    SyncStatusIndicator(), // Shows sync status
    IconButton(/*...*/),
  ],
)
```

### Example Placement Locations

1. **App Bar** - Show in the top app bar
2. **Bottom Navigation** - Show above bottom nav
3. **Floating Action Button** - Show near FAB
4. **Dedicated Status Bar** - Create a persistent status bar

### Accessing Sync Data in BLoC

```dart
BlocBuilder<HymnBloc, HymnState>(
  builder: (context, state) {
    if (state is HymnLoaded) {
      final syncStatus = state.syncStatus;
      final pendingCount = state.pendingOperationsCount;

      // Use this data to show custom UI
      if (syncStatus == SyncStatus.syncing) {
        // Show syncing indicator
      }

      if (pendingCount > 0) {
        // Show pending operations count
      }
    }
    return YourWidget();
  },
)
```

## Testing Offline Functionality

### 1. **Enable Airplane Mode Test**
1. Open the app
2. Add or update a song
3. Enable Airplane Mode on your device
4. Try to add/update/delete another song
5. You should see "X queued" or "X pending" in sync indicator
6. Disable Airplane Mode
7. Watch operations sync automatically

### 2. **Check Pending Operations**
```dart
// Get current pending count
final syncManager = SyncManager();
final count = await syncManager.getPendingCount();
print('Pending operations: $count');

// Get all pending operations
final operations = await syncManager.getPendingOperations();
for (var op in operations) {
  print('Operation: ${op.type}, Status: ${op.status}');
}
```

### 3. **Manual Retry**
```dart
final syncManager = SyncManager();
await syncManager.retryFailedOperations();
```

## Architecture Overview

```
User Action (Add/Update/Delete)
        ↓
Firebase Datasource
        ↓
    Check Online?
        ↓
   ┌────┴────┐
   ↓         ↓
Online    Offline
   ↓         ↓
Execute   Queue in
Direct    SQLite DB
   ↓         ↓
Firebase   Wait for
Update    Connection
           ↓
      SyncManager detects
      connection restored
           ↓
      Execute all
      pending operations
           ↓
      Update Firebase
```

## Key Features

✅ **Automatic Queueing** - No code changes needed in UI
✅ **Optimistic Updates** - UI updates immediately
✅ **Retry Logic** - Failed operations retry automatically
✅ **Status Tracking** - Know exactly what's syncing
✅ **Network Monitoring** - Automatic connectivity detection
✅ **Persistent Storage** - Operations survive app restarts
✅ **Error Handling** - Gracefully handles failures

## Important Notes

1. **Operations are executed in order** - First queued, first synced
2. **Duplicate prevention** - Same operation won't queue twice
3. **Synced operations are deleted** - Keeps database clean
4. **Unlimited retries** - Failed operations keep retrying
5. **Background syncing** - Syncs even when app is in background

## Troubleshooting

### Operations Not Syncing?

1. Check network connectivity:
```dart
final syncManager = SyncManager();
final isOnline = await syncManager.isOnline();
print('Is Online: $isOnline');
```

2. Check for errors in operations:
```dart
final operations = await syncManager.getPendingOperations();
for (var op in operations) {
  if (op.status == OperationStatus.failed) {
    print('Failed: ${op.errorMessage}');
  }
}
```

3. Manually trigger sync:
```dart
await syncManager.syncPendingOperations();
```

### Clear All Pending Operations (Use Carefully!)

```dart
final db = OperationQueueDatabase();
await db.clearDatabase();
```

## Future Enhancements

Possible improvements you could add:

1. **Conflict Resolution** - Handle cases where data changed on server
2. **Batch Syncing** - Group similar operations for efficiency
3. **Priority Queue** - Sync important operations first
4. **Sync History** - Keep log of all sync operations
5. **Manual Sync Button** - Let users trigger sync manually
6. **Sync Settings** - Let users configure sync behavior

## Credits

Implemented using:
- Firebase Firestore (cloud database)
- SQLite (local database)
- connectivity_plus (network monitoring)
- BLoC pattern (state management)

---

**Your app now works offline just like WhatsApp!** 🎉
