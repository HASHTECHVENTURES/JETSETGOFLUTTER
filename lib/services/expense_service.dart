import '../models/expense.dart';

/// Service for managing expense-related business logic
class ExpenseService {
  /// Validates expense data before creation
  static bool validateExpense({
    required String title,
    required double amount,
    required DateTime date,
    required String category,
  }) {
    if (title.trim().isEmpty) return false;
    if (amount <= 0) return false;
    if (category.isEmpty) return false;
    return true;
  }

  /// Calculates total from expense list
  static double calculateTotal(List<Expense> expenses) {
    return expenses.fold(0.0, (sum, expense) => sum + expense.amount);
  }

  /// Filters expenses by trip
  static List<Expense> getExpensesForTrip(
      List<Expense> expenses, String tripId) {
    return expenses.where((e) => e.tripId == tripId).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Filters upcoming expenses
  static List<Expense> getUpcomingExpenses(List<Expense> expenses) {
    final now = DateTime.now();
    return expenses
        .where((e) => e.date.isAfter(now.subtract(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  /// Filters past expenses
  static List<Expense> getPastExpenses(List<Expense> expenses) {
    final now = DateTime.now();
    return expenses
        .where((e) => e.date.isBefore(now.subtract(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Gets expenses by category
  static List<Expense> getExpensesByCategory(
      List<Expense> expenses, String category) {
    return expenses.where((e) => e.category == category).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Calculates total by category
  static double getTotalByCategory(List<Expense> expenses, String category) {
    return expenses
        .where((e) => e.category == category)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  /// Gets category totals map
  static Map<String, double> getCategoryTotals(List<Expense> expenses) {
    final Map<String, double> totals = {};
    for (var expense in expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0.0) + expense.amount;
    }
    return totals;
  }

  /// Calculates budget progress percentage
  static double calculateProgressPercentage(double spent, double budget) {
    if (budget <= 0) return 0.0;
    final percent = (spent / budget) * 100;
    return percent > 100 ? 100.0 : percent;
  }
}
