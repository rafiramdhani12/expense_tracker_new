import 'package:flutter/material.dart';
import 'package:android_app/models/expense_model.dart';
import 'package:android_app/services/expense_service.dart';

class ExpenseProvider with ChangeNotifier {
  List<ExpenseModel> _transactions = [];
  bool _isLoading = false;

  List<ExpenseModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  Future<void> fetchTransactions(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Panggil ExpenseService.getExpenses (bukan ExpenseModel)
      _transactions = await ExpenseService.getExpenses(userId);
    } catch (e) {
      debugPrint('Error fetchTransactions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addTransaction({
    required String title,
    required String subtitle,
    required int nominal,
    List<String> image = const [],
    required int userId,
    required int categoryId,
    required int walletId,
  }) async {
    try {
      final newTx = await ExpenseService.createExpense(
        title: title,
        subtitle: subtitle,
        nominal: nominal,
        image: image,
        userId: userId,
        categoryId: categoryId,
        walletId: walletId,
      );

      // Masukkan transaksi baru ke urutan paling atas (index 0) di List UI
      _transactions.insert(0, newTx);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error addTransaction: $e');
      return false;
    }
  }
}