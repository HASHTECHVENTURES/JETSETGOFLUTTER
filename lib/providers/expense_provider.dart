/// Expense Provider
/// 
/// State management provider for expenses and budget tracking.
/// Manages expense CRUD operations and calculates spending statistics.
/// 
/// Responsibilities:
/// - Manage expense entries (create, read, update, delete)
/// - Calculate total spending and budget remaining
/// - Track spending by category
/// - Support expense splitting among trip participants
/// 
/// Usage:
/// ```dart
/// final expenseProvider = Provider.of<ExpenseProvider>(context);
/// expenseProvider.addExpense(newExpense);
/// final totalSpent = expenseProvider.totalSpent;
/// ```

import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';
import 'package:flutter/material.dart';

class ExpenseProvider with ChangeNotifier {
  // Budget is now calculated dynamically from trips
  // No need for _budget field anymore

  // Start with empty expenses list - users will add their own
  // In production, these would be loaded from a backend service
  final List<Expense> _expenses = [
    // Mock data - Replace with actual data loading from service
  ];

  // Budget will be calculated from trips dynamically
  // This getter will be overridden by TripProvider
  double get budget => 0.0;

  // Calculate total spent dynamically from the expenses list using service
  double get spent => ExpenseService.calculateTotal(_expenses);

  // Remaining is calculated dynamically based on trip budgets
  // This will be overridden in dashboard
  double get remaining => 0.0;

  List<Expense> get expenses => _expenses;

  // Define categories
  final List<ExpenseCategory> categories = [
    ExpenseCategory(name: 'Food', icon: Icons.fastfood, color: Colors.orange),
    ExpenseCategory(
        name: 'Transport', icon: Icons.directions_bus, color: Colors.blue),
    ExpenseCategory(
        name: 'Accommodation', icon: Icons.hotel, color: Colors.green),
    ExpenseCategory(
        name: 'Activities', icon: Icons.local_activity, color: Colors.red),
    ExpenseCategory(
        name: 'Shopping', icon: Icons.shopping_bag, color: Colors.purple),
    ExpenseCategory(name: 'Other', icon: Icons.category, color: Colors.grey),
  ];

  double get totalSpent => _expenses.fold(0, (sum, item) => sum + item.amount);

  double get totalBudget {
    // This should be calculated based on trips, this is a placeholder
    return 5000.0;
  }

  Map<String, double> get categorySpending {
    final Map<String, double> spending = {};
    for (var expense in _expenses) {
      spending.update(expense.category, (value) => value + expense.amount,
          ifAbsent: () => expense.amount);
    }
    return spending;
  }

  // Use service for filtering
  List<Expense> get upcomingExpenses =>
      ExpenseService.getUpcomingExpenses(_expenses);
  List<Expense> get pastExpenses => ExpenseService.getPastExpenses(_expenses);

  // Get recent expenses (e.g., last 5 expenses regardless of date)
  List<Expense> get recentExpenses {
    final sorted = List<Expense>.from(_expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  // Use service for trip expense filtering
  List<Expense> getExpensesForTrip(String tripId) {
    return _expenses.where((expense) => expense.tripId == tripId).toList();
  }

  double getBudgetForTrip(String tripId) {
    // Placeholder logic
    return 2500.0;
  }

  double getSpentForTrip(String tripId) {
    return getExpensesForTrip(tripId).fold(0, (sum, item) => sum + item.amount);
  }

  // Progress percentage is calculated dynamically based on trip budgets
  // This will be calculated in dashboard
  double get progressPercentage => 0.0;

  // Use service for category filtering
  List<Expense> getExpensesByCategory(String category) {
    return ExpenseService.getExpensesByCategory(_expenses, category);
  }

  // Use service for category totals
  double getTotalByCategory(String category) {
    return ExpenseService.getTotalByCategory(_expenses, category);
  }

  // Use service for category totals map
  Map<String, double> getCategoryTotals() {
    return ExpenseService.getCategoryTotals(_expenses);
  }

  void addExpense(Expense expense) {
    // Validate using service
    if (ExpenseService.validateExpense(
      title: expense.title,
      amount: expense.amount,
      date: expense.date,
      category: expense.category,
    )) {
      _expenses.add(expense);
      notifyListeners();
    }
  }

  void updateExpense(Expense updatedExpense) {
    final index = _expenses.indexWhere((e) => e.id == updatedExpense.id);
    if (index != -1) {
      // Validate using service
      if (ExpenseService.validateExpense(
        title: updatedExpense.title,
        amount: updatedExpense.amount,
        date: updatedExpense.date,
        category: updatedExpense.category,
      )) {
        _expenses[index] = updatedExpense;
        notifyListeners();
      }
    }
  }

  void removeExpense(String id) {
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // Budget is now managed per trip, not globally
  // This method is kept for compatibility but does nothing
  void setBudget(double budget) {
    // Budget is now calculated from trips dynamically
    // No action needed
  }
}

class ExpenseCategory {
  final String name;
  final IconData icon;
  final Color color;

  ExpenseCategory(
      {required this.name, required this.icon, required this.color});
}
