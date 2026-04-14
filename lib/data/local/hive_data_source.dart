import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:voice_expense_tracker/domain/models/expense.dart';
import 'package:voice_expense_tracker/core/errors/app_errors.dart';
import 'expense_hive_model.dart';
import 'local_data_source.dart';

/// Hive implementation of [LocalDataSource].
class HiveDataSource implements LocalDataSource {
  static const String _boxName = 'expenses_box';
  Box<Expense>? _box;
  
  // A broadcast stream controller to emit updates when data changes
  // because Hive's watch() is box-level and we need a List<Expense> stream.
  final _streamController = StreamController<List<Expense>>.broadcast();

  @override
  Future<void> init() async {
    try {
      await Hive.initFlutter();
      Hive.registerAdapter(ExpenseTypeAdapter());
      _box = await Hive.openBox<Expense>(_boxName);
      
      // Listen to box changes and emit new list of expenses
      _box!.watch().listen((_) {
        _streamController.add(_box!.values.toList());
      });
    } catch (e) {
      throw StorageError(message: 'Failed to initialize Hive', cause: e);
    }
  }

  void _checkInit() {
    if (_box == null || !_box!.isOpen) {
      throw const StorageError(message: 'Hive box is not opened');
    }
  }

  @override
  Future<List<Expense>> getAllExpenses() async {
    _checkInit();
    try {
      final expenses = _box!.values.toList();
      expenses.sort((a, b) => b.date.compareTo(a.date)); // Descending
      return expenses;
    } catch (e) {
      throw StorageError(message: 'Failed to get all expenses', cause: e);
    }
  }

  @override
  Future<List<Expense>> getExpensesForMonth(int year, int month) async {
    _checkInit();
    try {
      final expenses = _box!.values.where((e) {
        return e.date.year == year && e.date.month == month;
      }).toList();
      expenses.sort((a, b) => b.date.compareTo(a.date));
      return expenses;
    } catch (e) {
      throw StorageError(message: 'Failed to get monthly expenses', cause: e);
    }
  }

  @override
  Future<List<Expense>> getPendingSyncExpenses() async {
    _checkInit();
    try {
      return _box!.values
          .where((e) => e.syncStatus != SyncStatus.synced)
          .toList();
    } catch (e) {
      throw StorageError(message: 'Failed to get pending expenses', cause: e);
    }
  }

  @override
  Future<Expense?> getExpense(String id) async {
    _checkInit();
    try {
      return _box!.get(id);
    } catch (e) {
      throw StorageError(message: 'Failed to get expense $id', cause: e);
    }
  }

  @override
  Future<void> saveExpense(Expense expense) async {
    _checkInit();
    try {
      await _box!.put(expense.id, expense);
    } catch (e) {
      throw StorageError(message: 'Failed to save expense', cause: e);
    }
  }

  @override
  Future<void> saveExpenses(List<Expense> expenses) async {
    _checkInit();
    try {
      final Map<String, Expense> map = {
        for (var e in expenses) e.id: e
      };
      await _box!.putAll(map);
    } catch (e) {
      throw StorageError(message: 'Failed to save multiple expenses', cause: e);
    }
  }

  @override
  Future<void> deleteExpense(String id) async {
    _checkInit();
    try {
      await _box!.delete(id);
    } catch (e) {
      throw StorageError(message: 'Failed to delete expense', cause: e);
    }
  }

  @override
  Stream<List<Expense>> watchExpenses() {
    _checkInit();
    // Yield the current state immediately, then stream updates
    return _streamController.stream.startWith(_box!.values.toList());
  }
}

// Simple extension to yield the initial value
extension _StreamStartWith<T> on Stream<T> {
  Stream<T> startWith(T value) async* {
    yield value;
    yield* this;
  }
}
