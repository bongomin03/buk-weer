import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/services/sync_manager.dart';
import '../blocs/hymn_bloc/hymn_bloc.dart';
import '../blocs/hymn_bloc/hymn_state.dart';

class SyncStatusIndicator extends StatelessWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HymnBloc, HymnState>(
      builder: (context, state) {
        if (state is! HymnLoaded) return const SizedBox.shrink();

        final syncStatus = state.syncStatus;
        final pendingCount = state.pendingOperationsCount;

        if (syncStatus == SyncStatus.idle && pendingCount == 0) {
          return const SizedBox.shrink();
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getStatusColor(syncStatus).withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _getStatusColor(syncStatus).withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (syncStatus == SyncStatus.syncing)
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getStatusColor(syncStatus),
                    ),
                  ),
                )
              else
                Icon(
                  _getStatusIcon(syncStatus),
                  size: 14,
                  color: _getStatusColor(syncStatus),
                ),
              const SizedBox(width: 6),
              Text(
                _getStatusText(syncStatus, pendingCount),
                style: TextStyle(
                  fontSize: 12,
                  color: _getStatusColor(syncStatus),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getStatusColor(SyncStatus status) {
    switch (status) {
      case SyncStatus.idle:
        return Colors.grey;
      case SyncStatus.operationQueued:
        return Colors.orange;
      case SyncStatus.syncing:
        return Colors.blue;
      case SyncStatus.synced:
        return Colors.green;
      case SyncStatus.syncFailed:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(SyncStatus status) {
    switch (status) {
      case SyncStatus.idle:
        return Icons.cloud_done;
      case SyncStatus.operationQueued:
        return Icons.cloud_queue;
      case SyncStatus.syncing:
        return Icons.cloud_sync;
      case SyncStatus.synced:
        return Icons.cloud_done;
      case SyncStatus.syncFailed:
        return Icons.cloud_off;
    }
  }

  String _getStatusText(SyncStatus status, int pendingCount) {
    switch (status) {
      case SyncStatus.idle:
        return pendingCount > 0
            ? '$pendingCount pending'
            : 'All synced';
      case SyncStatus.operationQueued:
        return '$pendingCount queued';
      case SyncStatus.syncing:
        return 'Syncing...';
      case SyncStatus.synced:
        return 'Synced';
      case SyncStatus.syncFailed:
        return 'Sync failed';
    }
  }
}
