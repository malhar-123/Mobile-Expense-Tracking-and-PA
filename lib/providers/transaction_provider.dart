import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';

class TransactionProvider extends ChangeNotifier {
  final List<TransactionModel> _transactions = [];

  List<TransactionModel> get transactions => _transactions;

  double get totalExpense =>
      _transactions.where((t) => t.isExpense).fold(0.0, (sum, t) => sum + t.amount);

  double get totalIncome =>
      _transactions.where((t) => !t.isExpense).fold(0.0, (sum, t) => sum + t.amount);

  /// ✅ Add new transaction and save
  void addTransaction(String title, double amount, String category, bool isExpense) {
    final transaction = TransactionModel(
      id: const Uuid().v4(),
      title: title,
      amount: amount,
      date: DateTime.now(),
      category: category,
      isExpense: isExpense,
    );
    _transactions.add(transaction);
    saveTransactions();
    notifyListeners();
  }

  /// ✅ Delete transaction by ID
  void deleteTransaction(String id) {
    _transactions.removeWhere((t) => t.id == id);
    saveTransactions();
    notifyListeners();
  }

  /// ✅ Load transactions from SharedPreferences
  Future<void> loadTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('transactions');
    if (data != null) {
      final List<dynamic> decoded = jsonDecode(data);
      _transactions.clear();
      _transactions.addAll(
        decoded.map((e) => TransactionModel.fromJson(e)).toList(),
      );
      notifyListeners();
    }
  }

  /// ✅ Save transactions to SharedPreferences
  Future<void> saveTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_transactions.map((e) => e.toJson()).toList());
    await prefs.setString('transactions', data);
  }
}
