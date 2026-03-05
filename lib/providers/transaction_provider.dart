import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import '../database/db_helper.dart';

class TransactionProvider extends ChangeNotifier {
  List<AppTransaction> _transactions = [];

  // ⬅️ نیا فیچر: کیٹیگریز کو اسٹور کرنے کے لیے لسٹ
  List<Map<String, dynamic>> _categories = [];

  final DBHelper _dbHelper = DBHelper();
  String _searchQuery = '';

  double _monthlyBudget = 50000.0;

  TransactionProvider() {
    _loadBudget();
    loadCategories(); // ⬅️ ایپ کھلتے ہی کیٹیگریز بھی لوڈ ہوں گی
  }

  // ==================================================================
  // TRANSACTIONS LOGIC
  // ==================================================================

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

  Future<void> updateTransaction(AppTransaction tx) async {
    await _dbHelper.updateTransaction(tx);
    await loadTransactions();
  }

  // ==================================================================
  // ⬅️ نیا فیچر: CUSTOM CATEGORIES LOGIC
  // ==================================================================

  // کیٹیگریز لسٹ حاصل کرنے کے لیے گیٹر (Getter)
  List<Map<String, dynamic>> get categories => _categories;

  // ڈیٹا بیس سے کیٹیگریز لوڈ کرنا
  Future<void> loadCategories() async {
    _categories = await _dbHelper.getCategories();
    notifyListeners();
  }

  // نئی کیٹیگری شامل کرنا
  Future<void> addCategory(Map<String, dynamic> category) async {
    await _dbHelper.insertCategory(category);
    await loadCategories(); // نیا ڈیٹا ڈال کر لسٹ ریفریش کرے گا
  }

  // کیٹیگری ڈیلیٹ کرنا
  Future<void> removeCategory(int id) async {
    await _dbHelper.deleteCategory(id);
    await loadCategories();
  }

  // ==================================================================
  // BUDGET LOGIC
  // ==================================================================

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