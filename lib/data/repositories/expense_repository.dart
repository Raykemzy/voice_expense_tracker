import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:voice_expense_tracker/core/errors/app_errors.dart';
import 'package:voice_expense_tracker/core/result/result.dart';
import 'package:voice_expense_tracker/domain/models/expense.dart';
import 'package:voice_expense_tracker/data/local/local_data_source.dart';
import 'package:voice_expense_tracker/data/remote/remote_data_source.dart';

/// Exposes the remote data source.
final remoteDataSourceProvider = Provider<RemoteDataSource>((ref) {
  throw UnimplementedError('remoteDataSourceProvider must be overridden');
});

/// Exposes the local data source.
final localDataSourceProvider = Provider<LocalDataSource>((ref) {
  throw UnimplementedError('localDataSourceProvider must be overridden');
});

/// Exposes the ExpenseRepository.
final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  final local = ref.watch(localDataSourceProvider);
  final remote = ref.watch(remoteDataSourceProvider);
  return ExpenseRepository(local: local, remote: remote);
});

/// Repository mediating between the local DB and the remote DB (Supabase).
/// Returns [Result<T>] to gracefully handle typed errors.
class ExpenseRepository {
  ExpenseRepository({
    required this.local,
    required this.remote,
  });

  final LocalDataSource local;
  final RemoteDataSource remote;

  /// Stream of all local expenses.
  Stream<Result<List<Expense>>> watchExpenses() {
    return local.watchExpenses().map((expenses) => Success(expenses)).handleError(
      (error) {
        if (error is AppError) return Failure<List<Expense>>(error);
        return Failure<List<Expense>>(StorageError(cause: error));
      },
    );
  }

  /// Get pending expenses that need to be synced.
  Future<Result<List<Expense>>> getPendingSyncExpenses() async {
    try {
      final expenses = await local.getPendingSyncExpenses();
      return Success(expenses);
    } catch (e) {
      if (e is AppError) return Failure(e);
      return Failure(StorageError(cause: e));
    }
  }

  /// Add a new expense (e.g. manually or via voice).
  Future<Result<Expense>> addExpense(Expense expense) async {
    try {
      // Always save to local DB first (Offline-first approach)
      final localExpense = expense.copyWith(syncStatus: SyncStatus.pending);
      await local.saveExpense(localExpense);
      
      // We don't immediately sync here. The Background Sync queue will handle it.
      // This ensures a fast, single-step local loop.
      return Success(localExpense);
    } catch (e) {
      if (e is AppError) return Failure(e);
      return Failure(StorageError(cause: e));
    }
  }

  /// Update an existing expense.
  Future<Result<Expense>> updateExpense(Expense expense) async {
    try {
      // Updating changes sync status back to pending, requiring a fresh sync
      final updated = expense.copyWith(
        syncStatus: SyncStatus.pending,
        lastModifiedAt: DateTime.now(),
      );
      await local.saveExpense(updated);
      return Success(updated);
    } catch (e) {
      if (e is AppError) return Failure(e);
      return Failure(StorageError(cause: e));
    }
  }

  /// Delete an expense.
  Future<Result<void>> deleteExpense(Expense expense) async {
    try {
      await local.deleteExpense(expense.id);
      // If it exists remotely, try to delete it there as well.
      // (Normally this would be handled via a sync queue tombstone, but for simplicity we try it directly or ignore if offline)
      if (expense.remoteId != null) {
        try {
          await remote.deleteExpense(expense.remoteId!);
        } catch (_) {
          // Ignore failures here for the MVP. A robust version would tombstone
          // the item in local DB and queue a delete request.
        }
      }
      return const Success(null);
    } catch (e) {
      if (e is AppError) return Failure(e);
      return Failure(StorageError(cause: e));
    }
  }

  /// Sync a specific expense up to Supabase. Called by the SyncService.
  Future<Result<Expense>> syncSingleExpense(Expense expense) async {
    try {
      final remoteId = await remote.syncExpense(expense);
      
      final syncedExpense = expense.copyWith(
        syncStatus: SyncStatus.synced,
        remoteId: remoteId,
      );
      
      await local.saveExpense(syncedExpense);
      return Success(syncedExpense);
    } catch (e) {
      // Update status to failed so UI can indicate it needs retry
      final failedExpense = expense.copyWith(syncStatus: SyncStatus.failed);
      await local.saveExpense(failedExpense);
      
      if (e is AppError) return Failure(e);
      return Failure(SyncError(cause: e));
    }
  }
}
