import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart';

class DBHelper {
  static Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    String path = join(await getDatabasesPath(), 'finance_perfect.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        // ٹرانزیکشنز کا ٹیبل
        await db.execute('CREATE TABLE transactions(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, amount REAL, date TEXT, category TEXT, type TEXT)');

        // کیٹیگریز کا نیا ٹیبل
        await _createCategoriesTableAndDefaults(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createCategoriesTableAndDefaults(db);
        }
      },
    );
  }

  // ⬅️ ڈیفالٹ کیٹیگریز ڈالنے کا الگ فنکشن
  static Future<void> _createCategoriesTableAndDefaults(Database db) async {
    await db.execute('CREATE TABLE categories(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, icon TEXT, color TEXT, type TEXT)');

    // ⬅️ نیا فیچر: آپ کی پرانی تمام کیٹیگریز کو ڈیفالٹ میں شامل کر دیا گیا ہے!
    List<Map<String, dynamic>> defaultCategories = [
      // === EXPENSE (اخراجات) ===
      {'name': 'Food', 'icon': 'restaurant', 'color': '0xFFFF9800', 'type': 'Expense'},
      {'name': 'Transport', 'icon': 'directions_car', 'color': '0xFF2196F3', 'type': 'Expense'},
      {'name': 'Bills', 'icon': 'receipt_long', 'color': '0xFFF44336', 'type': 'Expense'}, // نیا
      {'name': 'Shopping', 'icon': 'shopping_bag', 'color': '0xFFE91E63', 'type': 'Expense'},
      {'name': 'Other', 'icon': 'category', 'color': '0xFF9E9E9E', 'type': 'Expense'}, // نیا

      // === INCOME (آمدنی) ===
      {'name': 'Salary', 'icon': 'attach_money', 'color': '0xFF4CAF50', 'type': 'Income'},
      {'name': 'Business', 'icon': 'business_center', 'color': '0xFF3F51B5', 'type': 'Income'}, // نیا
      {'name': 'Freelance', 'icon': 'laptop_mac', 'color': '0xFF009688', 'type': 'Income'},
      {'name': 'Gift', 'icon': 'card_giftcard', 'color': '0xFFFFC107', 'type': 'Income'}, // نیا
      {'name': 'Other', 'icon': 'category', 'color': '0xFF9E9E9E', 'type': 'Income'}, // نیا
    ];

    for (var cat in defaultCategories) {
      await db.insert('categories', cat);
    }
  }

  // ==================================================================
  // TRANSACTIONS FUNCTIONS
  // ==================================================================

  Future<int> insertTransaction(AppTransaction tx) async => await (await database).insert('transactions', tx.toMap());

  Future<List<AppTransaction>> getTransactions() async {
    final List<Map<String, dynamic>> maps = await (await database).query('transactions', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => AppTransaction.fromMap(maps[i]));
  }

  Future<int> deleteTransaction(int id) async => await (await database).delete('transactions', where: 'id = ?', whereArgs: [id]);

  Future<int> updateTransaction(AppTransaction tx) async {
    return await (await database).update(
        'transactions',
        tx.toMap(),
        where: 'id = ?',
        whereArgs: [tx.id]
    );
  }

  // ==================================================================
  // CUSTOM CATEGORIES FUNCTIONS
  // ==================================================================

  Future<int> insertCategory(Map<String, dynamic> category) async {
    Database db = await database;
    return await db.insert('categories', category);
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    Database db = await database;
    return await db.query('categories', orderBy: 'id DESC');
  }

  Future<int> deleteCategory(int id) async {
    Database db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }
}