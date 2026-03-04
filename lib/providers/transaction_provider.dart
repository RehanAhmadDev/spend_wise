import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import '../database/db_helper.dart';

class TransactionProvider extends ChangeNotifier {
  List<AppTransaction> _transactions = [];
  final DBHelper _dbHelper = DBHelper();
  String _searchQuery = '';

  double _monthlyBudget = 50000.0;

  TransactionProvider() {
    _loadBudget();
  }

  List<AppTransaction> get transactions {
    if (_searchQuery.isEmpty) return _transactions;
    return _transactions.where((tx) => tx.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  double get monthlyBudget => _monthlyBudget;

  double get totalIncome => _transactions.where((tx) => tx.type == 'Income').fold(0.0, (sum, item) => sum + item.amount);
  double get totalExpense => _transactions.where((tx) => tx.type == 'Expense').fold(0.0, (sum, item) => sum + item.amount);
  double get currentBalance => totalIncome - totalExpense;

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

  // ------------------------------------------------------------------
  // ⬅️ نیا فیچر: ڈیٹا بیس میں پرانے ریکارڈ کو اپ ڈیٹ کرنے والا فنکشن
  // ------------------------------------------------------------------
  Future<void> updateTransaction(AppTransaction tx) async {
    await _dbHelper.updateTransaction(tx);
    await loadTransactions(); // اپ ڈیٹ کے بعد لسٹ کو فوراً ریفریش کر دے گا
  }

  // --------------------------------------------------------
  // بجٹ کی یادداشت (SharedPreferences) کا مکمل لاجک
  // --------------------------------------------------------

  Future<void> _loadBudget() async {
    final prefs = await SharedPreferences.getInstance();
    _monthlyBudget = prefs.getDouble('monthly_budget') ?? 50000.0;
    notifyListeners();
  }

  Future<void> updateBudget(double newBudget) async {
    _monthlyBudget = newBudget;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('monthly_budget', newBudget);
    notifyListeners();
  }
}