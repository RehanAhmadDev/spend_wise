import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart'; // Added for Date formatting and parsing
import '../models/transaction.dart';
import '../database/db_helper.dart';

class TransactionProvider extends ChangeNotifier {
  List<AppTransaction> _transactions = [];
  List<Map<String, dynamic>> _categories = [];

  final DBHelper _dbHelper = DBHelper();
  String _searchQuery = '';

  double _monthlyBudget = 50000.0;

  // DATE FILTER VARIABLES
  DateTime? _startDate;
  DateTime? _endDate;

  TransactionProvider() {
    _loadBudget();
    loadCategories();
  }

  // ==================================================================
  // DATE FILTER LOGIC
  // ==================================================================

  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;

  void setDateRange(DateTime? start, DateTime? end) {
    _startDate = start;
    _endDate = end;
    notifyListeners(); // UI will automatically refresh when date changes
  }

  void clearDateFilter() {
    _startDate = null;
    _endDate = null;
    notifyListeners();
  }

  // ==================================================================
  // TRANSACTIONS LOGIC
  // ==================================================================

  // Main getter that applies both Search and Date filters
  List<AppTransaction> get transactions {
    List<AppTransaction> filtered = _transactions;

    // 1. Search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((tx) => tx.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }

    // 2. Date Range filter
    if (_startDate != null && _endDate != null) {
      filtered = filtered.where((tx) {
        try {
          // Parse string date to DateTime
          DateTime txDate = DateFormat('MMM dd, yyyy').parse(tx.date);

          DateTime normalizedTxDate = DateTime(txDate.year, txDate.month, txDate.day);
          DateTime normalizedStart = DateTime(_startDate!.year, _startDate!.month, _startDate!.day);
          DateTime normalizedEnd = DateTime(_endDate!.year, _endDate!.month, _endDate!.day);

          return (normalizedTxDate.isAtSameMomentAs(normalizedStart) || normalizedTxDate.isAfter(normalizedStart)) &&
              (normalizedTxDate.isAtSameMomentAs(normalizedEnd) || normalizedTxDate.isBefore(normalizedEnd));
        } catch (e) {
          return true; // If parsing fails, don't hide the transaction
        }
      }).toList();
    }

    return filtered;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  double get monthlyBudget => _monthlyBudget;

  // IMPORTANT: Now using 'transactions' (filtered list) instead of '_transactions' (raw list)
  double get totalIncome => transactions.where((tx) => tx.type == 'Income').fold(0.0, (sum, item) => sum + item.amount);
  double get totalExpense => transactions.where((tx) => tx.type == 'Expense').fold(0.0, (sum, item) => sum + item.amount);
  double get currentBalance => totalIncome - totalExpense;

  double get budgetUsedPercentage => _monthlyBudget > 0 ? (totalExpense / _monthlyBudget).clamp(0.0, 1.0) : 0.0;

  Map<String, double> get expenseByCategory {
    Map<String, double> data = {};
    for (var tx in transactions.where((tx) => tx.type == 'Expense')) {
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
  // CUSTOM CATEGORIES LOGIC
  // ==================================================================

  List<Map<String, dynamic>> get categories => _categories;

  Future<void> loadCategories() async {
    _categories = await _dbHelper.getCategories();
    notifyListeners();
  }

  Future<void> addCategory(Map<String, dynamic> category) async {
    await _dbHelper.insertCategory(category);
    await loadCategories();
  }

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