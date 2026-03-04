import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // ⬅️ نیا پیکج شامل کیا گیا
import '../models/transaction.dart';
import '../database/db_helper.dart';

class TransactionProvider extends ChangeNotifier {
  List<AppTransaction> _transactions = [];
  final DBHelper _dbHelper = DBHelper();
  String _searchQuery = '';

  // ⬅️ بجٹ کو فکس (final) سے ہٹا کر ڈائنیمک بنا دیا گیا ہے
  double _monthlyBudget = 50000.0;

  TransactionProvider() {
    _loadBudget(); // ⬅️ ایپ کھلتے ہی میموری سے بجٹ لوڈ ہو جائے گا
  }

  List<AppTransaction> get transactions {
    if (_searchQuery.isEmpty) return _transactions;
    return _transactions.where((tx) => tx.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ⬅️ بجٹ حاصل کرنے کے لیے گیٹر (Getter)
  double get monthlyBudget => _monthlyBudget;

  double get totalIncome => _transactions.where((tx) => tx.type == 'Income').fold(0.0, (sum, item) => sum + item.amount);
  double get totalExpense => _transactions.where((tx) => tx.type == 'Expense').fold(0.0, (sum, item) => sum + item.amount);
  double get currentBalance => totalIncome - totalExpense;

  // ⬅️ زیرو سے تقسیم (Divide by Zero) والے کریش سے بچنے کے لیے محفوظ لاجک
  double get budgetUsedPercentage => _monthlyBudget > 0 ? (totalExpense / _monthlyBudget).clamp(0.0, 1.0) : 0.0;

  Map<String, double> get expenseByCategory {
    Map<String, double> data = {};
    for (var tx in _transactions.where((tx) => tx.type == 'Expense')) {
      data[tx.category] = (data[tx.category] ?? 0) + tx.amount;
    }
    return data;
  }

  Future<void> loadTransactions() async {
    _transactions = await _dbHelper.getTransactions();
    notifyListeners();
  }

  Future<void> addTransaction(AppTransaction tx) async {
    await _dbHelper.insertTransaction(tx);
    await loadTransactions();
  }

  Future<void> removeTransaction(int id) async {
    await _dbHelper.deleteTransaction(id);
    await loadTransactions();
  }

  // --------------------------------------------------------
  // ⬅️ بجٹ کی یادداشت (SharedPreferences) کا مکمل لاجک
  // --------------------------------------------------------

  // 1. بجٹ کو میموری سے پڑھنے والا فنکشن
  Future<void> _loadBudget() async {
    final prefs = await SharedPreferences.getInstance();
    // اگر یوزر نے پہلے سے کوئی بجٹ سیٹ کیا ہے تو وہ لے گا، ورنہ ڈیفالٹ 50000 رکھے گا
    _monthlyBudget = prefs.getDouble('monthly_budget') ?? 50000.0;
    notifyListeners();
  }

  // 2. نیا بجٹ سیو کرنے والا فنکشن (یہ ہم ہوم سکرین سے کال کریں گے)
  Future<void> updateBudget(double newBudget) async {
    _monthlyBudget = newBudget;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('monthly_budget', newBudget); // ⬅️ بجٹ ہمیشہ کے لیے محفوظ ہو گیا
    notifyListeners(); // ⬅️ پوری ایپ کو اپ ڈیٹ کر دے گا
  }
}