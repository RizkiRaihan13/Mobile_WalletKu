import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('expense_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      // Initialize FFI for desktop
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final dbPath = await getApplicationDocumentsDirectory();
      final path = join(dbPath.path, 'ExpenseTracker', filePath);
      // Ensure directory exists
      final dir = Directory(join(dbPath.path, 'ExpenseTracker'));
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
      return await databaseFactory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 2,
          onCreate: _createDB,
          onUpgrade: _onUpgrade,
        ),
      );
    } else {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);
      return await openDatabase(
        path,
        version: 2,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      );
    }
  }

  Future<void> _createDB(Database db, int version) async {
    // Users Table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        avatar_color INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Categories Table
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        user_id TEXT,
        name TEXT NOT NULL,
        icon_name TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        type TEXT NOT NULL,
        is_default INTEGER NOT NULL
      )
    ''');

    // Transactions Table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category_id TEXT NOT NULL,
        date TEXT NOT NULL,
        notes TEXT,
        payment_method TEXT,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    // Budgets Table
    await db.execute('''
      CREATE TABLE budgets (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL,
        month INTEGER NOT NULL,
        year INTEGER NOT NULL,
        monthly_limit REAL NOT NULL,
        UNIQUE(user_id, month, year)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Create users table if not exists
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          password_hash TEXT NOT NULL,
          avatar_color INTEGER NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');

      // Add user_id to categories
      try {
        await db.execute('ALTER TABLE categories ADD COLUMN user_id TEXT');
      } catch (_) {}

      // Add user_id to transactions
      try {
        await db.execute("ALTER TABLE transactions ADD COLUMN user_id TEXT NOT NULL DEFAULT ''");
      } catch (_) {}

      // Add user_id to budgets
      try {
        await db.execute("ALTER TABLE budgets ADD COLUMN user_id TEXT NOT NULL DEFAULT ''");
      } catch (_) {}
    }
  }

  // =================== USERS ===================

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap(),
        conflictAlgorithm: ConflictAlgorithm.fail);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.toLowerCase().trim()],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<UserModel?> getUserById(String id) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateUser(UserModel user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(String id) async {
    final db = await database;
    await clearUserData(id);
    await db.delete('categories', where: 'user_id = ?', whereArgs: [id]);
    return await db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> seedDefaultCategoriesForUser(String userId, [Database? txnDb]) async {
    final db = txnDb ?? await database;
    final batch = db.batch();
    for (final cat in CategoryModel.defaultCategories) {
      final userCat = CategoryModel(
        id: '${cat.id}_$userId',
        userId: userId,
        name: cat.name,
        iconName: cat.iconName,
        colorValue: cat.colorValue,
        type: cat.type,
        isDefault: true,
      );
      batch.insert('categories', userCat.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  // =================== CATEGORIES ===================

  Future<List<CategoryModel>> getAllCategories(String userId) async {
    final db = await database;
    final maps = await db.query(
      'categories',
      where: 'user_id = ? OR user_id IS NULL',
      whereArgs: [userId],
      orderBy: 'is_default DESC, name ASC',
    );
    return maps.map((e) => CategoryModel.fromMap(e)).toList();
  }

  Future<List<CategoryModel>> getCategoriesByType(String userId, CategoryType type) async {
    final db = await database;
    final maps = await db.query(
      'categories',
      where: '(user_id = ? OR user_id IS NULL) AND type = ?',
      whereArgs: [userId, type.name],
      orderBy: 'is_default DESC, name ASC',
    );
    return maps.map((e) => CategoryModel.fromMap(e)).toList();
  }

  Future<CategoryModel?> getCategoryById(String id, {String? userId}) async {
    final db = await database;
    final maps = await db.query(
      'categories',
      where: userId != null
          ? 'id = ? AND (user_id = ? OR user_id IS NULL)'
          : 'id = ?',
      whereArgs: userId != null ? [id, userId] : [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return CategoryModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> insertCategory(CategoryModel category) async {
    final db = await database;
    return await db.insert('categories', category.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateCategory(CategoryModel category) async {
    final db = await database;
    return await db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<int> deleteCategory(String id, String userId) async {
    final db = await database;
    return await db.delete(
      'categories',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // =================== TRANSACTIONS ===================

  Future<List<TransactionModel>> getAllTransactions(String userId) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return maps.map((e) => TransactionModel.fromMap(e)).toList();
  }

  Future<List<TransactionModel>> getTransactionsByDateRange(
      String userId, DateTime start, DateTime end) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'user_id = ? AND date >= ? AND date <= ?',
      whereArgs: [userId, start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date DESC',
    );
    return maps.map((e) => TransactionModel.fromMap(e)).toList();
  }

  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await database;
    return await db.insert('transactions', transaction.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await database;
    return await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(String id, String userId) async {
    final db = await database;
    return await db.delete(
      'transactions',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  Future<int> countTransactionsWithCategory(String categoryId, String userId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM transactions WHERE category_id = ? AND user_id = ?',
      [categoryId, userId],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // =================== BUDGETS ===================

  Future<BudgetModel?> getBudget(String userId, int month, int year) async {
    final db = await database;
    final maps = await db.query(
      'budgets',
      where: 'user_id = ? AND month = ? AND year = ?',
      whereArgs: [userId, month, year],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return BudgetModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> saveBudget(BudgetModel budget) async {
    final db = await database;
    return await db.insert(
      'budgets',
      budget.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // =================== SYSTEM / RESET ===================

  Future<void> clearUserData(String userId) async {
    final db = await database;
    await db.delete('transactions', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('budgets', where: 'user_id = ?', whereArgs: [userId]);
    await db.delete('categories',
        where: 'user_id = ? AND is_default = 0', whereArgs: [userId]);
  }
}
