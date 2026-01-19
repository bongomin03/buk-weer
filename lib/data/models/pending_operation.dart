import 'dart:convert';

enum OperationType {
  addHymn,
  updateHymn,
  deleteHymn,
  toggleFavorite,
}

enum OperationStatus {
  pending,
  syncing,
  synced,
  failed,
}

class PendingOperation {
  final String id;
  final OperationType type;
  final OperationStatus status;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final DateTime? lastAttemptAt;
  final int retryCount;
  final String? errorMessage;

  PendingOperation({
    required this.id,
    required this.type,
    required this.status,
    required this.data,
    required this.createdAt,
    this.lastAttemptAt,
    this.retryCount = 0,
    this.errorMessage,
  });

  factory PendingOperation.fromMap(Map<String, dynamic> map) {
    return PendingOperation(
      id: map['id'] as String,
      type: OperationType.values[map['type'] as int],
      status: OperationStatus.values[map['status'] as int],
      data: json.decode(map['data'] as String) as Map<String, dynamic>,
      createdAt: DateTime.parse(map['createdAt'] as String),
      lastAttemptAt: map['lastAttemptAt'] != null
          ? DateTime.parse(map['lastAttemptAt'] as String)
          : null,
      retryCount: map['retryCount'] as int? ?? 0,
      errorMessage: map['errorMessage'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.index,
      'status': status.index,
      'data': json.encode(data),
      'createdAt': createdAt.toIso8601String(),
      'lastAttemptAt': lastAttemptAt?.toIso8601String(),
      'retryCount': retryCount,
      'errorMessage': errorMessage,
    };
  }

  PendingOperation copyWith({
    String? id,
    OperationType? type,
    OperationStatus? status,
    Map<String, dynamic>? data,
    DateTime? createdAt,
    DateTime? lastAttemptAt,
    int? retryCount,
    String? errorMessage,
  }) {
    return PendingOperation(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      lastAttemptAt: lastAttemptAt ?? this.lastAttemptAt,
      retryCount: retryCount ?? this.retryCount,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  String toString() {
    return 'PendingOperation(id: $id, type: $type, status: $status, retryCount: $retryCount)';
  }
}
