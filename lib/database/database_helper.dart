import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';
import '../models/activity_log.dart';
import '../models/user_profile.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ojt_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 2, // bumped for migration
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE profile (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        name TEXT DEFAULT 'OJT Student',
        studentId TEXT DEFAULT 'N/A',
        course TEXT DEFAULT 'Not set',
        school TEXT DEFAULT 'Not set',
        company TEXT DEFAULT 'Not set',
        supervisor TEXT DEFAULT 'Not set',
        contact TEXT DEFAULT 'Not set',
        requiredHours REAL DEFAULT 486
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT DEFAULT '',
        dateStr TEXT NOT NULL,
        hours REAL NOT NULL DEFAULT 0,
        attachmentPath TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE activity_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timeIn TEXT NOT NULL,
        timeOut TEXT,
        hoursRendered REAL NOT NULL DEFAULT 0
      )
    ''');
  }

  // Migration: add attachmentPath column if upgrading from v1
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE tasks ADD COLUMN attachmentPath TEXT');
    }
  }

  // ─── USERS ───────────────────────────────────────────────

  Future<bool> registerUser(String username, String password) async {
    final db = await database;
    try {
      await db.insert('users', {
        'username': username,
        'password': password,
      });
      await db.insert('profile', {
        'username': username,
        'name': 'OJT Student',
        'studentId': 'N/A',
        'course': 'Not set',
        'school': 'Not set',
        'company': 'Not set',
        'supervisor': 'Not set',
        'contact': 'Not set',
        'requiredHours': 486,
      });
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> loginUser(String username, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  Future<bool> usernameExists(String username) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    return result.isNotEmpty;
  }

  // ─── PROFILE ─────────────────────────────────────────────

  Future<UserProfile> getProfile({String username = ''}) async {
    final db = await database;
    List<Map<String, dynamic>> result;
    if (username.isNotEmpty) {
      result = await db.query(
        'profile',
        where: 'username = ?',
        whereArgs: [username],
        limit: 1,
      );
    } else {
      result = await db.query('profile', limit: 1);
    }
    if (result.isEmpty) return const UserProfile();
    return UserProfile.fromMap(result.first);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final db = await database;
    if (profile.id != null) {
      await db.update(
        'profile',
        profile.toMap(),
        where: 'id = ?',
        whereArgs: [profile.id],
      );
    } else {
      final existing = await db.query(
        'profile',
        where: 'username = ?',
        whereArgs: [profile.username],
        limit: 1,
      );
      if (existing.isNotEmpty) {
        await db.update(
          'profile',
          profile.toMap(),
          where: 'username = ?',
          whereArgs: [profile.username],
        );
      } else {
        await db.insert('profile', profile.toMap());
      }
    }
  }

  Future<void> updateRequiredHours(double hours, {String username = ''}) async {
    final db = await database;
    final where = username.isNotEmpty ? 'username = ?' : '1=1';
    final args = username.isNotEmpty ? [username] : null;
    final existing =
        await db.query('profile', where: where, whereArgs: args, limit: 1);
    if (existing.isEmpty) {
      await db.insert('profile', {
        'username': username,
        'requiredHours': hours,
      });
    } else {
      await db.update(
        'profile',
        {'requiredHours': hours},
        where: where,
        whereArgs: args,
      );
    }
  }

  // ─── TASKS ───────────────────────────────────────────────

  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert(
      'tasks',
      task.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final maps = await db.query('tasks', orderBy: 'dateStr DESC');
    return maps.map((m) => Task.fromMap(m)).toList();
  }

  Future<int> updateTask(Task task) async {
    final db = await database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  Future<double> getTotalHours() async {
    final db = await database;
    final result = await db.rawQuery('SELECT SUM(hours) as total FROM tasks');
    return (result.first['total'] as num?)?.toDouble() ?? 0;
  }

  // ─── ACTIVITY LOGS ───────────────────────────────────────

  Future<int> insertActivityLog(ActivityLog log) async {
    final db = await database;
    return await db.insert('activity_logs', log.toMap());
  }

  Future<ActivityLog?> getActiveLog() async {
    final db = await database;
    final maps = await db.query(
      'activity_logs',
      where: 'timeOut IS NULL',
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return ActivityLog.fromMap(maps.first);
  }

  Future<int> updateActivityLog(ActivityLog log) async {
    final db = await database;
    return await db.update(
      'activity_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<int> deleteActivityLog(int id) async {
    final db = await database;
    return await db.delete('activity_logs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<ActivityLog>> getAllActivityLogs() async {
    final db = await database;
    final maps = await db.query(
      'activity_logs',
      orderBy: 'timeIn DESC',
    );
    return maps.map((m) => ActivityLog.fromMap(m)).toList();
  }
}
