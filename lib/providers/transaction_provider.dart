import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../database/db_helper.dart';

class TransactionProvider extends ChangeNotifier {
  List<AppTransaction> _transactions = [];
  final DBHelper _dbHelper = DBHelper();
  // provider ko comments kiya hai
  String _searchQuery = '';

  List<AppTransaction> get transactions {
    if (_searchQuery.isEmpty) return _transactions;
    return _transactions.where((tx) => tx.title.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  final double monthlyBudget = 50000.0;

  double get totalIncome => _transactions.where((tx) => tx.type == 'Income').fold(0.0, (sum, item) => sum + item.amount);
  double get totalExpense => _transactions.where((tx) => tx.type == 'Expense').fold(0.0, (sum, item) => sum + item.amount);
  double get currentBalance => totalIncome - totalExpense;
  
  double get budgetUsedPercentage => (totalExpense / monthlyBudget).clamp(0.0, 1.0);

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
}
