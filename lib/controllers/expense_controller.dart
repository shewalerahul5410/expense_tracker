import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../repository/api_service.dart';

class ExpenseController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<ExpenseModel> _expenses = [];
  List<ExpenseModel> get expenses => _expenses;

  bool isLoading = false;
  String? errorMessage;

  // ---------------- FETCH ----------------
  Future<void> fetchExpenses() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      _expenses = await _apiService.getExpenses();
    } catch (e) {
      errorMessage = "Failed to load expenses. Check your connection.";
      print("Error fetching expenses: $e");
    }

    isLoading = false;
    notifyListeners();
  }

  // ---------------- ADD ----------------
  Future<bool> addExpense(ExpenseModel expense) async {
    try {
      await _apiService.addExpenses(expense);
      await fetchExpenses();
      return true;
    } catch (e) {
      errorMessage = "Failed to add expense.";
      notifyListeners();
      return false;
    }
  }

  // ---------------- UPDATE ----------------
  Future<bool> updateExpense(String id, ExpenseModel expense) async {
    try {
      await _apiService.updateExpense(id, expense);
      await fetchExpenses();
      return true;
    } catch (e) {
      errorMessage = "Failed to update expense.";
      notifyListeners();
      return false;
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