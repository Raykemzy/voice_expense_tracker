import 'package:voice_expense_tracker/domain/models/expense.dart';

/// Abstract interface for local database operations.
/// This allows us to easily swap Hive for Isar or SQLite later if needed.
abstract class LocalDataSource {
  /// Initialize the local database schema and adapters.
  Future<void> init();

  /// Retrieve all expenses, ordered by date descending.
  Future<List<Expense>> getAllExpenses();

  /// Retrieve only expenses that fall within the given month and year.
  Future<List<Expense>> getExpensesForMonth(int year, int month);

  /// Retrieve expenses pending sync.
  Future<List<Expense>> getPendingSyncExpenses();

  /// Retrieve a single expense by its local ID.
  Future<Expense?> getExpense(String id);

  /// Insert or update an expense.
  Future<void> saveExpense(Expense expense);

  /// Insert or update multiple expenses (useful for sync resolution).
  Future<void> saveExpenses(List<Expense> expenses);

  /// Delete an expense by its local ID.
  Future<void> deleteExpense(String id);

  /// Stream of all expenses to reactively update the UI.
  Stream<List<Expense>> watchExpenses();
}
