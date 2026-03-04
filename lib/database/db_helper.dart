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
      path, version: 1,
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE transactions(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, amount REAL, date TEXT, category TEXT, type TEXT)');
      },
    );
  }

  Future<int> insertTransaction(AppTransaction tx) async => await (await database).insert('transactions', tx.toMap());

  Future<List<AppTransaction>> getTransactions() async {
    final List<Map<String, dynamic>> maps = await (await database).query('transactions', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => AppTransaction.fromMap(maps[i]));
  }

  Future<int> deleteTransaction(int id) async => await (await database).delete('transactions', where: 'id = ?', whereArgs: [id]);

  // ------------------------------------------------------------------
  // ⬅️ نیا فیچر: ڈیٹا بیس میں پرانے ریکارڈ کو اپ ڈیٹ (Edit) کرنے والا فنکشن
  // ------------------------------------------------------------------
  Future<int> updateTransaction(AppTransaction tx) async {
    return await (await database).update(
        'transactions',
        tx.toMap(),
        where: 'id = ?',
        whereArgs: [tx.id] // ⬅️ یہ آئی ڈی کے ذریعے پرانا ریکارڈ ڈھونڈے گا
    );
  }
}