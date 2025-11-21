import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';

class ExpenseProvider extends ChangeNotifier {
  // Budget is now calculated dynamically from trips
  // No need for _budget field anymore
  
  // Start with empty expenses list - users will add their own
  final List<Expense> _expenses = [];

  // Budget will be calculated from trips dynamically
  // This getter will be overridden by TripProvider
  double get budget => 0.0;
  
  // Calculate total spent dynamically from the expenses list using service
  double get spent => ExpenseService.calculateTotal(_expenses);

  // Remaining is calculated dynamically based on trip budgets
  // This will be overridden in dashboard
  double get remaining => 0.0;
  
  List<Expense> get expenses => _expenses;
  
  // Use service for filtering
  List<Expense> get upcomingExpenses => ExpenseService.getUpcomingExpenses(_expenses);
  List<Expense> get pastExpenses => ExpenseService.getPastExpenses(_expenses);

  // Get recent expenses (e.g., last 5 expenses regardless of date)
  List<Expense> get recentExpenses {
    final sorted = List<Expense>.from(_expenses)..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  // Use service for trip expense filtering
  List<Expense> getExpensesForTrip(String tripId) {
    return ExpenseService.getExpensesForTrip(_expenses, tripId);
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
