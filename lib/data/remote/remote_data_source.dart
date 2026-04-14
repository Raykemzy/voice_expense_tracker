import 'package:voice_expense_tracker/domain/models/expense.dart';

/// Abstract interface for remote operations (e.g. Supabase DB + Edge Functions).
abstract class RemoteDataSource {
  /// Syncs an expense up to the remote database.
  /// Returns the `remoteId` assigned by the remote DB.
  Future<String> syncExpense(Expense expense);

  /// Bulk syncs multiple expenses up to the remote database.
  /// Returns a map of `localId` to `remoteId`.
  Future<Map<String, String>> syncExpenses(List<Expense> expenses);
  
  /// Deletes an expense remotely.
  Future<void> deleteExpense(String remoteId);

  /// Processes an audio file or raw text to extract expense details.
  /// Returns a [ParsedExpense].
  Future<ParsedExpense> processExpense({String? filePath, String? text});
}
