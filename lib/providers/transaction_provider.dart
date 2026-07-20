import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/transaction_model.dart';

class TransactionProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper.instance;

  List<TransactionModel> _transactions = [];
  double _balance = 0;
  double _income = 0;
  double _expense = 0;

  List<TransactionModel> get transactions => _transactions;
  double get balance => _balance;
  double get income => _income;
  double get expense => _expense;

  Future<void> loadTransactions() async {
    final list = await _databaseHelper.getTransactions();

    double balance = 0;
    double income = 0;
    double expense = 0;

    for (final transaction in list) {
      if (transaction.isIncome) {
        income += transaction.amount;
        balance += transaction.amount;
      } else {
        expense += transaction.amount;
        balance -= transaction.amount;
      }
    }

    _transactions = list;
    _balance = balance;
    _income = income;
    _expense = expense;

    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await _databaseHelper.insertTransaction(transaction);
    await loadTransactions();
  }

  Future<void> deleteTransaction(int id) async {
    await _databaseHelper.deleteTransaction(id);
    await loadTransactions();
  }
}
