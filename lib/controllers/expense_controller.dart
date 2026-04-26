import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../repository/api_service.dart';

class ExpenseController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<ExpenseModel> _expenses = [];
  List<ExpenseModel> get expenses => _expenses;

  bool isLoading = false;

  // ---------------- FETCH ----------------
  Future<void> fetchExpenses() async {
    isLoading = true;
    notifyListeners();

    try {
      _expenses = await _apiService.getExpenses();
    } catch (e) {
      print("Error fetching expenses: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  // ---------------- ADD ----------------
  Future<void> addExpense(ExpenseModel expense) async {
    try {
      await _apiService.addExpenses(expense);
      await fetchExpenses();
    } catch (e) {
      print("Error adding expense: $e");
    }
  }

  // ---------------- UPDATE ----------------
  Future<void> updateExpense(String id, ExpenseModel expense) async {
    try {
      await _apiService.updateExpense(id, expense);
      await fetchExpenses();
    } catch (e) {
      print("Error updating expense: $e");
    }
  }

  // ---------------- DELETE ----------------
  Future<void> deleteExpense(String id) async {
    try {
      await _apiService.deleteExpense(id);
      _expenses.removeWhere((e) => e.id == id);
      notifyListeners();
    } catch (e) {
      print("Error deleting expense: $e");
    }
  }

  // ---------------- TOTAL ----------------
  double get totalExpense {
    return _expenses.fold(0, (sum, item) => sum + item.amount);
  }
}