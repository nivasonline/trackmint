import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/goal_model.dart';
import '../models/transaction_model.dart';
import '../services/budget_service.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), "expensemind.db");

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await _createTables(db);
      },
      onOpen: (db) async {
        await _createTables(db);
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
    CREATE TABLE IF NOT EXISTS transactions(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      category TEXT NOT NULL,
      amount REAL NOT NULL,
      isIncome INTEGER NOT NULL,
      date TEXT NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS goals(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      targetAmount REAL NOT NULL,
      savedAmount REAL NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE IF NOT EXISTS settings(
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )
    ''');
  }

  // Transactions
  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await database;
    final id = await db.insert("transactions", transaction.toMap());

    if (!transaction.isIncome) {
      BudgetService.checkAndSendBudgetWarningNotification();
    }

    return id;
  }

  Future<List<TransactionModel>> getTransactions() async {
    final db = await database;
    final result = await db.query("transactions", orderBy: "date DESC");
    return result.map((e) => TransactionModel.fromMap(e)).toList();
  }

  Future<double> getBalance() async {
    final list = await getTransactions();
    double balance = 0;
    for (final t in list) {
      if (t.isIncome) {
        balance += t.amount;
      } else {
        balance -= t.amount;
      }
    }
    return balance;
  }

  Future<void> deleteTransaction(int id) async {
    final db = await database;
    await db.delete("transactions", where: "id=?", whereArgs: [id]);
  }

  // Goals
  Future<int> insertGoal(GoalModel goal) async {
    final db = await database;
    return await db.insert("goals", goal.toMap());
  }

  Future<List<GoalModel>> getGoals() async {
    final db = await database;
    final result = await db.query("goals");
    return result.map((e) => GoalModel.fromMap(e)).toList();
  }

  Future<void> updateGoalSavedAmount(int id, double newSavedAmount) async {
    final db = await database;
    await db.update(
      "goals",
      {'savedAmount': newSavedAmount},
      where: "id=?",
      whereArgs: [id],
    );
  }

  Future<void> deleteGoal(int id) async {
    final db = await database;
    await db.delete("goals", where: "id=?", whereArgs: [id]);
  }

  // Settings Key-Value Store
  Future<void> setSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      "settings",
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final result = await db.query("settings", where: "key=?", whereArgs: [key]);
    if (result.isNotEmpty) {
      return result.first['value'] as String?;
    }
    return null;
  }
}
