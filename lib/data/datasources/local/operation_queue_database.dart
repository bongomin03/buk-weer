import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/pending_operation.dart';

class OperationQueueDatabase {
  static final OperationQueueDatabase _instance = OperationQueueDatabase._internal();
  static Database? _database;

  factory OperationQueueDatabase() => _instance;

  OperationQueueDatabase._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'operation_queue.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pending_operations (
        id TEXT PRIMARY KEY,
        type INTEGER NOT NULL,
        status INTEGER NOT NULL,
        data TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        lastAttemptAt TEXT,
        retryCount INTEGER DEFAULT 0,
        errorMessage TEXT
      )
    ''');

    // Create index for faster queries by status
    await db.execute('''
      CREATE INDEX idx_status ON pending_operations(status)
    ''');
  }

  Future<String> insertOperation(PendingOperation operation) async {
    final db = await database;
    await db.insert(
      'pending_operations',
      operation.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return operation.id;
  }

  Future<List<PendingOperation>> getAllPendingOperations() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pending_operations',
      where: 'status = ? OR status = ?',
      whereArgs: [OperationStatus.pending.index, OperationStatus.failed.index],
      orderBy: 'createdAt ASC',
    );

    return maps.map((map) => PendingOperation.fromMap(map)).toList();
  }

  Future<List<PendingOperation>> getAllOperations() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pending_operations',
      orderBy: 'createdAt DESC',
    );

    return maps.map((map) => PendingOperation.fromMap(map)).toList();
  }

  Future<PendingOperation?> getOperationById(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pending_operations',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isEmpty) return null;
    return PendingOperation.fromMap(maps.first);
  }

  Future<void> updateOperation(PendingOperation operation) async {
    final db = await database;
    await db.update(
      'pending_operations',
      operation.toMap(),
      where: 'id = ?',
      whereArgs: [operation.id],
    );
  }

  Future<void> deleteOperation(String id) async {
    final db = await database;
    await db.delete(
      'pending_operations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAllSyncedOperations() async {
    final db = await database;
    await db.delete(
      'pending_operations',
      where: 'status = ?',
      whereArgs: [OperationStatus.synced.index],
    );
  }

  Future<int> getPendingOperationsCount() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM pending_operations WHERE status = ? OR status = ?',
      [OperationStatus.pending.index, OperationStatus.failed.index],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('pending_operations');
  }
}
